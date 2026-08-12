import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper around SharedPreferences (works on Android, iOS, web and
/// desktop) used to persist session, cart, orders and community posts
/// locally, so the reactive providers survive an app restart without
/// needing a backend.
class StorageService {
  static const _kSession = 'session_email';
  static const _kUsers = 'users_db';
  static const _kCart = 'cart_items';
  static const _kOrders = 'orders_db';
  static const _kPosts = 'posts_db';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  // ---- session ----
  Future<void> saveSession(String email) async {
    final prefs = await _prefs;
    await prefs.setString(_kSession, email);
  }

  Future<String?> readSession() async {
    final prefs = await _prefs;
    return prefs.getString(_kSession);
  }

  Future<void> clearSession() async {
    final prefs = await _prefs;
    await prefs.remove(_kSession);
  }

  // ---- users (local auth "database") ----
  Future<Map<String, dynamic>> readUsers() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_kUsers);
    if (raw == null || raw.isEmpty) return {};
    return (jsonDecode(raw) as Map).cast<String, dynamic>();
  }

  Future<void> saveUsers(Map<String, dynamic> users) async {
    final prefs = await _prefs;
    await prefs.setString(_kUsers, jsonEncode(users));
  }

  // ---- generic keyed JSON list persistence (cart / orders / posts) ----
  Future<List<dynamic>> _readList(String key) async {
    final prefs = await _prefs;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    return jsonDecode(raw) as List<dynamic>;
  }

  Future<void> _saveList(String key, List<dynamic> value) async {
    final prefs = await _prefs;
    await prefs.setString(key, jsonEncode(value));
  }

  Future<List<dynamic>> readCart() => _readList(_kCart);
  Future<void> saveCart(List<dynamic> items) => _saveList(_kCart, items);

  Future<List<dynamic>> readOrders() => _readList(_kOrders);
  Future<void> saveOrders(List<dynamic> orders) => _saveList(_kOrders, orders);

  Future<List<dynamic>> readPosts() => _readList(_kPosts);
  Future<void> savePosts(List<dynamic> posts) => _saveList(_kPosts, posts);
}
