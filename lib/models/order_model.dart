import 'style_model.dart';

class OrderModel {
  final String id;
  final String orderNo;
  final String buyerId;
  final String buyerName;
  final List<StyleModel> styles;
  final DateTime deliveryDate;
  final String status; // planned, in_production, completed, dispatched
  final int completedQty;
  final double? saleAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderModel({
    required this.id,
    required this.orderNo,
    required this.buyerId,
    required this.buyerName,
    required this.styles,
    required this.deliveryDate,
    this.status = 'planned',
    this.completedQty = 0,
    this.saleAmount,
    required this.createdAt,
    required this.updatedAt,
  });

  int get totalQty => styles.fold(0, (sum, s) => sum + s.totalQty);
  int get pendingQty => totalQty - completedQty;

  factory OrderModel.fromMap(Map<String, dynamic> map) => OrderModel(
    id: map['id'] ?? '',
    orderNo: map['orderNo'] ?? '',
    buyerId: map['buyerId'] ?? '',
    buyerName: map['buyerName'] ?? '',
    styles: (map['styles'] as List? ?? [])
        .map((s) => StyleModel.fromMap(Map<String, dynamic>.from(s)))
        .toList(),
    deliveryDate: DateTime.tryParse(map['deliveryDate'] ?? '') ?? DateTime.now(),
    status: map['status'] ?? 'planned',
    completedQty: map['completedQty'] ?? 0,
    saleAmount: (map['saleAmount'] as num?)?.toDouble(),
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(map['updatedAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderNo': orderNo,
    'buyerId': buyerId,
    'buyerName': buyerName,
    'styles': styles.map((s) => s.toMap()).toList(),
    'deliveryDate': deliveryDate.toIso8601String(),
    'status': status,
    'completedQty': completedQty,
    'saleAmount': saleAmount,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  OrderModel copyWith({
    String? id,
    String? orderNo,
    String? buyerId,
    String? buyerName,
    List<StyleModel>? styles,
    DateTime? deliveryDate,
    String? status,
    int? completedQty,
    double? saleAmount,
  }) => OrderModel(
    id: id ?? this.id,
    orderNo: orderNo ?? this.orderNo,
    buyerId: buyerId ?? this.buyerId,
    buyerName: buyerName ?? this.buyerName,
    styles: styles ?? this.styles,
    deliveryDate: deliveryDate ?? this.deliveryDate,
    status: status ?? this.status,
    completedQty: completedQty ?? this.completedQty,
    saleAmount: saleAmount ?? this.saleAmount,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );
}
