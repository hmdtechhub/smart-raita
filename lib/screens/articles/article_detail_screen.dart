import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/articles_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';

class ArticleDetailScreen extends StatelessWidget {
  final String title;
  final String category;
  const ArticleDetailScreen({super.key, required this.title, required this.category});

  @override
  Widget build(BuildContext context) {
    final article = context.watch<ArticlesProvider>().byTitle(title, category: category);
    if (article == null) {
      return const Scaffold(body: Center(child: Text('Article not found')));
    }
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (article.images.isNotEmpty)
            SizedBox(
              height: 220,
              child: PageView(
                children: article.images.map<Widget>((url) => NetworkImageBox(url: url, borderRadius: BorderRadius.zero)).toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(article.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Text(article.description, style: const TextStyle(fontSize: 14, height: 1.55)),
                const SizedBox(height: 20),
                _sectionTitle(category == 'fruit' ? 'How it is grown' : 'How it works'),
                Text(article.process, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                const SizedBox(height: 20),
                _sectionTitle(category == 'fruit' ? 'Soil requirements' : 'Field suitability'),
                Text(article.soil, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                const SizedBox(height: 8),
                _sectionTitle('Commonly found in'),
                Text(article.state, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                if (article.attributes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _sectionTitle('Key facts'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: article.attributes.entries.map<Widget>((e) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: AppColors.sandBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey.shade200)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${e.key}', style: TextStyle(color: Colors.grey.shade600, fontSize: 10.5)),
                            Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
                if (article.diseases.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _sectionTitle(category == 'fruit' ? 'Common diseases to watch for' : 'Maintenance tips'),
                  ...article.diseases.map<Widget>(
                    (d) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.circle, size: 6, color: AppColors.accentBrown),
                          const SizedBox(width: 8),
                          Expanded(child: Text(d, style: const TextStyle(fontSize: 13))),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
    );
  }
}
