class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
    required this.rating,
    required this.deliveryMinutes,
    required this.deliveryFee,
    required this.distanceKm,
    this.logoUrl = '',
    this.offerLabel = '',
    this.costForOne = 250,
    this.isPremium = false,
  });

  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;
  final String logoUrl;
  final double rating;
  final int deliveryMinutes;
  final double deliveryFee;
  final double distanceKm;
  final String offerLabel;
  final double costForOne;
  final bool isPremium;
}
