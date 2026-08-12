import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/review.dart';
import '../../providers/cart_provider.dart';
import '../../providers/products_provider.dart';
import '../../services/review_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/network_image_box.dart';
import '../cart/cart_screen.dart';

/// Replaces EcommerceItemFragment — image carousel, description, how-to-use,
/// attributes, customer reviews, and add-to-cart, styled like a familiar
/// marketplace product page.
class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _imageIndex = 0;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final product = context.watch<ProductsProvider>().byId(widget.productId);
    if (product == null) {
      return const Scaffold(body: Center(child: Text('Product not found')));
    }

    final reviews = ReviewService.forProduct(
      productId: product.id,
      productType: product.type,
      baseRating: product.rating,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          AspectRatio(
            aspectRatio: 1.4,
            child: NetworkImageBox(
              url: product.imageUrl.isNotEmpty ? product.imageUrl[_imageIndex] : '',
              borderRadius: BorderRadius.zero,
            ),
          ),
          if (product.imageUrl.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(product.imageUrl.length, (i) {
                  final selected = i == _imageIndex;
                  return GestureDetector(
                    onTap: () => setState(() => _imageIndex = i),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 8,
                      width: selected ? 22 : 8,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primaryGreen : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _ratingBadge(product.rating),
                    const SizedBox(width: 8),
                    Text('${reviews.length} ratings', style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                    const Spacer(),
                    Text(
                      product.availability,
                      style: TextStyle(
                        color: product.availability.toLowerCase().contains('stock') ? AppColors.success : AppColors.danger,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('₹${product.price}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.primaryGreenDark)),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        product.deliveryValue > 0 ? '+ ₹${product.delCharge} delivery' : 'Free delivery',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
                Text('Sold by ${product.retailer}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
                const Divider(height: 28),
                const Text('About this item', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(product.longDesc, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                if (product.howtouse.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('How to use', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(product.howtouse, style: const TextStyle(fontSize: 13.5, height: 1.5)),
                ],
                if (product.attributes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Specifications', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  ...product.attributes.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 130, child: Text(e.key, style: TextStyle(color: Colors.grey.shade600, fontSize: 13))),
                          Expanded(child: Text('${e.value}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
                        ],
                      ),
                    ),
                  ),
                ],
                const Divider(height: 28),
                Row(
                  children: [
                    const Text('Customer Reviews', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    _ratingBadge(product.rating),
                  ],
                ),
                const SizedBox(height: 10),
                ...reviews.map((r) => _ReviewTile(review: r)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, -2))],
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.remove, size: 18), onPressed: () => setState(() => _quantity = (_quantity > 1) ? _quantity - 1 : 1)),
                    Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.add, size: 18), onPressed: () => setState(() => _quantity++)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.shopping_cart_checkout_rounded, size: 18),
                  label: const Text('Add to Cart'),
                  onPressed: () {
                    context.read<CartProvider>().addProduct(product, quantity: _quantity);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added ${product.title} to cart'),
                        action: SnackBarAction(
                          label: 'VIEW CART',
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ratingBadge(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5)),
          const SizedBox(width: 3),
          const Icon(Icons.star_rounded, color: Colors.white, size: 14),
        ],
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  final Review review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: AppColors.lightGreen,
                child: Text(
                  review.reviewerName.isNotEmpty ? review.reviewerName[0] : '?',
                  style: const TextStyle(color: AppColors.primaryGreenDark, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.reviewerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Row(
                      children: [
                        ...List.generate(5, (i) {
                          return Icon(
                            i < review.rating.round() ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 14,
                            color: AppColors.amberAccent,
                          );
                        }),
                        const SizedBox(width: 6),
                        if (review.verifiedPurchase)
                          Text('Verified Purchase', style: TextStyle(color: Colors.grey.shade500, fontSize: 10.5)),
                      ],
                    ),
                  ],
                ),
              ),
              Text(DateFormat('d MMM yyyy').format(review.date), style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 6),
          Text(review.comment, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}
