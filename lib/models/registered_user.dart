class RegisteredUser {
  final String userId;
  final String username;
  final String password;
  final String name;
  final String phone;
  final String priority; // 'user' or 'driver'
  final DateTime addedAt;

  RegisteredUser({
    required this.userId,
    required this.username,
    required this.password,
    required this.name,
    required this.phone,
    required this.priority,
    required this.addedAt,
  });

  factory RegisteredUser.fromJson(Map<String, dynamic> json) => RegisteredUser(
    userId: json['userId'] as String,
    username: json['username'] as String,
    password: json['password'] as String? ?? '',
    name: json['name'] as String,
    phone: json['phone'] as String,
    priority: json['priority'] as String,
    addedAt: DateTime.parse(json['addedAt'] as String),
  );

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'username': username,
    'password': password,
    'name': name,
    'phone': phone,
    'priority': priority,
    'addedAt': addedAt.toIso8601String(),
  };
}
