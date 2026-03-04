import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../models/product.dart';
import '../../services/product_service.dart';
import '../../services/cart_service.dart';
import 'widgets/video_player_widget.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _imageIndex = 0;
  bool _showVideo = true;

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.productId));

    return productAsync.when(
      data: (product) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: CustomScrollView(
          slivers: [
            _ImageAppBar(
              product: product,
              imageIndex: _imageIndex,
              onImageChanged: (i) => setState(() => _imageIndex = i),
              showVideo: _showVideo && product.videoUrl != null,
              onToggleVideo: product.videoUrl != null
                  ? () => setState(() => _showVideo = !_showVideo)
                  : null,
            ),
            _ProductInfo(product: product),
          ],
        ),
        bottomNavigationBar: _BuyBar(product: product),
      ),
      loading: () => const Scaffold(
        backgroundColor: Color(0xFF0A0A0A),
        body:
            Center(child: CircularProgressIndicator(color: Color(0xFFFF3B5C))),
      ),
      error: (e, _) => Scaffold(
        backgroundColor: const Color(0xFF0A0A0A),
        body: Center(
            child: Text('Error: $e',
                style: const TextStyle(color: Colors.white))),
      ),
    );
  }
}

// ─── Image carousel app bar ────────────────────────────────────────────────

class _ImageAppBar extends StatelessWidget {
  final Product product;
  final int imageIndex;
  final ValueChanged<int> onImageChanged;
  final bool showVideo;
  final VoidCallback? onToggleVideo;

  const _ImageAppBar({
    required this.product,
    required this.imageIndex,
    required this.onImageChanged,
    required this.showVideo,
    this.onToggleVideo,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 380,
      pinned: true,
      backgroundColor: const Color(0xFF0A0A0A),
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
              color: Colors.black54, shape: BoxShape.circle),
          child: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white, size: 18),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          children: [
            // Video or Image carousel
            if (showVideo && product.videoUrl != null)
              Positioned.fill(
                child: ProductVideoPlayer(videoUrl: product.videoUrl!),
              )
            else ...[
              CarouselSlider(
                items: product.images
                    .map((url) => CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (_, __) =>
                              Container(color: const Color(0xFF1A1A1A)),
                        ))
                    .toList(),
                options: CarouselOptions(
                  height: 380,
                  viewportFraction: 1.0,
                  enableInfiniteScroll: product.images.length > 1,
                  onPageChanged: (i, _) => onImageChanged(i),
                ),
              ),
              if (product.images.length > 1)
                Positioned(
                  bottom: 20,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: AnimatedSmoothIndicator(
                      activeIndex: imageIndex,
                      count: product.images.length,
                      effect: const WormEffect(
                        dotWidth: 8,
                        dotHeight: 8,
                        activeDotColor: Color(0xFFFF3B5C),
                        dotColor: Colors.white30,
                      ),
                    ),
                  ),
                ),
            ],

            // Gradient overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 80,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xFF0A0A0A)],
                  ),
                ),
              ),
            ),

            // Video / Photos toggle button
            if (onToggleVideo != null)
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: onToggleVideo,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          showVideo
                              ? Icons.photo_library_outlined
                              : Icons.play_circle_outline,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          showVideo ? 'Photos' : 'Video',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Product info sliver ───────────────────────────────────────────────────

class _ProductInfo extends StatelessWidget {
  final Product product;
  const _ProductInfo({required this.product});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          // Score only — source hidden from customers
          Align(
            alignment: Alignment.centerLeft,
            child: _ScorePill(product: product),
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 14),

          Text(
            product.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ).animate().fadeIn(delay: 100.ms),

          const SizedBox(height: 12),

          Row(
            children: [
              RatingBarIndicator(
                rating: product.rating,
                itemBuilder: (_, __) =>
                    const Icon(Icons.star, color: Color(0xFFFFD700)),
                itemCount: 5,
                itemSize: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${product.rating.toStringAsFixed(1)} / 5.0',
                style:
                    const TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ).animate().fadeIn(delay: 150.ms),

          const SizedBox(height: 20),

          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Color(0xFFFF3B5C),
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: 8),

          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF4CAF50).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color: const Color(0xFF4CAF50).withOpacity(0.4)),
            ),
            child: const Text(
              '✓ Free shipping on orders over \$50',
              style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12),
            ),
          ).animate().fadeIn(delay: 250.ms),

          const SizedBox(height: 24),
          const Divider(color: Color(0xFF2A2A2A)),
          const SizedBox(height: 16),

          const Text(
            'About this item',
            style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Text(
            product.description,
            style: const TextStyle(
                color: Colors.white60, fontSize: 14, height: 1.6),
          ).animate().fadeIn(delay: 300.ms),

          const SizedBox(height: 24),
          const Divider(color: Color(0xFF2A2A2A)),
          const SizedBox(height: 16),

          _DeliveryInfo(),
        ]),
      ),
    );
  }
}

// ─── Bottom buy bar ────────────────────────────────────────────────────────

class _BuyBar extends ConsumerWidget {
  final Product product;
  const _BuyBar({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inCart =
        ref.watch(cartProvider).any((i) => i.product.id == product.id);
    final notifier = ref.read(cartProvider.notifier);

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border(top: BorderSide(color: Color(0xFF2A2A2A))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.push('/cart'),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF2A2A2A)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.shopping_cart_outlined,
                  color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: inCart
                  ? () => context.push('/cart')
                  : () {
                      notifier.addItem(product);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Added to cart!'),
                          backgroundColor: Color(0xFF1A1A1A),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: inCart
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFFFF3B5C),
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                inCart ? 'View in Cart →' : 'Add to Cart',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper widgets ────────────────────────────────────────────────────────

class _ScorePill extends StatelessWidget {
  final Product product;
  const _ScorePill({required this.product});

  Color get color {
    if (product.trendScore >= 86) return const Color(0xFFFF3B5C);
    if (product.trendScore >= 61) return const Color(0xFF4CAF50);
    if (product.trendScore >= 31) return const Color(0xFFFFC107);
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        '${product.scoreTier} Trend Score: ${product.trendScore}/100',
        style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

// _SourcePill removed — source hidden from customers

class _DeliveryInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery options',
          style: TextStyle(
              color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 12),
        _DeliveryRow(
          icon: Icons.local_shipping_outlined,
          title: 'Standard Delivery',
          subtitle: '7–14 days',
          price: '\$4.99',
        ),
        const SizedBox(height: 8),
        _DeliveryRow(
          icon: Icons.flash_on,
          title: 'Express Delivery',
          subtitle: '3–5 days',
          price: '\$12.99',
          highlight: true,
        ),
        const SizedBox(height: 8),
        _DeliveryRow(
          icon: Icons.card_giftcard,
          title: 'Free Delivery',
          subtitle: '14–21 days · Orders over \$50',
          price: 'FREE',
          priceColor: const Color(0xFF4CAF50),
        ),
      ],
    );
  }
}

class _DeliveryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String price;
  final bool highlight;
  final Color? priceColor;

  const _DeliveryRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.price,
    this.highlight = false,
    this.priceColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFFFF3B5C).withOpacity(0.08)
            : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: highlight
            ? Border.all(color: const Color(0xFFFF3B5C).withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          Icon(icon,
              color: highlight ? const Color(0xFFFF3B5C) : Colors.white38,
              size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
                Text(subtitle,
                    style:
                        const TextStyle(color: Colors.white38, fontSize: 11)),
              ],
            ),
          ),
          Text(
            price,
            style: TextStyle(
              color: priceColor ?? Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
