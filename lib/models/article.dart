/// Matches the "article_fruits" / "article_machines" Firestore schema read
/// by ArticleListAdapter / FruitsFragment / MachineFragment.
class Article {
  final String title;
  final String description;
  final String process;
  final String soil;
  final String state;
  final List<String> images;
  final Map<String, dynamic> attributes;
  final List<String> diseases;
  final String category; // 'fruit' | 'machine'

  const Article({
    required this.title,
    required this.description,
    required this.process,
    required this.soil,
    required this.state,
    required this.images,
    required this.attributes,
    required this.diseases,
    required this.category,
  });

  factory Article.fromJson(Map<String, dynamic> json, {String category = 'fruit'}) => Article(
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        process: json['process'] as String? ?? '',
        soil: json['soil'] as String? ?? '',
        state: json['state'] as String? ?? '',
        images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        attributes: (json['attributes'] as Map?)?.cast<String, dynamic>() ?? const {},
        diseases: (json['diseases'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        category: category,
      );
}
