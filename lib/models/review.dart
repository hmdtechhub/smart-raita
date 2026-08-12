/// A single customer review shown on a product's detail page.
class Review {
  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime date;
  final bool verifiedPurchase;

  const Review({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.date,
    this.verifiedPurchase = true,
  });
}
