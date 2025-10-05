import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'cache_entry.dart';

/// Basit önbellek yöneticisi
class CacheManager {
  final SharedPreferences _prefs;

  CacheManager(this._prefs);

  static Future<CacheManager> create() async {
    final prefs = await SharedPreferences.getInstance();
    return CacheManager(prefs);
  }

  /// Veriyi önbelleğe kaydet
  Future<void> set<T>(
    String key,
    T data, {
    required Duration ttl,
    String? etag,
  }) async {
    final entry = CacheEntry<T>(
      data: data,
      cachedAt: DateTime.now(),
      ttl: ttl,
      etag: etag,
    );

    final serialized = _serializeEntry(entry);
    await _prefs.setString(key, serialized);
  }

  /// Önbellekten veri oku
  CacheEntry<T>? get<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final serialized = _prefs.getString(key);
    if (serialized == null) return null;

    return _deserializeEntry<T>(serialized, fromJson);
  }

  /// Önbellekten sil
  Future<void> delete(String key) async {
    await _prefs.remove(key);
  }

  /// Tüm önbelleği temizle
  Future<void> clear() async {
    await _prefs.clear();
  }

  /// Entry'yi JSON string'e çevir
  String _serializeEntry<T>(CacheEntry<T> entry) {
    return jsonEncode({
      'data': entry.data,
      'cachedAt': entry.cachedAt.toIso8601String(),
      'ttl': entry.ttl.inMilliseconds,
      'etag': entry.etag,
    });
  }

  /// JSON string'den Entry oluştur
  CacheEntry<T> _deserializeEntry<T>(
    String serialized,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final json = jsonDecode(serialized) as Map<String, dynamic>;

    return CacheEntry<T>(
      data: fromJson(json['data'] as Map<String, dynamic>),
      cachedAt: DateTime.parse(json['cachedAt'] as String),
      ttl: Duration(milliseconds: json['ttl'] as int),
      etag: json['etag'] as String?,
    );
  }
}
