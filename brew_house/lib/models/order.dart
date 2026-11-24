import 'cart_item.dart';

class Order {
  final String id;
  final List<CartItem> items;
  final double total;
  final DateTime placedAt;
  final String paymentMethod;

  Order({
    required this.id,
    required this.items,
    required this.total,
    required this.placedAt,
    this.paymentMethod = 'Cash',
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        items: (json['items'] as List)
            .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (json['total'] as num).toDouble(),
        placedAt: DateTime.parse(json['placed_at'] as String),
        paymentMethod: json['payment_method'] as String? ?? 'Cash',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((i) => i.toJson()).toList(),
        'total': total,
        'placed_at': placedAt.toIso8601String(),
        'payment_method': paymentMethod,
      };
}