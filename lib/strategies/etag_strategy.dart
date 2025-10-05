import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/cache/cache_manager.dart';
import '../models/product.dart';
import '../services/mock_api_service.dart';

/// ETag Stratejisi
///
/// Her istek için sunucuya ETag gönderir.
/// Eğer içerik değişmemişse (304), önbellekteki veriyi kullanır.
/// İçerik değişmişse (200), yeni veriyi alır ve önbelleğe kaydeder.
class EtagStrategy {
  final CacheManager _cacheManager;
  final MockApiService _apiService;
  final Duration cacheTime;

  EtagStrategy({
    required CacheManager cacheManager,
    required MockApiService apiService,
    this.cacheTime = const Duration(minutes: 30),
  }) : _cacheManager = cacheManager,
       _apiService = apiService;

  static const String _cacheKey = 'etag_products';

  /// Ürünleri getir (ETag stratejisi)
  Future<EtagResult<List<Product>>> getProducts() async {
    // 1. Önbellekten oku
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    // 2. API'ye istek at (ETag ile)
    final response = await _apiService.getProducts(ifNoneMatch: cached?.etag);

    // 3. 304 Not Modified - Değişiklik yok
    if (response['statusCode'] == 304 && cached != null) {
      return EtagResult(
        data: cached.data,
        etag: cached.etag!,
        isModified: false,
        source: DataSource.cache,
        bandwidthSaved: true,
      );
    }

    // 4. 200 OK - Yeni veri var
    final products = (response['data'] as List)
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();

    final etag = response['etag'] as String;

    // 5. Yeni veriyi önbelleğe kaydet
    await _cacheManager.set(
      _cacheKey,
      {'products': products.map((p) => p.toJson()).toList()},
      ttl: cacheTime,
      etag: etag,
    );

    return EtagResult(
      data: products,
      etag: etag,
      isModified: true,
      source: DataSource.network,
      bandwidthSaved: false,
    );
  }

  /// Önbelleği temizle
  Future<void> clearCache() async {
    await _cacheManager.delete(_cacheKey);
  }

  /// Önbellek durumunu kontrol et
  EtagCacheStatus getCacheStatus() {
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    if (cached == null) {
      return EtagCacheStatus(isCached: false, etag: null, ageInSeconds: 0);
    }

    return EtagCacheStatus(
      isCached: true,
      etag: cached.etag,
      ageInSeconds: cached.ageInSeconds,
    );
  }
}

/// ETag sonuç modeli
class EtagResult<T> {
  final T data;
  final String etag;
  final bool isModified;
  final DataSource source;
  final bool bandwidthSaved;

  EtagResult({
    required this.data,
    required this.etag,
    required this.isModified,
    required this.source,
    required this.bandwidthSaved,
  });
}

/// Veri kaynağı
enum DataSource { cache, network }

/// ETag önbellek durumu
class EtagCacheStatus {
  final bool isCached;
  final String? etag;
  final int ageInSeconds;

  EtagCacheStatus({
    required this.isCached,
    required this.etag,
    required this.ageInSeconds,
  });

  String get statusText {
    if (!isCached) return 'Önbellek yok';
    return 'ETag: ${etag ?? "N/A"} (${ageInSeconds}s)';
  }
}

// Riverpod Providers
final etagStrategyProvider = Provider<EtagStrategy>((ref) {
  throw UnimplementedError('CacheManager henüz başlatılmadı');
});

// StateNotifier ile ETag yönetimi
class EtagProductsNotifier
    extends StateNotifier<AsyncValue<EtagResult<List<Product>>>> {
  final EtagStrategy _strategy;
  int _requestCount = 0;
  int _notModifiedCount = 0;

  EtagProductsNotifier(this._strategy) : super(const AsyncValue.loading());

  Future<void> loadProducts() async {
    try {
      _requestCount++;
      final result = await _strategy.getProducts();

      if (!result.isModified) {
        _notModifiedCount++;
      }

      state = AsyncValue.data(result);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await loadProducts();
  }

  int get requestCount => _requestCount;
  int get notModifiedCount => _notModifiedCount;
  int get modifiedCount => _requestCount - _notModifiedCount;

  double get bandwidthSavingsPercentage {
    if (_requestCount == 0) return 0.0;
    return (_notModifiedCount / _requestCount) * 100;
  }

  void resetStats() {
    _requestCount = 0;
    _notModifiedCount = 0;
  }
}

final etagProductsProvider =
    StateNotifierProvider<
      EtagProductsNotifier,
      AsyncValue<EtagResult<List<Product>>>
    >((ref) {
      final strategy = ref.watch(etagStrategyProvider);
      final notifier = EtagProductsNotifier(strategy);
      notifier.loadProducts();
      return notifier;
    });

final etagCacheStatusProvider = Provider<EtagCacheStatus>((ref) {
  final strategy = ref.watch(etagStrategyProvider);
  return strategy.getCacheStatus();
});

final etagStatsProvider = Provider<EtagStats>((ref) {
  final notifier = ref.watch(etagProductsProvider.notifier);
  return EtagStats(
    requestCount: notifier.requestCount,
    notModifiedCount: notifier.notModifiedCount,
    modifiedCount: notifier.modifiedCount,
    bandwidthSavingsPercentage: notifier.bandwidthSavingsPercentage,
  );
});

class EtagStats {
  final int requestCount;
  final int notModifiedCount;
  final int modifiedCount;
  final double bandwidthSavingsPercentage;

  EtagStats({
    required this.requestCount,
    required this.notModifiedCount,
    required this.modifiedCount,
    required this.bandwidthSavingsPercentage,
  });
}
