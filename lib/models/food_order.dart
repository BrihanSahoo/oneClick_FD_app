import 'cart_item.dart';

class FoodOrder {
  const FoodOrder({
    required this.id,
    required this.items,
    required this.restaurantName,
    required this.address,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final List<CartItem> items;
  final String restaurantName;
  final String address;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double discount;
  final double total;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  FoodOrder copyWith({String? status}) {
    return FoodOrder(
      id: id,
      items: items,
      restaurantName: restaurantName,
      address: address,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tax: tax,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'items': items.map((item) => item.toJson()).toList(),
        'restaurantName': restaurantName,
        'address': address,
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'tax': tax,
        'discount': discount,
        'total': total,
        'paymentMethod': paymentMethod,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };
}
