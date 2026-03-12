import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:badges/badges.dart' as badges;
import 'package:shimmer/shimmer.dart';
import '../../services/product_service.dart';
import '../../services/cart_service.dart';
import '../../core/providers/location_provider.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/l10n/app_strings.dart';
import 'widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(trendingProductsProvider);
    final cartCount = ref.watch(cartProvider).length;
    final locationAsync = ref.watch(locationProvider);
    final s = ref.s;

    // City label for AppBar
    final cityLabel = locationAsync.when(
      data: (loc) {
        if (loc == null) return null;
        final isRu = ref.read(localeProvider).languageCode == 'ru';
        return isRu ? loc.displayCity : loc.displayCityEn;
      },
      loading: () => null,
      error: (e, st) => null,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TRENDS',
              style: TextStyle(
                color: Color(0xFFFF3B5C),
                fontWeight: FontWeight.w900,
                fontSize: 22,
                letterSpacing: 4,
              ),
            ),
            if (cityLabel != null)
              GestureDetector(
                onTap: () => context.push('/profile'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on, color: Colors.white54, size: 11),
                    const SizedBox(width: 2),
                    Text(
                      cityLabel,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          // Cart icon with badge
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: badges.Badge(
              showBadge: cartCount > 0,
              badgeContent: Text(
                '$cartCount',
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
              badgeStyle: const badges.BadgeStyle(
                badgeColor: Color(0xFFFF3B5C),
              ),
              child: IconButton(
                icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
                onPressed: () => context.push('/cart'),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: productsAsync.when(
        data: (products) => Stack(
          children: [
            // TikTok-style vertical feed
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: products.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (_, i) => ProductCard(
                product: products[i],
                onAddToCart: () {
                  ref.read(cartProvider.notifier).addItem(products[i]);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${products[i].title} — ${s.addedToCart}'),
                      backgroundColor: const Color(0xFF1A1A1A),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),

            // Scroll indicator (right side dots)
            Positioned(
              right: 6,
              top: 0,
              bottom: 0,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    products.length.clamp(0, 8),
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      width: 4,
                      height: i == _currentIndex ? 20 : 6,
                      decoration: BoxDecoration(
                        color: i == _currentIndex
                            ? const Color(0xFFFF3B5C)
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        loading: () => _ShimmerLoading(),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, color: Colors.white24, size: 48),
              const SizedBox(height: 16),
              Text(
                s.noTrends,
                style: const TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.refresh(trendingProductsProvider),
                child: Text(s.retry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF1A1A1A),
      highlightColor: const Color(0xFF2A2A2A),
      child: Container(
        color: const Color(0xFF1A1A1A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Container(color: Colors.white)),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 24, width: 200, color: Colors.white),
                  const SizedBox(height: 12),
                  Container(
                      height: 16, width: 120, color: Colors.white),
                  const SizedBox(height: 16),
                  Container(
                      height: 44, width: double.infinity, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
