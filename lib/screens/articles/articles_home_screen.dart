import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/articles_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';
import 'article_detail_screen.dart';

/// Replaces the Fruits/Machine tabbed article section.
class ArticlesHomeScreen extends StatefulWidget {
  const ArticlesHomeScreen({super.key});

  @override
  State<ArticlesHomeScreen> createState() => _ArticlesHomeScreenState();
}

class _ArticlesHomeScreenState extends State<ArticlesHomeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ArticlesProvider>().load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articles = context.watch<ArticlesProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Articles'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Fruits'),
            Tab(text: 'Machines'),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
            child: Row(
              children: [
                Icon(Icons.update_rounded, size: 16, color: Colors.blue.shade700),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'We are steadily adding more crop and machine guides. New articles are reviewed and published regularly — check back soon for updates.',
                    style: TextStyle(color: Colors.blue.shade900, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ArticleGrid(items: articles.fruits, category: 'fruit'),
                _ArticleGrid(items: articles.machines, category: 'machine'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleGrid extends StatelessWidget {
  final List items;
  final String category;
  const _ArticleGrid({required this.items, required this.category});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 900 ? 3 : (width >= 600 ? 2 : 1);
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.5,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final a = items[i];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ArticleDetailScreen(title: a.title, category: category)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  height: double.infinity,
                  child: NetworkImageBox(url: a.images.isNotEmpty ? a.images.first : '', borderRadius: BorderRadius.zero),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5)),
                        const SizedBox(height: 4),
                        Text(
                          a.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 11.5, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
