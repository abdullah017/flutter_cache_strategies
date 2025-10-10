# Flutter Cache Strategies Demo

Flutter'da **bayat verileri yönetmek** için üç farklı önbellekleme stratejisini gösteren interaktif bir demo uygulaması.

## 📚 İçindekiler

- [Özellikler](#-özellikler)
- [Önbellek Stratejileri](#-önbellek-stratejileri)
- [Kurulum](#-kurulum)
- [Kullanım](#-kullanım)
- [Mimari](#-mimari)


## ✨ Özellikler

- ⏰ **TTL (Time-To-Live)** stratejisi
- 🔄 **SWR (Stale-While-Revalidate)** stratejisi
- 🏷️ **ETag (Entity Tag)** stratejisi
- 📊 Her stratejinin görsel karşılaştırması
- 🎨 Modern ve kullanıcı dostu arayüz
- 📱 Responsive tasarım
- 🔍 Gerçek zamanlı önbellek durumu izleme

## 🎯 Önbellek Stratejileri

### 1. TTL (Time-To-Live) Stratejisi

**Ne zaman kullanılır?**
- Verilerin belirli bir süre boyunca geçerli olduğu durumlarda
- Basit ve öngörülebilir önbellekleme gerektiğinde
- Haber uygulamaları, sosyal medya feed'leri

**Nasıl çalışır?**
```dart
final cached = cacheManager.get(key);

if (cached != null && !cached.isExpired()) {
  return cached.data;  // Önbellekten döndür
}

// API'den yeni veri çek
final data = await api.fetch();
cacheManager.set(key, data, ttl: Duration(seconds: 30));
```

**Avantajları:**
- ✅ Basit implementasyon
- ✅ Öngörülebilir davranış
- ✅ Tutarlı veri

**Dezavantajları:**
- ❌ Süresi dolana kadar bayat veri gösterilmez
- ❌ Kullanıcı bekler

### 2. SWR (Stale-While-Revalidate) Stratejisi

**Ne zaman kullanılır?**
- Hızlı kullanıcı deneyimi kritik olduğunda
- Bayat veri göstermek kabul edilebilir olduğunda
- E-ticaret uygulamaları, ürün katalogları

**Nasıl çalışır?**
```dart
final cached = cacheManager.get(key);

if (cached != null) {
  // 1. Önce cache'i döndür (bayat bile olsa)
  emit(cached.data);

  // 2. Arka planda yenile
  if (cached.isStale()) {
    final fresh = await api.fetch();
    cacheManager.set(key, fresh);
    emit(fresh);  // Güncel veriyi emit et
  }
}
```

**Avantajları:**
- ✅ Anında yükleme
- ✅ Otomatik arka plan güncellemesi
- ✅ Mükemmel UX

**Dezavantajları:**
- ❌ Geçici olarak bayat veri gösterilir
- ❌ Biraz daha karmaşık

### 3. ETag (Entity Tag) Stratejisi

**Ne zaman kullanılır?**
- Bandwidth tasarrufu önemli olduğunda
- Sunucu desteği varsa
- Büyük veri setleri

**Nasıl çalışır?**
```dart
final cached = cacheManager.get(key);

// API'ye ETag ile istek at
final response = await api.fetch(
  headers: {'If-None-Match': cached?.etag}
);

if (response.statusCode == 304) {
  // Değişiklik yok, cache'i kullan
  return cached.data;
}

// 200 OK - Yeni veri var
cacheManager.set(key, response.data, etag: response.etag);
return response.data;
```

**Avantajları:**
- ✅ Bandwidth tasarrufu (%50-80)
- ✅ Sunucu doğrulaması
- ✅ Her zaman güncel veri

**Dezavantajları:**
- ❌ Sunucu desteği gerekli
- ❌ Her istekte network gerekli

## 📥 Kurulum

1. **Projeyi klonlayın:**
```bash
git clone https://github.com/yourusername/flutter_cache_example_app.git
cd flutter_cache_example_app
```

2. **Bağımlılıkları yükleyin:**
```bash
flutter pub get
```

3. **Uygulamayı çalıştırın:**
```bash
flutter run
```

## 🚀 Kullanım

### Temel Kullanım

1. **Ana ekrandan** bir strateji seçin
2. **Ürün listesini** görüntüleyin
3. **Refresh** butonu ile yeniden yükleyin
4. **Önbellek durumunu** gözlemleyin

### Test Senaryoları

#### TTL Stratejisi Test:
1. Ürünleri yükleyin
2. 30 saniye bekleyin
3. Refresh yapın - Yeni veri çekildiğini görün

#### SWR Stratejisi Test:
1. Ürünleri yükleyin (cache'den)
2. Hemen arka plan güncellemesini görün
3. 10 saniye sonra refresh - Bayat veri + revalidation

#### ETag Stratejisi Test:
1. Ürünleri yükleyin (200 OK)
2. Refresh yapın - 304 Not Modified görün
3. Mock API'de veri değiştirin
4. Refresh yapın - 200 OK görün

## 🏗️ Mimari

### Klasör Yapısı

```
lib/
├── core/
│   └── cache/
│       ├── cache_entry.dart      # Önbellek entry modeli
│       └── cache_manager.dart    # SharedPreferences wrapper
├── models/
│   └── product.dart              # Ürün modeli
├── services/
│   └── mock_api_service.dart     # Mock API
├── strategies/
│   ├── ttl_strategy.dart         # TTL implementasyonu
│   ├── swr_strategy.dart         # SWR implementasyonu
│   └── etag_strategy.dart        # ETag implementasyonu
├── screens/
│   ├── home_screen.dart          # Ana ekran
│   ├── ttl_screen.dart           # TTL demo
│   ├── swr_screen.dart           # SWR demo
│   └── etag_screen.dart          # ETag demo
├── widgets/
│   ├── product_card.dart         # Ürün kartı
│   └── cache_status_card.dart    # Önbellek durum kartı
└── main.dart                      # Uygulama entry point
```

### Kullanılan Teknolojiler

- **Flutter** - UI Framework
- **Riverpod** - State Management
- **SharedPreferences** - Local Storage
- **Dio** - HTTP Client (ETag için)
- **Intl** - Formatting

### Kullanım Önerileri

**TTL kullanın:**
- Basit önbellekleme yeterli
- Veri sık değişmiyor
- Haber, blog içerikleri

**SWR kullanın:**
- UX kritik
- Bayat veri kabul edilebilir
- Sosyal medya, ürün katalogları

**ETag kullanın:**
- Bandwidth maliyeti yüksek
- Büyük veri setleri
- Sunucu desteği var

## 📝 Örnek Kodlar

### TTL Provider Kullanımı

```dart
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final strategy = ref.watch(ttlStrategyProvider);
  return strategy.getProducts();
});
```

### SWR Provider Kullanımı

```dart
final swrProductsProvider = StateNotifierProvider<
  SwrProductsNotifier,
  AsyncValue<SwrResult<List<Product>>>
>((ref) {
  final strategy = ref.watch(swrStrategyProvider);
  return SwrProductsNotifier(strategy);
});
```

### ETag Provider Kullanımı

```dart
final etagProductsProvider = StateNotifierProvider<
  EtagProductsNotifier,
  AsyncValue<EtagResult<List<Product>>>
>((ref) {
  final strategy = ref.watch(etagStrategyProvider);
  return EtagProductsNotifier(strategy);
});
```


##  Ekran Görüntüleri

<img width="400" height="2868" alt="Simulator Screenshot - iPhone 17 Pro Max - 2025-10-05 at 13 57 19" src="https://github.com/user-attachments/assets/a10d6e1d-7cb3-41d4-bc7e-ae2767c9c90c" />
<img width="400" height="2868" alt="Simulator Screenshot - iPhone 17 Pro Max - 2025-10-05 at 13 57 14" src="https://github.com/user-attachments/assets/432a90f9-52c3-4c52-bab8-b4e7029f85ba" />
<img width="400" height="2868" alt="Simulator Screenshot - iPhone 17 Pro Max - 2025-10-05 at 13 57 10" src="https://github.com/user-attachments/assets/cf000954-8f6e-48ac-b1a7-d60bbff596de" />




## 🤝 Katkıda Bulunma

1. Fork'layın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit'leyin (`git commit -m 'feat: Add amazing feature'`)
4. Push'layın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📚 Kaynaklar

- [Medium Makalesi](https://medium.com/@abdullahtas/flutterda-%C3%B6nbellek-stratejileriyle-bayat-verileri-nas%C4%B1l-y%C3%B6netiriz-26858158a86c) - Detaylı açıklama
- [Flutter Docs](https://flutter.dev/docs)
- [Riverpod Docs](https://riverpod.dev)
- [HTTP Caching](https://developer.mozilla.org/en-US/docs/Web/HTTP/Caching)

## 👨‍💻 Geliştirici

**Abdullah Taş** - [GitHub](https://github.com/yourusername)

---

⭐ Projeyi beğendiyseniz yıldız vermeyi unutmayın!
