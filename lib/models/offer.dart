class AppOffer {
  const AppOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.code,
    required this.discountAmount,
    required this.minimumOrder,
  });

  final String id;
  final String title;
  final String description;
  final String code;
  final double discountAmount;
  final double minimumOrder;
}
