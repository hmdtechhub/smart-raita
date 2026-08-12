import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/products_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import 'product_detail_screen.dart';

const Map<String, String> kCategoryLabels = {
  'fertilizer': 'Fertilizer',
  'pestiside': 'Pesticide',
  'machine': 'Machines',
  'seed': 'Seeds',
  'tool': 'Tools',
};

const Map<String, IconData> kCategoryIcons = {
  'fertilizer': Icons.eco_outlined,
  'pestiside': Icons.bug_report_outlined,
  'machine': Icons.precision_manufacturing_outlined,
  'seed': Icons.spa_outlined,
  'tool': Icons.handyman_outlined,
};

/// Replaces EcommerceFragment — category-chip filtered, search-enabled,
/// responsive product grid (Amazon/Flipkart-style listing).
class ShopScreen extends StatefulWidget {
  final bool embedded;
  final String? initialCategory;
  const ShopScreen({super.key, this.embedded = false, this.initialCategory});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductsProvider>();
      provider.load();
      if (widget.initialCategory != null) {
        provider.setCategory(widget.initialCategory!);
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = _buildBody(context);
    if (widget.embedded) return body;
    return Scaffold(appBar: AppBar(title: const Text('Shop')), body: body);
  }

  Widget _buildBody(BuildContext context) {
    final products = context.watch<ProductsProvider>();
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width >= 1100 ? 5 : (width >= 800 ? 4 : (width >= 550 ? 3 : 2));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              hintText: 'Search fertilizer, seeds, tools…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchCtrl.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchCtrl.clear();
                        products.setQuery('');
                      },
                    ),
            ),
            onChanged: products.setQuery,
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: kCategoryLabels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final key = kCategoryLabels.keys.elementAt(i);
              final selected = products.category == key;
              return ChoiceChip(
                selected: selected,
                onSelected: (_) => products.setCategory(key),
                avatar: Icon(kCategoryIcons[key], size: 17, color: selected ? Colors.white : AppColors.primaryGreen),
                label: Text(kCategoryLabels[key]!),
                labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600),
                selectedColor: AppColors.primaryGreen,
                backgroundColor: Colors.white,
                shape: StadiumBorder(side: BorderSide(color: Colors.grey.shade300)),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: products.visible.isEmpty
              ? const EmptyState(icon: Icons.inventory_2_outlined, title: 'No products found', subtitle: 'Try a different category or search term.')
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: products.visible.length,
                  itemBuilder: (context, i) {
                    final Product p = products.visible[i];
                    return ProductCard(
                      product: p,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
