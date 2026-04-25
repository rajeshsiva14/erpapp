class BundleModel {
  final String id;
  final String bundleNo;
  final String orderId;
  final String orderNo;
  final String cuttingId;
  final String size;
  final int quantity;
  final String currentStage;
  final DateTime createdAt;
  final DateTime updatedAt;

  BundleModel({
    required this.id,
    required this.bundleNo,
    required this.orderId,
    required this.orderNo,
    required this.cuttingId,
    required this.size,
    required this.quantity,
    this.currentStage = 'patti_heat',
    required this.createdAt,
    required this.updatedAt,
  });

  factory BundleModel.fromMap(Map<String, dynamic> map) => BundleModel(
    id: map['id'] ?? '',
    bundleNo: map['bundleNo'] ?? '',
    orderId: map['orderId'] ?? '',
    orderNo: map['orderNo'] ?? '',
    cuttingId: map['cuttingId'] ?? '',
    size: map['size'] ?? '',
    quantity: map['quantity'] ?? 0,
    currentStage: map['currentStage'] ?? 'patti_heat',
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'bundleNo': bundleNo,
    'orderId': orderId,
    'orderNo': orderNo,
    'cuttingId': cuttingId,
    'size': size,
    'quantity': quantity,
    'currentStage': currentStage,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  BundleModel copyWith({String? currentStage}) => BundleModel(
    id: id,
    bundleNo: bundleNo,
    orderId: orderId,
    orderNo: orderNo,
    cuttingId: cuttingId,
    size: size,
    quantity: quantity,
    currentStage: currentStage ?? this.currentStage,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}
