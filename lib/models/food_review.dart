class FoodReview {
  const FoodReview({
    required this.id,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String id;
  final String userName;
  final double rating;
  final String comment;
  final String dateLabel;
}
