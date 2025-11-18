class UIUser {
  final int id;
  String username;
  final String email;
  bool isOnline;

  UIUser({
    required this.id,
    required this.username,
    required this.email,
    this.isOnline = false, // default offline
  });

  factory UIUser.fromJson(Map<String, dynamic> json) {
    return UIUser(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      isOnline: json['isOnline'] ?? false,
    );
  }
}
