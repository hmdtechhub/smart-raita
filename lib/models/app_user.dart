/// Profile stored under Firestore `users/{uid}`.
class AppUser {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String state;
  final String district;
  /// Used only by the offline/demo fallback. Never persisted when Firebase is active.
  final String password;

  const AppUser({
    this.uid = '',
    required this.email,
    required this.name,
    this.phone = '',
    this.state = '',
    this.district = '',
    this.password = '',
  });

  AppUser copyWith({
    String? name,
    String? phone,
    String? state,
    String? district,
  }) {
    return AppUser(
      uid: uid,
      email: email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      state: state ?? this.state,
      district: district ?? this.district,
      password: password,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'email': email,
        'name': name,
        'phone': phone,
        'state': state,
        'district': district,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        uid: json['uid'] as String? ?? '',
        email: json['email'] as String? ?? '',
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        state: json['state'] as String? ?? '',
        district: json['district'] as String? ?? '',
        password: json['password'] as String? ?? '',
      );
}
