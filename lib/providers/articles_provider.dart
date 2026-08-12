import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../services/mock_data_service.dart';

class ArticlesProvider extends ChangeNotifier {
  List<Article> _fruits = [];
  List<Article> _machines = [];
  bool loaded = false;
  bool usingFirestore = false;

  List<Article> get fruits => List.unmodifiable(_fruits);
  List<Article> get machines => List.unmodifiable(_machines);

  Future<void> load() async {
    if (loaded) return;
    try {
      if (Firebase.apps.isNotEmpty) {
        final fruitSnap = await FirebaseFirestore.instance.collection('articles_fruits').get();
        final machineSnap = await FirebaseFirestore.instance.collection('articles_machines').get();
        if (fruitSnap.docs.isNotEmpty || machineSnap.docs.isNotEmpty) {
          _fruits = fruitSnap.docs.map((d) => Article.fromJson(d.data(), category: 'fruit')).toList();
          _machines = machineSnap.docs.map((d) => Article.fromJson(d.data(), category: 'machine')).toList();
          usingFirestore = true;
        }
      }
    } catch (_) {}
    if (_fruits.isEmpty) _fruits = MockDataService.fruitArticles();
    if (_machines.isEmpty) _machines = MockDataService.machineArticles();
    loaded = true;
    notifyListeners();
  }

  Article? byTitle(String title, {required String category}) {
    final list = category == 'fruit' ? _fruits : _machines;
    for (final a in list) {
      if (a.title == title) return a;
    }
    return null;
  }
}
