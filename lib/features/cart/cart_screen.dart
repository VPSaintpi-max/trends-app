import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../models/cart_item.dart';
import '../../models/delivery_address.dart';
import '../../services/cart_service.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/l10n/app_strings.dart';

// Selected delivery option provider
final selectedDeliveryProvider =
    StateProvider<DeliveryOption>((ref) => DeliveryOption.options[0]);

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final selectedDelivery = ref.watch(selectedDeliveryProvider);
    final subtotal = ref.read(cartProvider.notifier).subtotal;
    final total = subtotal + selectedDelivery.price;
    final s = ref.s;

    return Scaffold(
      backgroundColor: context.appBg,
      appBar: AppBar(
        backgroundColor: context.appBg,
        title: Text(
          cart.isEmpty ? s.cart : '${s.cart} (${cart.length})',
          style: TextStyle(color: context.appText),
        ),
        actions: [
          if (cart.isNotEmpty)
            TextButton(
              onPressed: () => _showClearDialog(context, ref, s),
              child: Text(s.clear, style: TextStyle(color: context.appSubtext)),
            ),
        ],
      ),
      body: cart.isEmpty
          ? _EmptyCart(s: s)
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      ...cart.map((item) => _CartItemCard(item: item)
                          .animate()
                          .fadeIn(duration: 300.ms)
                          .slideX(begin: -0.1)),
                      const SizedBox(height: 24),
                      _DeliverySelector(s: s),
                      const SizedBox(height: 24),
                      _PriceSummary(
                        subtotal: subtotal,
                        delivery: selectedDelivery,
                        total: total,
                        s: s,
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
                _CheckoutBar(total: total, s: s),
              ],
            ),
    );
  }

  void _showClearDialog(BuildContext context, WidgetRef ref, S s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(s.clearCart,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
        content: Text(s.clearCartMsg,
            style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55))),
          ),
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              Navigator.pop(context);
            },
            child: Text(s.clear,
                style: const TextStyle(
                    color: Color(0xFFFF3B5C), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ─── Empty cart ────────────────────────────────────────────────────────────

class _EmptyCart extends StatelessWidget {
  final S s;
  const _EmptyCart({required this.s});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined,
              size: 80, color: context.appBorder.withValues(alpha: 0.5)),
          const SizedBox(height: 20),
          Text(s.emptyCart,
              style: TextStyle(
                  color: context.appSubtext,
                  fontSize: 18,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(s.emptyCartSub,
              style: TextStyle(color: context.appHint, fontSize: 14)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B5C),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
            child: Text(s.browseTrends,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2),
    );
  }
}

// ─── Cart item card ────────────────────────────────────────────────────────

class _CartItemCard extends ConsumerWidget {
  final CartItem item;
  const _CartItemCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(cartProvider.notifier);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: item.product.images.first,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: context.appBorder),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  style: TextStyle(
                      color: context.appText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${item.product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                      color: Color(0xFFFF3B5C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _QtyButton(
                      icon: Icons.remove,
                      onTap: () => notifier.updateQuantity(
                          item.product.id, item.quantity - 1),
                    ),
                    Container(
                      width: 36,
                      alignment: Alignment.center,
                      child: Text(
                        '${item.quantity}',
                        style: TextStyle(
                            color: context.appText,
                            fontWeight: FontWeight.bold,
                            fontSize: 15),
                      ),
                    ),
                    _QtyButton(
                      icon: Icons.add,
                      onTap: () => notifier.updateQuantity(
                          item.product.id, item.quantity + 1),
                    ),
                    const Spacer(),
                    Text(
                      '\$${item.total.toStringAsFixed(2)}',
                      style: TextStyle(color: context.appSubtext, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => notifier.removeItem(item.product.id),
            icon: Icon(Icons.delete_outline, color: context.appHint, size: 20),
          ),
        ],
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: context.appBorder,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: context.appText),
      ),
    );
  }
}

// ─── Delivery selector ─────────────────────────────────────────────────────

class _DeliverySelector extends ConsumerWidget {
  final S s;
  const _DeliverySelector({required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDeliveryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.delivery,
            style: TextStyle(
                color: context.appText,
                fontSize: 16,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ...DeliveryOption.options.map((option) {
          final isSelected = selected.id == option.id;
          // Localized name & days
          final name = switch (option.id) {
            'standard' => s.stdDelivery,
            'express'  => s.expDelivery,
            'free'     => s.freeDelivery,
            _          => option.name,
          };
          final days = switch (option.id) {
            'standard' => s.stdDays,
            'express'  => s.expDays,
            'free'     => s.freeDays,
            _          => option.daysLabel,
          };
          return GestureDetector(
            onTap: () =>
                ref.read(selectedDeliveryProvider.notifier).state = option,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFF3B5C).withValues(alpha: 0.1)
                    : context.appSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? const Color(0xFFFF3B5C) : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20, height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? const Color(0xFFFF3B5C) : context.appHint,
                        width: 2,
                      ),
                    ),
                    child: isSelected
                        ? Center(
                            child: Container(
                              width: 10, height: 10,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFFFF3B5C),
                              ),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: TextStyle(
                                color: isSelected ? context.appText : context.appSubtext,
                                fontWeight: FontWeight.w500,
                                fontSize: 14)),
                        Text(days,
                            style: TextStyle(color: context.appHint, fontSize: 12)),
                      ],
                    ),
                  ),
                  Text(
                    option.price == 0
                        ? s.free
                        : '\$${option.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: option.price == 0
                          ? const Color(0xFF4CAF50)
                          : isSelected
                              ? const Color(0xFFFF3B5C)
                              : context.appSubtext,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// ─── Price summary ─────────────────────────────────────────────────────────

class _PriceSummary extends StatelessWidget {
  final double subtotal;
  final DeliveryOption delivery;
  final double total;
  final S s;

  const _PriceSummary({
    required this.subtotal,
    required this.delivery,
    required this.total,
    required this.s,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _SummaryRow(label: s.subtotal, value: '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 10),
          _SummaryRow(
            label: s.delivery,
            value: delivery.price == 0 ? s.free : '\$${delivery.price.toStringAsFixed(2)}',
            valueColor: delivery.price == 0 ? const Color(0xFF4CAF50) : null,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: context.appBorder),
          ),
          _SummaryRow(
            label: s.total,
            value: '\$${total.toStringAsFixed(2)}',
            isTotal: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isTotal ? context.appText : context.appSubtext,
                fontSize: isTotal ? 16 : 14,
                fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: valueColor ?? (isTotal ? const Color(0xFFFF3B5C) : context.appText),
                fontSize: isTotal ? 20 : 14,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

// ─── Checkout bar ──────────────────────────────────────────────────────────

class _CheckoutBar extends ConsumerWidget {
  final double total;
  final S s;
  const _CheckoutBar({required this.total, required this.s});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
      decoration: BoxDecoration(
        color: context.appBg,
        border: Border(top: BorderSide(color: context.appBorder)),
      ),
      child: ElevatedButton(
        onPressed: () => context.push('/checkout'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFF3B5C),
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(s.checkout,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Text('· \$${total.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}
