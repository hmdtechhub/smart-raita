/// Community feed post — matches SMPostListAdapter's fields (name, title,
/// description, timeStamp, uploadType, imageUrl, userID).
class Post {
  final String id;
  final String name;
  final String userID;
  final String title;
  final String description;
  final DateTime timeStamp;
  final String uploadType; // 'image' | ''
  final List<String> imageUrl;
  int likes;
  bool likedByMe;

  Post({
    required this.id,
    required this.name,
    required this.userID,
    required this.title,
    required this.description,
    required this.timeStamp,
    required this.uploadType,
    required this.imageUrl,
    this.likes = 0,
    this.likedByMe = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'userID': userID,
        'title': title,
        'description': description,
        'timeStamp': timeStamp.toIso8601String(),
        'uploadType': uploadType,
        'imageUrl': imageUrl,
        'likes': likes,
        'likedByMe': likedByMe,
      };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        userID: json['userID'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        timeStamp: DateTime.tryParse(json['timeStamp'] as String? ?? '') ?? DateTime.now(),
        uploadType: json['uploadType'] as String? ?? '',
        imageUrl: (json['imageUrl'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        likes: json['likes'] as int? ?? 0,
        likedByMe: json['likedByMe'] as bool? ?? false,
      );
}
