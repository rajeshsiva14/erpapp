class YarnModel {
  final String id;
  final String supplierName;
  final String yarnName; // e.g. Cotton, Polyester
  final String yarnNumber; // e.g. 40s, 60s
  final String color;
  final double rate;
  final double quantity; // User-requested "Count" for calculation
  final String? orderId;
  final DateTime createdAt;

  YarnModel({
    required this.id,
    required this.supplierName,
    required this.yarnName,
    required this.yarnNumber,
    required this.color,
    required this.rate,
    required this.quantity,
    this.orderId,
    required this.createdAt,
  });

  double get totalCost => rate * quantity;

  factory YarnModel.fromMap(Map<String, dynamic> map) => YarnModel(
    id: map['id'] ?? '',
    supplierName: map['supplierName'] ?? '',
    yarnName: map['yarnName'] ?? '',
    yarnNumber: map['yarnNumber'] ?? map['count'] ?? '',
    color: map['color'] ?? '',
    rate: (map['rate'] as num?)?.toDouble() ?? 0,
    quantity:
        (map['quantity'] as num?)?.toDouble() ??
        (map['kgs'] as num?)?.toDouble() ??
        0,
    orderId: map['orderId'],
    createdAt:
        DateTime.tryParse(map['createdAt'] ?? map['date'] ?? '') ??
        DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'supplierName': supplierName,
    'yarnName': yarnName,
    'yarnNumber': yarnNumber,
    'color': color,
    'rate': rate,
    'quantity': quantity,
    'orderId': orderId,
    'createdAt': createdAt.toIso8601String(),
  };

  YarnModel copyWith({
    String? supplierName,
    String? yarnName,
    String? yarnNumber,
    String? color,
    double? rate,
    double? quantity,
    String? orderId,
    DateTime? createdAt,
  }) => YarnModel(
    id: id,
    supplierName: supplierName ?? this.supplierName,
    yarnName: yarnName ?? this.yarnName,
    yarnNumber: yarnNumber ?? this.yarnNumber,
    color: color ?? this.color,
    rate: rate ?? this.rate,
    quantity: quantity ?? this.quantity,
    orderId: orderId ?? this.orderId,
    createdAt: createdAt ?? this.createdAt,
  );
}
