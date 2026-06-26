class FoodAddon {
  const FoodAddon({
    required this.id,
    required this.name,
    required this.price,
    this.isRecommended = false,
  });

  final String id;
  final String name;
  final double price;
  final bool isRecommended;
}
