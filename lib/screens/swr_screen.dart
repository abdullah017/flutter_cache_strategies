import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../strategies/swr_strategy.dart';
import '../widgets/product_card.dart';
import '../widgets/cache_status_card.dart';

class SwrScreen extends ConsumerWidget {
  const SwrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(swrProductsProvider);
    final cacheStatus = ref.watch(swrCacheStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SWR Strategy'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(swrProductsProvider.notifier).refresh();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final strategy = ref.read(swrStrategyProvider);
              await strategy.clearCache();
              ref.read(swrProductsProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Önbellek Durumu
          CacheStatusCard(
            title: 'SWR Cache Status',
            status: cacheStatus.statusText,
            color: cacheStatus.isStale ? Colors.orange : Colors.green,
            details: [
              'Yaş: ${cacheStatus.ageInSeconds}s',
              'Bayat Sınırı: ${cacheStatus.staleThresholdSeconds}s',
              'Önbellek: ${cacheStatus.isCached ? "Var" : "Yok"}',
            ],
            progress: cacheStatus.freshnessPercentage,
          ),

          // Strateji Açıklaması
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SWR (Stale-While-Revalidate) Stratejisi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Önce önbellekteki (bayat olsa bile) veriyi gösterir, '
                  'ardından arka planda yeni veriyi çeker ve günceller. '
                  'Bayat süre: 10 saniye',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // Ürün Listesi
          Expanded(
            child: productsAsync.when(
              data: (result) {
                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(swrProductsProvider.notifier).refresh();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: result.data.length,
                        itemBuilder: (context, index) {
                          return ProductCard(
                            product: result.data[index],
                            badge: result.source == DataSource.cache
                                ? 'CACHE'
                                : 'NETWORK',
                            badgeColor: result.source == DataSource.cache
                                ? Colors.orange
                                : Colors.green,
                          );
                        },
                      ),
                    ),

                    // Revalidating indicator
                    if (result.isRevalidating)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          color: Colors.orange.shade100,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.orange.shade900,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Arka planda güncelleniyor...',
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
              loading: () => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Veri yükleniyor...'),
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
                        ref.read(swrProductsProvider.notifier).refresh();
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
