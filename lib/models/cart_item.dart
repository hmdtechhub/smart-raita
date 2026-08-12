import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  final Map<String, String> selectedAttributes;
  final DateTime addedAt;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.selectedAttributes = const {},
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  double get lineTotal => product.priceValue * quantity;

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'quantity': quantity,
        'selectedAttributes': selectedAttributes,
        'addedAt': addedAt.toIso8601String(),
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        product: Product.fromJson((json['product'] as Map).cast<String, dynamic>()),
        quantity: json['quantity'] as int? ?? 1,
        selectedAttributes: (json['selectedAttributes'] as Map?)?.cast<String, String>() ?? const {},
        addedAt: DateTime.tryParse(json['addedAt'] as String? ?? '') ?? DateTime.now(),
      );
}
