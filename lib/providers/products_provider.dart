import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/mock_data_service.dart';

const List<String> kProductCategories = ['fertilizer', 'pestiside', 'machine', 'seed', 'tool'];

class ProductsProvider extends ChangeNotifier {
  List<Product> _all = [];
  String _category = 'fertilizer';
  String _query = '';
  bool loaded = false;
  bool usingFirestore = false;

  String get category => _category;
  String get query => _query;
  List<Product> get all => List.unmodifiable(_all);

  List<Product> get visible {
    return _all.where((p) {
      final matchesCategory = p.type == _category;
      final matchesQuery = _query.isEmpty || p.title.toLowerCase().contains(_query.toLowerCase());
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<Product> get featured => _all.where((p) => p.rating >= 4.4).take(8).toList();

  Future<void> load() async {
    if (loaded) return;
    try {
      if (Firebase.apps.isNotEmpty) {
        final snap = await FirebaseFirestore.instance.collection('products').get();
        if (snap.docs.isNotEmpty) {
          _all = snap.docs.map((d) => Product.fromJson({...d.data(), 'id': d.id})).toList();
          usingFirestore = true;
        }
      }
    } catch (_) {
      // Use bundled catalogue if Firestore is unavailable.
    }
    if (_all.isEmpty) _all = MockDataService.products();
    loaded = true;
    notifyListeners();
  }

  void setCategory(String category) {
    _category = category;
    notifyListeners();
  }

  void setQuery(String query) {
    _query = query;
    notifyListeners();
  }

  Product? byId(String id) {
    for (final p in _all) {
      if (p.id == id) return p;
    }
    return null;
  }
}
