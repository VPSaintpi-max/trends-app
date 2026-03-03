import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import '../../../models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background image
          CachedNetworkImage(
            imageUrl: product.images.first,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              color: const Color(0xFF1A1A1A),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF3B5C),
                  strokeWidth: 2,
                ),
              ),
            ),
            errorWidget: (_, __, ___) => Container(
              color: const Color(0xFF1A1A1A),
              child: const Icon(Icons.image_not_supported, color: Colors.white24),
            ),
          ),

          // Gradient bottom
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x660A0A0A),
                  Color(0xEE0A0A0A),
                ],
                stops: [0.4, 0.7, 1.0],
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Score + Source
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _ScoreBadge(product: product),
                    _SourceBadge(product: product),
                  ],
                ),

                const Spacer(),

                // Product title
                Text(
                  product.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                  maxLines: 2,
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.2),

                const SizedBox(height: 8),

                // Rating
                Row(
                  children: [
                    RatingBarIndicator(
                      rating: product.rating,
                      itemBuilder: (_, __) =>
                          const Icon(Icons.star, color: Color(0xFFFFD700)),
                      itemCount: 5,
                      itemSize: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Price + Add to cart
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFF3B5C),
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    _AddToCartButton(onTap: onAddToCart),
                  ],
                ),
              ],
            ),
          ),

          // Tap hint
          Positioned(
            right: 16,
            top: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              children: [
                _SideAction(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Cart',
                  onTap: onAddToCart,
                ),
                const SizedBox(height: 20),
                _SideAction(
                  icon: Icons.info_outline,
                  label: 'Details',
                  onTap: () => context.push('/product/${product.id}'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreBadge extends StatelessWidget {
  final Product product;
  const _ScoreBadge({required this.product});

  Color get _color {
    if (product.trendScore >= 86) return const Color(0xFFFF3B5C);
    if (product.trendScore >= 61) return const Color(0xFF4CAF50);
    if (product.trendScore >= 31) return const Color(0xFFFFC107);
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.6)),
      ),
      child: Text(
        '${product.scoreTier} ${product.trendScore}',
        style: TextStyle(
          color: _color,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}

class _SourceBadge extends StatelessWidget {
  final Product product;
  const _SourceBadge({required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        product.sourceLabel,
        style: const TextStyle(color: Colors.white70, fontSize: 12),
      ),
    );
  }
}

class _AddToCartButton extends StatefulWidget {
  final VoidCallback onTap;
  const _AddToCartButton({required this.onTap});

  @override
  State<_AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<_AddToCartButton> {
  bool _added = false;

  void _handleTap() {
    widget.onTap();
    setState(() => _added = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      child: ElevatedButton.icon(
        onPressed: _handleTap,
        style: ElevatedButton.styleFrom(
          backgroundColor:
              _added ? const Color(0xFF4CAF50) : const Color(0xFFFF3B5C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        icon: Icon(
          _added ? Icons.check : Icons.add_shopping_cart,
          size: 18,
        ),
        label: Text(
          _added ? 'Added!' : 'Add to Cart',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _SideAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SideAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
