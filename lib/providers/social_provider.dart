import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/mock_data_service.dart';
import '../services/storage_service.dart';

/// Reactive community feed (replaces SocialMediaPostsFragment /
/// SMCreatePostFragment). Seed posts + anything the user creates locally
/// are merged and persisted, newest first.
class SocialProvider extends ChangeNotifier {
  SocialProvider({StorageService? storage}) : _storage = storage ?? StorageService();

  final StorageService _storage;
  final List<Post> _posts = [];
  bool loaded = false;

  List<Post> get posts {
    final sorted = List<Post>.from(_posts)..sort((a, b) => b.timeStamp.compareTo(a.timeStamp));
    return List.unmodifiable(sorted);
  }

  Future<void> load() async {
    if (loaded) return;
    final saved = await _storage.readPosts();
    if (saved.isEmpty) {
      _posts.addAll(MockDataService.seedPosts());
      await _persist();
    } else {
      _posts.addAll(saved.map((e) => Post.fromJson((e as Map).cast<String, dynamic>())));
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.savePosts(_posts.map((e) => e.toJson()).toList());
  }

  Future<void> createPost({
    required String name,
    required String userID,
    required String title,
    required String description,
    List<String> imageUrl = const [],
  }) async {
    final post = Post(
      id: 'user_post_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      userID: userID,
      title: title,
      description: description,
      timeStamp: DateTime.now(),
      uploadType: imageUrl.isEmpty ? '' : 'image',
      imageUrl: imageUrl,
    );
    _posts.insert(0, post);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final post = _posts[index];
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    notifyListeners();
    await _persist();
  }
}
