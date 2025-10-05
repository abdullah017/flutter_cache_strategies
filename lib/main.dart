import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/cache/cache_manager.dart';
import 'services/mock_api_service.dart';
import 'strategies/ttl_strategy.dart';
import 'strategies/swr_strategy.dart';
import 'strategies/etag_strategy.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cache Manager'ı başlat
  final cacheManager = await CacheManager.create();
  final apiService = MockApiService();

  runApp(
    ProviderScope(
      overrides: [
        // TTL Strategy Provider
        ttlStrategyProvider.overrideWithValue(
          TtlStrategy(
            cacheManager: cacheManager,
            apiService: apiService,
            ttl: const Duration(seconds: 30),
          ),
        ),

        // SWR Strategy Provider
        swrStrategyProvider.overrideWithValue(
          SwrStrategy(
            cacheManager: cacheManager,
            apiService: apiService,
            staleTime: const Duration(seconds: 10),
            cacheTime: const Duration(minutes: 5),
          ),
        ),

        // ETag Strategy Provider
        etagStrategyProvider.overrideWithValue(
          EtagStrategy(
            cacheManager: cacheManager,
            apiService: apiService,
            cacheTime: const Duration(minutes: 30),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Cache Strategies',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
