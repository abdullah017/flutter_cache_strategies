import 'dart:math';
import '../models/product.dart';

/// Mock API servisi - Gerçek bir backend simülasyonu
/// Her stratejiyi test edebilmek için farklı senaryolar sunar
class MockApiService {
  // Simüle edilmiş gecikme
  static const Duration networkDelay = Duration(seconds: 2);

  // Ürün veritabanı simülasyonu
  static final List<Product> _database = [
    Product(
      id: '1',
      name: 'iPhone 15 Pro',
      description: 'Apple\'ın en son model akıllı telefonu',
      price: 42999.99,
      imageUrl: 'https://via.placeholder.com/150/0000FF/FFFFFF?text=iPhone+15',
      stock: 15,
      lastUpdated: DateTime.now(),
    ),
    Product(
      id: '2',
      name: 'MacBook Air M2',
      description: 'Hafif ve güçlü dizüstü bilgisayar',
      price: 32999.99,
      imageUrl: 'https://via.placeholder.com/150/FF0000/FFFFFF?text=MacBook',
      stock: 8,
      lastUpdated: DateTime.now(),
    ),
    Product(
      id: '3',
      name: 'AirPods Pro',
      description: 'Aktif gürültü önleme özellikli kablosuz kulaklık',
      price: 8999.99,
      imageUrl: 'https://via.placeholder.com/150/00FF00/FFFFFF?text=AirPods',
      stock: 42,
      lastUpdated: DateTime.now(),
    ),
    Product(
      id: '4',
      name: 'iPad Pro 12.9"',
      description: 'M2 çipli profesyonel tablet',
      price: 38999.99,
      imageUrl: 'https://via.placeholder.com/150/FFFF00/000000?text=iPad',
      stock: 5,
      lastUpdated: DateTime.now(),
    ),
    Product(
      id: '5',
      name: 'Apple Watch Series 9',
      description: 'Gelişmiş sağlık ve fitness özellikleri',
      price: 14999.99,
      imageUrl: 'https://via.placeholder.com/150/FF00FF/FFFFFF?text=Watch',
      stock: 23,
      lastUpdated: DateTime.now(),
    ),
  ];

  // ETag simülasyonu için sürüm numarası
  static int _version = 1;

  /// Tüm ürünleri getir
  Future<Map<String, dynamic>> getProducts({String? ifNoneMatch}) async {
    // Network gecikmesi simülasyonu
    await Future.delayed(networkDelay);

    // ETag kontrolü
    final currentETag = 'v$_version';
    if (ifNoneMatch != null && ifNoneMatch == currentETag) {
      // 304 Not Modified
      return {'statusCode': 304, 'etag': currentETag, 'data': null};
    }

    // Bazen stok güncelle (gerçek dünya simülasyonu)
    _randomlyUpdateStock();

    // 200 OK
    return {
      'statusCode': 200,
      'etag': currentETag,
      'data': _database.map((p) => p.toJson()).toList(),
    };
  }

  /// Tek bir ürünü getir
  Future<Map<String, dynamic>> getProduct(
    String id, {
    String? ifNoneMatch,
  }) async {
    await Future.delayed(networkDelay);

    final product = _database.firstWhere(
      (p) => p.id == id,
      orElse: () => throw Exception('Ürün bulunamadı'),
    );

    final currentETag = 'v$_version-$id';
    if (ifNoneMatch != null && ifNoneMatch == currentETag) {
      return {'statusCode': 304, 'etag': currentETag, 'data': null};
    }

    return {'statusCode': 200, 'etag': currentETag, 'data': product.toJson()};
  }

  /// Stok güncelleme (manuel tetikleme için)
  void updateStock(String productId, int newStock) {
    final index = _database.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _database[index] = _database[index].copyWith(
        stock: newStock,
        lastUpdated: DateTime.now(),
      );
      _version++; // ETag versiyonunu artır
    }
  }

  /// Fiyat güncelleme
  void updatePrice(String productId, double newPrice) {
    final index = _database.indexWhere((p) => p.id == productId);
    if (index != -1) {
      _database[index] = _database[index].copyWith(
        price: newPrice,
        lastUpdated: DateTime.now(),
      );
      _version++;
    }
  }

  /// Rastgele stok güncellemesi (gerçek dünya simülasyonu)
  void _randomlyUpdateStock() {
    final random = Random();
    if (random.nextDouble() < 0.3) {
      // %30 ihtimalle stok güncelle
      final productIndex = random.nextInt(_database.length);
      final stockChange = random.nextInt(10) - 5; // -5 ile +5 arası değişim

      final product = _database[productIndex];
      final newStock = max(0, product.stock + stockChange);

      _database[productIndex] = product.copyWith(
        stock: newStock,
        lastUpdated: DateTime.now(),
      );

      _version++;
    }
  }

  /// Tüm stokları sıfırla (reset butonu için)
  void resetDatabase() {
    _database.clear();
    _database.addAll([
      Product(
        id: '1',
        name: 'iPhone 15 Pro',
        description: 'Apple\'ın en son model akıllı telefonu',
        price: 42999.99,
        imageUrl:
            'https://via.placeholder.com/150/0000FF/FFFFFF?text=iPhone+15',
        stock: 15,
        lastUpdated: DateTime.now(),
      ),
      Product(
        id: '2',
        name: 'MacBook Air M2',
        description: 'Hafif ve güçlü dizüstü bilgisayar',
        price: 32999.99,
        imageUrl: 'https://via.placeholder.com/150/FF0000/FFFFFF?text=MacBook',
        stock: 8,
        lastUpdated: DateTime.now(),
      ),
      Product(
        id: '3',
        name: 'AirPods Pro',
        description: 'Aktif gürültü önleme özellikli kablosuz kulaklık',
        price: 8999.99,
        imageUrl: 'https://via.placeholder.com/150/00FF00/FFFFFF?text=AirPods',
        stock: 42,
        lastUpdated: DateTime.now(),
      ),
      Product(
        id: '4',
        name: 'iPad Pro 12.9"',
        description: 'M2 çipli profesyonel tablet',
        price: 38999.99,
        imageUrl: 'https://via.placeholder.com/150/FFFF00/000000?text=iPad',
        stock: 5,
        lastUpdated: DateTime.now(),
      ),
      Product(
        id: '5',
        name: 'Apple Watch Series 9',
        description: 'Gelişmiş sağlık ve fitness özellikleri',
        price: 14999.99,
        imageUrl: 'https://via.placeholder.com/150/FF00FF/FFFFFF?text=Watch',
        stock: 23,
        lastUpdated: DateTime.now(),
      ),
    ]);
    _version = 1;
  }

  /// Mevcut veritabanını al (test amaçlı)
  List<Product> get currentDatabase => List.unmodifiable(_database);

  /// Mevcut versiyonu al
  int get currentVersion => _version;
}
