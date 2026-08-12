import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';

import '../models/cart_item.dart';
import '../models/order.dart' as app_order;
import '../services/storage_service.dart';

/// Reactive order history.
class OrdersProvider extends ChangeNotifier {
  OrdersProvider({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  // Explicitly use our application's Order model.
  final List<app_order.Order> _orders = [];

  bool loaded = false;

  List<app_order.Order> get orders {
    final sorted = List<app_order.Order>.from(_orders)
      ..sort(
        (a, b) => b.time.compareTo(a.time),
      );

    return List.unmodifiable(sorted);
  }

  Future<void> load() async {
    if (loaded) return;

    // Load orders from Firebase for the currently signed-in user.
    if (Firebase.apps.isNotEmpty &&
        fb.FirebaseAuth.instance.currentUser != null) {
      try {
        final uid = fb.FirebaseAuth.instance.currentUser!.uid;

        final snap = await FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
            .get();

        _orders.addAll(
          snap.docs.map(
            (d) => app_order.Order.fromJson({
              ...d.data(),
              'id': d.id,
            }),
          ),
        );
      } catch (_) {
        // Fall back to local history if Firestore is unavailable.
      }
    }

    // If Firebase did not return anything, load local orders.
    if (_orders.isEmpty) {
      final saved = await _storage.readOrders();

      _orders.addAll(
        saved.map(
          (e) => app_order.Order.fromJson(
            (e as Map).cast<String, dynamic>(),
          ),
        ),
      );
    }

    loaded = true;
    notifyListeners();
  }

  Future<app_order.Order> placeOrder({
    required String name,
    required String locality,
    required String city,
    required String state,
    required String pincode,
    required String mobile,
    required List<CartItem> items,
    required double itemCost,
    required double deliveryCost,
  }) async {
    final order = app_order.Order(
      id: 'ORD${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      locality: locality,
      city: city,
      state: state,
      pincode: pincode,
      mobile: mobile,
      time: DateTime.now(),
      items: items,
      itemCost: itemCost,
      deliveryCost: deliveryCost,
      deliveryStatus: app_order.DeliveryStatus.placed,
    );

    // Add the new order to the local list.
    _orders.add(order);

    notifyListeners();

    // Save locally.
    await _storage.saveOrders(
      _orders.map((e) => e.toJson()).toList(),
    );

    // Save to Firebase when a user is signed in.
    if (Firebase.apps.isNotEmpty &&
        fb.FirebaseAuth.instance.currentUser != null) {
      try {
        final uid = fb.FirebaseAuth.instance.currentUser!.uid;

        await FirebaseFirestore.instance
            .collection('orders')
            .doc(order.id)
            .set({
          ...order.toJson(),
          'userId': uid,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {
        // Local order remains available if Firebase is temporarily unavailable.
      }
    }

    return order;
  }
}