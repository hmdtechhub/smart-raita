import 'dart:math';
import '../models/review.dart';

/// Generates a realistic, consistent set of reviews per product. Seeded by
/// the product id, so the same product always shows the same reviews
/// across app restarts (no backend needed), while still varying reviewer
/// names/ratings/comments across different products.
class ReviewService {
  ReviewService._();

  static const List<String> _names = [
    'Ramesh Gowda', 'Lakshmi Devi', 'Suresh Patil', 'Anjali Sharma', 'Manoj Kumar',
    'Priya Reddy', 'Basavaraj H.', 'Kavitha N.', 'Nagaraj S.', 'Sunita Yadav',
    'Puttaswamy K.', 'Rekha M.', 'Girish Rao', 'Manjunath B.', 'Deepa Kulkarni',
  ];

  static const Map<String, List<String>> _commentsByType = {
    'fertilizer': [
      'Good results within 2 weeks of application. Crop looks noticeably greener.',
      'Genuine product, packaging was sealed. Delivered on time to my village.',
      'Works well but slightly pricier than the local shop. Quality is consistent though.',
      'Used this for my second application this season, yield has improved compared to last year.',
      'Easy to apply, dissolved well in water. Will order again next season.',
    ],
    'pestiside': [
      'Controlled the pest infestation within 3 days of spraying. Very effective.',
      'Strong smell but does the job. Wear a mask while spraying as instructed.',
      'Had to do a second round of spraying but it eventually worked well.',
      'Good value — a small quantity covered my entire 2 acre plot.',
      'Neighbour recommended this, worked exactly as expected on my crop.',
    ],
    'machine': [
      'Sturdy build quality, handled our clay-heavy soil without any issue.',
      'Delivery took a few extra days but the machine works great.',
      'Fuel efficient compared to my old one. Support team helped with setup over a call.',
      'Slightly heavy to operate for a full day but performance is solid.',
      'Booked this for the season, saved a lot of labour cost compared to manual work.',
    ],
    'seed': [
      'Germination rate was excellent, almost every seed sprouted within a week.',
      'Good quality seeds, plants are healthy and disease-resistant so far.',
      'This variety gave a much better yield than what I used last year.',
      'Packaging kept seeds fresh, sowed the same week I received them.',
      'Will definitely buy this variety again next planting season.',
    ],
    'tool': [
      'Solid build, comfortable grip even after using it for hours.',
      'Exactly as described, sharp and ready to use out of the box.',
      'Good quality for the price, works well for small plot maintenance.',
      'Lightweight and easy to carry around the field all day.',
      'Bought two of these for my sons as well, everyone is happy with it.',
    ],
  };

  static List<Review> forProduct({
    required String productId,
    required String productType,
    required double baseRating,
  }) {
    final seed = productId.codeUnits.fold<int>(0, (a, b) => a + b);
    final random = Random(seed);
    final comments = _commentsByType[productType] ?? _commentsByType['tool']!;
    final count = 3 + random.nextInt(3); // 3-5 reviews

    final reviews = <Review>[];
    final usedComments = <String>{};
    for (var i = 0; i < count; i++) {
      String comment;
      do {
        comment = comments[random.nextInt(comments.length)];
      } while (usedComments.contains(comment) && usedComments.length < comments.length);
      usedComments.add(comment);

      final name = _names[random.nextInt(_names.length)];
      final ratingJitter = (random.nextInt(3) - 1) * 0.5; // -0.5, 0, +0.5
      var rating = (baseRating + ratingJitter).clamp(3.0, 5.0);
      rating = (rating * 2).round() / 2; // round to nearest 0.5

      reviews.add(Review(
        reviewerName: name,
        rating: rating,
        comment: comment,
        date: DateTime.now().subtract(Duration(days: 2 + random.nextInt(120))),
        verifiedPurchase: random.nextInt(10) > 1,
      ));
    }
    reviews.sort((a, b) => b.date.compareTo(a.date));
    return reviews;
  }
}
