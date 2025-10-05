import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/cache/cache_manager.dart';
import '../models/product.dart';
import '../services/mock_api_service.dart';

/// TTL (Time-To-Live) Stratejisi
///
/// Önbellek belirli bir süre sonra otomatik olarak sona erer.
/// Süresi dolmuş veri asla kullanılmaz, her zaman yeni veri çekilir.
class TtlStrategy {
  final CacheManager _cacheManager;
  final MockApiService _apiService;
  final Duration ttl;

  TtlStrategy({
    required CacheManager cacheManager,
    required MockApiService apiService,
    this.ttl = const Duration(seconds: 30),
  }) : _cacheManager = cacheManager,
       _apiService = apiService;

  static const String _cacheKey = 'ttl_products';

  /// Ürünleri getir (TTL stratejisi)
  Future<List<Product>> getProducts() async {
    // 1. Önbellekten oku
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    // 2. Önbellek varsa VE süresi dolmamışsa, onu döndür
    if (cached != null && !cached.isExpired()) {
      return cached.data;
    }

    // 3. Önbellek yoksa veya süresi dolmuşsa, API'den çek
    final response = await _apiService.getProducts();
    final products = (response['data'] as List)
        .map((json) => Product.fromJson(json as Map<String, dynamic>))
        .toList();

    // 4. Yeni veriyi önbelleğe kaydet
    await _cacheManager.set(_cacheKey, {
      'products': products.map((p) => p.toJson()).toList(),
    }, ttl: ttl);

    return products;
  }

  /// Önbelleği manuel olarak temizle
  Future<void> clearCache() async {
    await _cacheManager.delete(_cacheKey);
  }

  /// Önbellek durumunu kontrol et
  TtlCacheStatus getCacheStatus() {
    final cached = _cacheManager.get<List<Product>>(_cacheKey, (json) {
      final list = json['products'] as List;
      return list
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    });

    if (cached == null) {
      return TtlCacheStatus(
        isCached: false,
        isExpired: false,
        remainingSeconds: 0,
        totalSeconds: ttl.inSeconds,
      );
    }

    return TtlCacheStatus(
      isCached: true,
      isExpired: cached.isExpired(),
      remainingSeconds: cached.remainingSeconds,
      totalSeconds: ttl.inSeconds,
    );
  }
}

/// TTL önbellek durumu
class TtlCacheStatus {
  final bool isCached;
  final bool isExpired;
  final int remainingSeconds;
  final int totalSeconds;

  TtlCacheStatus({
    required this.isCached,
    required this.isExpired,
    required this.remainingSeconds,
    required this.totalSeconds,
  });

  double get progressPercentage {
    if (!isCached) return 0.0;
    return (remainingSeconds / totalSeconds).clamp(0.0, 1.0);
  }

  String get statusText {
    if (!isCached) return 'Önbellek yok';
    if (isExpired) return 'Süresi dolmuş';
    return '$remainingSeconds saniye kaldı';
  }
}

// Riverpod Providers
final ttlStrategyProvider = Provider<TtlStrategy>((ref) {
  throw UnimplementedError('CacheManager henüz başlatılmadı');
});

final ttlProductsProvider = FutureProvider<List<Product>>((ref) async {
  final strategy = ref.watch(ttlStrategyProvider);
  return strategy.getProducts();
});

final ttlCacheStatusProvider = Provider<TtlCacheStatus>((ref) {
  final strategy = ref.watch(ttlStrategyProvider);
  return strategy.getCacheStatus();
});
