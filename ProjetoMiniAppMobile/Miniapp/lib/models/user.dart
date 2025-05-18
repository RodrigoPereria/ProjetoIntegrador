class User {
  final int? id;
  final String username;
  final String email;
  final String? motivationalArea;

  User({
    this.id,
    required this.username,
    required this.email,
    this.motivationalArea,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'motivationalArea': motivationalArea,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'],
      email: map['email'],
      motivationalArea: map['motivationalArea'],
    );
  }
}