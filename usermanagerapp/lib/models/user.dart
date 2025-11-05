class User {
  final String? id;
  final String username;
  final String email;
  final String password;
  final String? image;

  User({
    this.id,
    required this.username,
    required this.email,
    this.password = '',
    this.image,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'],
      username: json['username'],
      email: json['email'],
      image: json['image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
    };
  }
}
