class BuyerModel {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final DateTime createdAt;

  BuyerModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    required this.createdAt,
  });

  factory BuyerModel.fromMap(Map<String, dynamic> map) => BuyerModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    phone: map['phone'],
    email: map['email'],
    address: map['address'],
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'address': address,
    'createdAt': createdAt.toIso8601String(),
  };

  BuyerModel copyWith({String? id, String? name, String? phone, String? email, String? address}) => BuyerModel(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    address: address ?? this.address,
    createdAt: createdAt,
  );
}
