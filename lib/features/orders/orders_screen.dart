import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/order.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/l10n/app_strings.dart';

// Mock orders for development
final _mockOrders = [
  Order(
    id: 'ORD-2847',
    items: [
      {'title': 'Magnetic Phone Holder for Car', 'qty': 1, 'price': 24.99},
      {'title': 'LED Strip Lights 10M RGB', 'qty': 2, 'price': 19.99},
    ],
    subtotal: 64.97,
    deliveryCost: 4.99,
    total: 69.96,
    status: 'shipped',
    deliveryOption: 'standard',
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
  Order(
    id: 'ORD-2791',
    items: [
      {'title': 'Wireless Earbuds Pro Max', 'qty': 1, 'price': 49.99},
    ],
    subtotal: 49.99,
    deliveryCost: 12.99,
    total: 62.98,
    status: 'delivered',
    deliveryOption: 'express',
    createdAt: DateTime.now().subtract(const Duration(days: 8)),
  ),
  Order(
    id: 'ORD-2654',
    items: [
      {'title': 'Mini Projector 1080P HD', 'qty': 1, 'price': 89.99},
    ],
    subtotal: 89.99,
    deliveryCost: 0,
    total: 89.99,
    status: 'paid',
    deliveryOption: 'free',
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
  ),
];

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  Future<List<Order>> _fetchOrders() async {
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId == null) return _mockOrders;
      final data = await Supabase.instance.client
          .from('orders')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      if ((data as List).isEmpty) return _mockOrders;
      return data.map((j) => Order.fromJson(j)).toList();
    } catch (_) {
      return _mockOrders;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.s;
    return Scaffold(
      backgroundColor: context.appBg,
      appBar: AppBar(
        title: Text(s.myOrders, style: TextStyle(color: context.appText)),
        backgroundColor: context.appBg,
      ),
      body: FutureBuilder<List<Order>>(
        future: _fetchOrders(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF3B5C)),
            );
          }
          final orders = snap.data!;
          return orders.isEmpty
              ? _EmptyOrders(s: s)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (_, i) => _OrderCard(order: orders[i], s: s)
                      .animate()
                      .fadeIn(delay: (i * 100).ms, duration: 300.ms)
                      .slideY(begin: 0.1),
                );
        },
      ),
    );
  }
}

// ─── Empty state ───────────────────────────────────────────────────────────

class _EmptyOrders extends StatelessWidget {
  final S s;
  const _EmptyOrders({required this.s});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 80, color: context.appBorder.withValues(alpha: 0.5)),
          const SizedBox(height: 20),
          Text(s.noOrders,
              style: TextStyle(
                  color: context.appSubtext,
                  fontSize: 18,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(s.continueShopping,
              style: TextStyle(color: context.appHint, fontSize: 14)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B5C),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25)),
            ),
            child: Text(s.continueShopping,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ).animate().fadeIn(duration: 400.ms),
    );
  }
}

// ─── Order card ────────────────────────────────────────────────────────────

class _OrderCard extends StatelessWidget {
  final Order order;
  final S s;
  const _OrderCard({required this.order, required this.s});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: context.appSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order #${order.id}',
                      style: TextStyle(
                          color: context.appText,
                          fontWeight: FontWeight.bold,
                          fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('MMM d, yyyy').format(order.createdAt),
                      style: TextStyle(
                          color: context.appHint, fontSize: 12),
                    ),
                  ],
                ),
                _StatusBadge(status: order.status),
              ],
            ),
          ),

          // Tracking bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _TrackingBar(step: order.trackingStep),
          ),

          const SizedBox(height: 16),
          Divider(color: context.appBorder, height: 1),

          // Items list
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFFFF3B5C),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${item['qty']}x ${item['title']}',
                              style: TextStyle(
                                  color: context.appSubtext, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '\$${((item['price'] as double) * (item['qty'] as int)).toStringAsFixed(2)}',
                            style: TextStyle(
                                color: context.appSubtext, fontSize: 13),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),

          Divider(color: context.appBorder, height: 1),

          // Footer: delivery + total
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.local_shipping_outlined,
                        color: context.appHint, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      order.deliveryCost == 0
                          ? s.freeDelivery
                          : '${s.delivery} \$${order.deliveryCost.toStringAsFixed(2)}',
                      style: TextStyle(
                          color: context.appHint, fontSize: 12),
                    ),
                  ],
                ),
                Text(
                  '${s.total}: \$${order.total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Color(0xFFFF3B5C),
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Status badge ──────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  Color get _color {
    switch (status) {
      case 'delivered':
        return const Color(0xFF4CAF50);
      case 'shipped':
        return const Color(0xFF2196F3);
      case 'paid':
        return const Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  IconData get _icon {
    switch (status) {
      case 'delivered':
        return Icons.check_circle_outline;
      case 'shipped':
        return Icons.local_shipping_outlined;
      case 'paid':
        return Icons.payments_outlined;
      default:
        return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = Order(
      id: '',
      items: const [],
      subtotal: 0,
      deliveryCost: 0,
      total: 0,
      status: status,
      createdAt: DateTime.now(),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, color: _color, size: 14),
          const SizedBox(width: 5),
          Text(
            order.statusLabel,
            style: TextStyle(
                color: _color,
                fontWeight: FontWeight.bold,
                fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ─── Tracking bar ──────────────────────────────────────────────────────────

class _TrackingBar extends StatelessWidget {
  final int step; // 0–3

  const _TrackingBar({required this.step});

  @override
  Widget build(BuildContext context) {
    // tracking labels are short and universal — kept in English for both locales
    // If you want to localize, pass S here too
    const steps = [
      (Icons.receipt_outlined, 'Placed'),
      (Icons.payments_outlined, 'Paid'),
      (Icons.local_shipping_outlined, 'Shipped'),
      (Icons.home_outlined, 'Done'),
    ];

    return Row(
      children: List.generate(steps.length, (i) {
        final isDone = i <= step;
        final isLast = i == steps.length - 1;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? const Color(0xFFFF3B5C)
                            : context.appBorder,
                      ),
                      child: Icon(
                        steps[i].$1,
                        size: 16,
                        color: isDone ? Colors.white : context.appBorder.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      steps[i].$2,
                      style: TextStyle(
                        color: isDone ? context.appSubtext : context.appBorder.withValues(alpha: 0.5),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    color: i < step
                        ? const Color(0xFFFF3B5C)
                        : context.appBorder,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
