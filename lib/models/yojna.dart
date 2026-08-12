/// Government scheme ("Krishi Yojna") entry — matches the Firestore
/// `yojnas` collection read by YojnaListFragment / YojnaFragment.
class Yojna {
  final String name;
  final String description;
  final String eligibility;
  final String benefits;
  final String howToApply;
  final String ministry;
  final String imageUrl;

  const Yojna({
    required this.name,
    required this.description,
    required this.eligibility,
    required this.benefits,
    required this.howToApply,
    required this.ministry,
    required this.imageUrl,
  });

  factory Yojna.fromJson(Map<String, dynamic> json) => Yojna(
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        eligibility: json['eligibility'] as String? ?? '',
        benefits: json['benefits'] as String? ?? '',
        howToApply: json['howToApply'] as String? ?? '',
        ministry: json['ministry'] as String? ?? '',
        imageUrl: json['imageUrl'] as String? ?? '',
      );
}
