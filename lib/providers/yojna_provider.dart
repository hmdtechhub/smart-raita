import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/yojna.dart';
import '../services/mock_data_service.dart';

class YojnaProvider extends ChangeNotifier {
  List<Yojna> _all = [];
  bool loaded = false;
  bool usingFirestore = false;

  List<Yojna> get all => List.unmodifiable(_all);

  Future<void> load() async {
    if (loaded) return;
    try {
      if (Firebase.apps.isNotEmpty) {
        final snap = await FirebaseFirestore.instance.collection('yojnas').get();
        if (snap.docs.isNotEmpty) {
          _all = snap.docs.map((d) => Yojna.fromJson(d.data())).toList();
          usingFirestore = true;
        }
      }
    } catch (_) {}
    if (_all.isEmpty) _all = MockDataService.yojnas();
    loaded = true;
    notifyListeners();
  }

  Yojna? byName(String name) {
    for (final y in _all) {
      if (y.name == name) return y;
    }
    return null;
  }
}
