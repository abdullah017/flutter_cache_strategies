import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/cache/cache_manager.dart';
import '../models/product.dart';
import '../services/mock_api_service.dart';

/// SWR (Stale-While-Revalidate) Stratejisi
///
/// Önce önbellekteki (bayat olsa bile) veriyi göster,
/// ardından arka planda yeni veriyi çek ve güncelle.
class SwrStrategy {
  final CacheManager _cacheManager;
  final MockApiService _apiService;
  final Duration staleTime;
  final Duration cacheTime;

  SwrStrategy({
    required CacheManager cacheManager,
    required MockApiService apiService,
    this.staleTime = const Duration(seconds: 10),
    this.cacheTime = const Duration(minutes: 5),
  }) : _cacheManager = cacheManager,
       _apiService = apiService;

  static const String _cacheKey = 'swr_products';

  /// Ürünleri getir (SWR stratejisi)
  Future<SwrResult<List<Product>>> getProducts() async {
    // 1. Önbellekten oku
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    // 2. Önbellek yoksa, doğrudan API'den çek
    if (cached == null) {
      final products = await _fetchFromApi();
      return SwrResult(
        data: products,
        isStale: false,
        isRevalidating: false,
        source: DataSource.network,
      );
    }

    // 3. Önbellek varsa, önce onu döndür
    final isStale = cached.isStale(staleTime);
    final isExpired = cached.isExpired();

    // 4. Eğer tamamen expire olduysa, yeni veri çek
    if (isExpired) {
      final products = await _fetchFromApi();
      return SwrResult(
        data: products,
        isStale: false,
        isRevalidating: false,
        source: DataSource.network,
      );
    }

    // 5. Bayat ama geçerli ise, önce cache'i döndür
    return SwrResult(
      data: cached.data,
      isStale: isStale,
      isRevalidating: false,
      source: DataSource.cache,
    );
  }

  /// Arka planda yenileme yap (revalidate)
  Future<List<Product>> revalidate() async {
    return await _fetchFromApi();
  }

  /// API'den veri çek ve önbelleğe kaydet
  Future<List<Product>> _fetchFromApi() async {
    final response = await _apiService.getProducts();
    final products = (response['data'] as List)
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();

    // Önbelleğe kaydet
    await _cacheManager.set(_cacheKey, {
      'products': products.map((p) => p.toJson()).toList(),
    }, ttl: cacheTime);

    return products;
  }

  /// Önbelleği temizle
  Future<void> clearCache() async {
    await _cacheManager.delete(_cacheKey);
  }

  /// Önbellek durumunu kontrol et
  SwrCacheStatus getCacheStatus() {
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    if (cached == null) {
      return SwrCacheStatus(
        isCached: false,
        isStale: false,
        isExpired: false,
        ageInSeconds: 0,
        staleThresholdSeconds: staleTime.inSeconds,
      );
    }

    return SwrCacheStatus(
      isCached: true,
      isStale: cached.isStale(staleTime),
      isExpired: cached.isExpired(),
      ageInSeconds: cached.ageInSeconds,
      staleThresholdSeconds: staleTime.inSeconds,
    );
  }
}

/// SWR sonuç modeli
class SwrResult<T> {
  final T data;
  final bool isStale;
  final bool isRevalidating;
  final DataSource source;

  SwrResult({
    required this.data,
    required this.isStale,
    required this.isRevalidating,
    required this.source,
  });

  SwrResult<T> copyWith({
    T? data,
    bool? isStale,
    bool? isRevalidating,
    DataSource? source,
  }) {
    return SwrResult<T>(
      data: data ?? this.data,
      isStale: isStale ?? this.isStale,
      isRevalidating: isRevalidating ?? this.isRevalidating,
      source: source ?? this.source,
    );
  }
}

/// Veri kaynağı
enum DataSource { cache, network }

/// SWR önbellek durumu
class SwrCacheStatus {
  final bool isCached;
  final bool isStale;
  final bool isExpired;
  final int ageInSeconds;
  final int staleThresholdSeconds;

  SwrCacheStatus({
    required this.isCached,
    required this.isStale,
    required this.isExpired,
    required this.ageInSeconds,
    required this.staleThresholdSeconds,
  });

  String get statusText {
    if (!isCached) return 'Önbellek yok';
    if (isExpired) return 'Süresi dolmuş';
    if (isStale) return 'Bayat (${ageInSeconds}s)';
    return 'Taze (${ageInSeconds}s)';
  }

  double get freshnessPercentage {
    if (!isCached) return 0.0;
    return (1 - (ageInSeconds / staleThresholdSeconds)).clamp(0.0, 1.0);
  }
}

// Riverpod Providers
final swrStrategyProvider = Provider<SwrStrategy>((ref) {
  throw UnimplementedError('CacheManager henüz başlatılmadı');
});

// StateNotifier ile SWR yönetimi
class SwrProductsNotifier
    extends StateNotifier<AsyncValue<SwrResult<List<Product>>>> {
  final SwrStrategy _strategy;
  bool _isRevalidating = false;

  SwrProductsNotifier(this._strategy) : super(const AsyncValue.loading());

  Future<void> loadProducts() async {
    try {
      // İlk veriyi al
      final result = await _strategy.getProducts();
      state = AsyncValue.data(result);

      // Eğer veri bayat ise, arka planda yenile
      if (result.isStale && !_isRevalidating) {
        _revalidate();
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> _revalidate() async {
    _isRevalidating = true;

    try {
      // Mevcut state'i revalidating olarak işaretle
      state.whenData((currentResult) {
        state = AsyncValue.data(currentResult.copyWith(isRevalidating: true));
      });

      // Arka planda yeni veriyi çek
      final newProducts = await _strategy.revalidate();

      // State'i güncelle
      state = AsyncValue.data(
        SwrResult(
          data: newProducts,
          isStale: false,
          isRevalidating: false,
          source: DataSource.network,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    } finally {
      _isRevalidating = false;
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    await loadProducts();
  }
}

final swrProductsProvider =
    StateNotifierProvider<
      SwrProductsNotifier,
      AsyncValue<SwrResult<List<Product>>>
    >((ref) {
      final strategy = ref.watch(swrStrategyProvider);
      final notifier = SwrProductsNotifier(strategy);
      notifier.loadProducts();
      return notifier;
    });

final swrCacheStatusProvider = Provider<SwrCacheStatus>((ref) {
  final strategy = ref.watch(swrStrategyProvider);
  return strategy.getCacheStatus();
});
