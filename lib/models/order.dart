import 'delivery_address.dart';

class Order {
  final String id;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double deliveryCost;
  final double total;
  final String status;
  final DeliveryAddress? deliveryAddress;
  final String? deliveryOption;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryCost,
    required this.total,
    required this.status,
    this.deliveryAddress,
    this.deliveryOption,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        items: List<Map<String, dynamic>>.from(json['items'] as List),
        subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
        deliveryCost: (json['delivery_cost'] as num?)?.toDouble() ?? 0.0,
        total: (json['total'] as num).toDouble(),
        status: json['status'] as String,
        deliveryAddress: json['delivery_address'] != null
            ? DeliveryAddress.fromJson(
                json['delivery_address'] as Map<String, dynamic>)
            : null,
        deliveryOption: json['delivery_option'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  // pending → paid → shipped → delivered
  String get statusLabel {
    switch (status) {
      case 'paid':
        return 'Paid';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Pending';
    }
  }

  // Шаг трекинга: 0–3
  int get trackingStep {
    switch (status) {
      case 'paid':
        return 1;
      case 'shipped':
        return 2;
      case 'delivered':
        return 3;
      default:
        return 0;
    }
  }
}
