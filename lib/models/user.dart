class User {
  final int? userId;
  final String name;
  final String email;
  final String password;
  final String? employmentStatus;

  User({
    this.userId,
    required this.name,
    required this.email,
    required this.password,
    this.employmentStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'email': email,
      'password': password,
      'employmentStatus': employmentStatus ?? 'Employed',
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      userId: map['userId'],
      name: map['name'],
      email: map['email'],
      password: map['password'],
      employmentStatus: map['employmentStatus'],
    );
  }
}
