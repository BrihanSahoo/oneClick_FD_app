import 'food_addon.dart';
import 'food_review.dart';

class FoodItem {
  const FoodItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.price,
    required this.rating,
    this.originalPrice,
    this.offerLabel,
    this.calorieLabel = '420 kcal',
    this.preparationMinutes = 20,
    this.isVeg = true,
    this.isPopular = false,
    this.addons = const <FoodAddon>[],
    this.reviews = const <FoodReview>[],
  });

  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final double price;
  final double rating;
  final double? originalPrice;
  final String? offerLabel;
  final String calorieLabel;
  final int preparationMinutes;
  final bool isVeg;
  final bool isPopular;
  final List<FoodAddon> addons;
  final List<FoodReview> reviews;
}
