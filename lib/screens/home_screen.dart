import 'package:flutter/material.dart';
import 'ttl_screen.dart';
import 'swr_screen.dart';
import 'etag_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Cache Strategies'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık
            Text(
              'Önbellek Stratejilerini Keşfedin',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Flutter\'da bayat verileri yönetmek için üç farklı strateji',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 24),

            // TTL Strategy Card
            _StrategyCard(
              title: 'TTL (Time-To-Live)',
              description:
                  'Önbellek belirli bir süre sonra otomatik olarak sona erer. '
                  'Süresi dolmuş veri asla kullanılmaz.',
              icon: Icons.timer,
              color: Colors.blue,
              features: [
                'Basit ve öngörülebilir',
                'Otomatik süre sonu',
                'Tutarlı veri',
              ],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TtlScreen()),
                );
              },
            ),

            const SizedBox(height: 16),

            // SWR Strategy Card
            _StrategyCard(
              title: 'SWR (Stale-While-Revalidate)',
              description:
                  'Önce önbellekteki veriyi göster, ardından arka planda yenile. '
                  'Hızlı UX, güncel veri.',
              icon: Icons.update,
              color: Colors.orange,
              features: [
                'Anında yükleme',
                'Arka plan güncellemesi',
                'Optimum UX',
              ],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SwrScreen()),
                );
              },
            ),

            const SizedBox(height: 16),

            // ETag Strategy Card
            _StrategyCard(
              title: 'ETag (Entity Tag)',
              description:
                  'Sunucuya ETag gönder, değişiklik yoksa 304 al. '
                  'Bandwidth tasarrufu sağla.',
              icon: Icons.compare_arrows,
              color: Colors.purple,
              features: [
                'Bandwidth tasarrufu',
                'Sunucu doğrulaması',
                'Akıllı güncelleme',
              ],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EtagScreen()),
                );
              },
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _StrategyCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> features;
  final VoidCallback onTap;

  const _StrategyCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.features,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: color, size: 20),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: features.map((feature) {
                  return Chip(
                    label: Text(
                      feature,
                      style: TextStyle(fontSize: 12, color: color),
                    ),
                    backgroundColor: color.withOpacity(0.1),
                    side: BorderSide(color: color.withOpacity(0.3)),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  final String title;
  final String ttl;
  final String swr;
  final String etag;

  const _ComparisonRow({
    required this.title,
    required this.ttl,
    required this.swr,
    required this.etag,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(ttl, textAlign: TextAlign.center)),
          Expanded(child: Text(swr, textAlign: TextAlign.center)),
          Expanded(child: Text(etag, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}
