import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../strategies/ttl_strategy.dart';
import '../widgets/product_card.dart';
import '../widgets/cache_status_card.dart';

class TtlScreen extends ConsumerWidget {
  const TtlScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(ttlProductsProvider);
    final cacheStatus = ref.watch(ttlCacheStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('TTL Strategy'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(ttlProductsProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final strategy = ref.read(ttlStrategyProvider);
              await strategy.clearCache();
              ref.invalidate(ttlProductsProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Önbellek Durumu
          CacheStatusCard(
            title: 'TTL Cache Status',
            status: cacheStatus.statusText,
            color: cacheStatus.isExpired ? Colors.red : Colors.green,
            details: [
              'Kalan Süre: ${cacheStatus.remainingSeconds}s',
              'Toplam TTL: ${cacheStatus.totalSeconds}s',
              'Önbellek: ${cacheStatus.isCached ? "Var" : "Yok"}',
            ],
            progress: cacheStatus.progressPercentage,
          ),

          // Strateji Açıklaması
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TTL (Time-To-Live) Stratejisi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Önbellek belirli bir süre (30 saniye) sonra otomatik olarak sona erer. '
                  'Süresi dolmuş veri asla kullanılmaz, her zaman API\'den yeni veri çekilir.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // Ürün Listesi
          Expanded(
            child: productsAsync.when(
              data: (products) {
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(ttlProductsProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      return ProductCard(product: products[index]);
                    },
                  ),
                );
              },
              loading: () => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('API\'den veri çekiliyor...'),
                  ],
                ),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text('Hata: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.invalidate(ttlProductsProvider);
                      },
                      child: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
