import 'food_addon.dart';
import 'food_item.dart';

class CartItem {
  const CartItem({
    required this.food,
    required this.quantity,
    this.addons = const <FoodAddon>[],
    this.note = '',
  });

  final FoodItem food;
  final int quantity;
  final List<FoodAddon> addons;
  final String note;

  CartItem copyWith({
    int? quantity,
    List<FoodAddon>? addons,
    String? note,
  }) {
    return CartItem(
      food: food,
      quantity: quantity ?? this.quantity,
      addons: addons ?? this.addons,
      note: note ?? this.note,
    );
  }

  double get unitTotal => food.price + addons.fold<double>(0, (sum, item) => sum + item.price);
  double get total => unitTotal * quantity;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodId': food.id,
        'quantity': quantity,
        'addonIds': addons.map((item) => item.id).toList(),
        'note': note,
      };
}
