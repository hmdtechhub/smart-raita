import 'cart_item.dart';

enum DeliveryStatus { placed, packed, shipped, outForDelivery, delivered, cancelled }

extension DeliveryStatusX on DeliveryStatus {
  String get label {
    switch (this) {
      case DeliveryStatus.placed:
        return 'Order Placed';
      case DeliveryStatus.packed:
        return 'Packed';
      case DeliveryStatus.shipped:
        return 'Shipped';
      case DeliveryStatus.outForDelivery:
        return 'Out for Delivery';
      case DeliveryStatus.delivered:
        return 'Delivered';
      case DeliveryStatus.cancelled:
        return 'Cancelled';
    }
  }
}

/// Mirrors the original `orders` data class (name, locality, city, state,
/// pincode, mobile, time, productId, itemCost, quantity, deliveryCost,
/// deliveryStatus) but supports a full multi-item cart per order.
class Order {
  final String id;
  final String name;
  final String locality;
  final String city;
  final String state;
  final String pincode;
  final String mobile;
  final DateTime time;
  final List<CartItem> items;
  final double itemCost;
  final double deliveryCost;
  final DeliveryStatus deliveryStatus;

  Order({
    required this.id,
    required this.name,
    required this.locality,
    required this.city,
    required this.state,
    required this.pincode,
    required this.mobile,
    required this.time,
    required this.items,
    required this.itemCost,
    required this.deliveryCost,
    this.deliveryStatus = DeliveryStatus.placed,
  });

  double get total => itemCost + deliveryCost;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'locality': locality,
        'city': city,
        'state': state,
        'pincode': pincode,
        'mobile': mobile,
        'time': time.toIso8601String(),
        'items': items.map((e) => e.toJson()).toList(),
        'itemCost': itemCost,
        'deliveryCost': deliveryCost,
        'deliveryStatus': deliveryStatus.index,
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        locality: json['locality'] as String? ?? '',
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        time: DateTime.tryParse(json['time'] as String? ?? '') ?? DateTime.now(),
        items: (json['items'] as List? ?? [])
            .map((e) => CartItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        itemCost: (json['itemCost'] as num?)?.toDouble() ?? 0,
        deliveryCost: (json['deliveryCost'] as num?)?.toDouble() ?? 0,
        deliveryStatus: DeliveryStatus.values[json['deliveryStatus'] as int? ?? 0],
      );
}
