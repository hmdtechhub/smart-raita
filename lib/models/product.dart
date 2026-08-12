/// Matches the fields read by the original EcommerceAdapter /
/// EcommerceItemFragment / CartFragment.
///
/// `type` must be one of: fertilizer | pestiside | machine | seed | tool
class Product {
  final String id;
  final String title;
  final String price;
  final String retailer;
  final String availability;
  final List<String> imageUrl;
  final double rating;
  final String type;
  final String shortDesc;
  final String longDesc;
  final String howtouse;
  final String delCharge;
  final Map<String, dynamic> attributes;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.retailer,
    required this.availability,
    required this.imageUrl,
    required this.rating,
    required this.type,
    required this.shortDesc,
    required this.longDesc,
    required this.howtouse,
    required this.delCharge,
    required this.attributes,
  });

  double get priceValue => double.tryParse(price) ?? 0;
  double get deliveryValue => double.tryParse(delCharge) ?? 0;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        price: json['price']?.toString() ?? '0',
        retailer: json['retailer'] as String? ?? '',
        availability: json['availability'] as String? ?? 'In Stock',
        imageUrl: (json['imageUrl'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        type: json['type'] as String? ?? 'tool',
        shortDesc: json['shortDesc'] as String? ?? '',
        longDesc: json['longDesc'] as String? ?? '',
        howtouse: json['howtouse'] as String? ?? '',
        delCharge: json['delCharge']?.toString() ?? '0',
        attributes: (json['attributes'] as Map?)?.cast<String, dynamic>() ?? const {},
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'price': price,
        'retailer': retailer,
        'availability': availability,
        'imageUrl': imageUrl,
        'rating': rating,
        'type': type,
        'shortDesc': shortDesc,
        'longDesc': longDesc,
        'howtouse': howtouse,
        'delCharge': delCharge,
        'attributes': attributes,
      };
}
