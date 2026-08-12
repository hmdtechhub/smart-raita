import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/storage_service.dart';

/// Reactive cart — every add/remove/quantity change notifies listeners
/// immediately (badge counts, totals, line items all stay in sync) and is
/// persisted locally so the cart survives an app restart.
class CartProvider extends ChangeNotifier {
  CartProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get subtotal => _items.fold(0, (sum, i) => sum + i.lineTotal);
  double get deliveryTotal => _items.fold(0, (sum, i) => sum + i.product.deliveryValue);
  double get grandTotal => subtotal + deliveryTotal;
  bool get isEmpty => _items.isEmpty;

  Future<void> restore() async {
    final raw = await _storage.readCart();
    _items
      ..clear()
      ..addAll(raw.map((e) => CartItem.fromJson((e as Map).cast<String, dynamic>())));
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.saveCart(_items.map((e) => e.toJson()).toList());
  }

  void addProduct(Product product, {int quantity = 1, Map<String, String> attributes = const {}}) {
    final existingIndex = _items.indexWhere((i) => i.product.id == product.id);
    if (existingIndex != -1) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(product: product, quantity: quantity, selectedAttributes: attributes));
    }
    notifyListeners();
    _persist();
  }

  void incrementQuantity(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;
    _items[index].quantity++;
    notifyListeners();
    _persist();
  }

  void decrementQuantity(String productId) {
    final index = _items.indexWhere((i) => i.product.id == productId);
    if (index == -1) return;
    if (_items[index].quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index].quantity--;
    }
    notifyListeners();
    _persist();
  }

  void removeItem(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
    _persist();
  }

  void clear() {
    _items.clear();
    notifyListeners();
    _persist();
  }
}
