/// Önbellekteki bir girdinin temsilidir
class CacheEntry<T> {
  final T data;
  final DateTime cachedAt;
  final Duration ttl;
  final String? etag;

  CacheEntry({
    required this.data,
    required this.cachedAt,
    required this.ttl,
    this.etag,
  });

  /// Önbellek süresi dolmuş mu?
  bool isExpired() {
    return DateTime.now().difference(cachedAt) > ttl;
  }

  /// Önbellek bayat mı? (expire olmamış ama yenilenmeye aday)
  bool isStale(Duration staleThreshold) {
    return DateTime.now().difference(cachedAt) > staleThreshold;
  }

  /// Kalan süre (saniye cinsinden)
  int get remainingSeconds {
    final elapsed = DateTime.now().difference(cachedAt);
    final remaining = ttl - elapsed;
    return remaining.isNegative ? 0 : remaining.inSeconds;
  }

  /// Yaş (saniye cinsinden)
  int get ageInSeconds {
    return DateTime.now().difference(cachedAt).inSeconds;
  }

  CacheEntry<T> copyWith({
    T? data,
    DateTime? cachedAt,
    Duration? ttl,
    String? etag,
  }) {
    return CacheEntry<T>(
      data: data ?? this.data,
      cachedAt: cachedAt ?? this.cachedAt,
      ttl: ttl ?? this.ttl,
      etag: etag ?? this.etag,
    );
  }
}
