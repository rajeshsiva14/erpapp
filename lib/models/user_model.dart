class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // admin, supervisor, worker
  final String? phone;
  final List<String> permittedPages; // List of route strings
  final Map<String, bool> permissions; // e.g., {'canAdd': true, 'canDelete': true}

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.permittedPages = const [],
    this.permissions = const {},
  });

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    email: map['email'] ?? '',
    role: map['role'] ?? 'worker',
    phone: map['phone'],
    permittedPages: List<String>.from(map['permittedPages'] ?? []),
    permissions: Map<String, bool>.from(map['permissions'] ?? {}),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'phone': phone,
    'permittedPages': permittedPages,
    'permissions': permissions,
  };
}
