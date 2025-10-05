import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../strategies/etag_strategy.dart';
import '../widgets/product_card.dart';
import '../widgets/cache_status_card.dart';

class EtagScreen extends ConsumerWidget {
  const EtagScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(etagProductsProvider);
    final cacheStatus = ref.watch(etagCacheStatusProvider);
    final stats = ref.watch(etagStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ETag Strategy'),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(etagProductsProvider.notifier).refresh();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final strategy = ref.read(etagStrategyProvider);
              await strategy.clearCache();
              ref.read(etagProductsProvider.notifier).resetStats();
              ref.read(etagProductsProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Önbellek Durumu
          CacheStatusCard(
            title: 'ETag Cache Status',
            status: cacheStatus.statusText,
            color: Colors.purple,
            details: [
              'Önbellek Yaşı: ${cacheStatus.ageInSeconds}s',
              'Toplam İstek: ${stats.requestCount}',
              '304 (Not Modified): ${stats.notModifiedCount}',
              '200 (Modified): ${stats.modifiedCount}',
            ],
            progress: stats.requestCount > 0
                ? stats.notModifiedCount / stats.requestCount
                : 0.0,
          ),

          // Bandwidth Savings
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.save_alt, color: Colors.green, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bandwidth Tasarrufu',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '%${stats.bandwidthSavingsPercentage.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.green.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Strateji Açıklaması
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ETag Stratejisi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.purple.shade900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Her istek için sunucuya ETag gönderir. '
                  'Eğer içerik değişmemişse (304), önbellekteki veriyi kullanır. '
                  'Bu sayede bandwidth tasarrufu sağlar.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),

          // Ürün Listesi
          Expanded(
            child: productsAsync.when(
              data: (result) {
                return RefreshIndicator(
                  onRefresh: () async {
                    await ref.read(etagProductsProvider.notifier).refresh();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: result.data.length,
                    itemBuilder: (context, index) {
                      return ProductCard(
                        product: result.data[index],
                        badge: result.isModified
                            ? '200 OK'
                            : '304 Not Modified',
                        badgeColor: result.isModified
                            ? Colors.green
                            : Colors.orange,
                      );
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
                    Text('ETag kontrolü yapılıyor...'),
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
                        ref.read(etagProductsProvider.notifier).refresh();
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
