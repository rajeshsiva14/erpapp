class StockModel {
  final String id;
  final String fabricId;
  final double inQty;
  final double outQty;
  final String reason;
  final String? orderId;
  final DateTime date;

  StockModel({
    required this.id,
    required this.fabricId,
    this.inQty = 0,
    this.outQty = 0,
    required this.reason,
    this.orderId,
    required this.date,
  });

  factory StockModel.fromMap(Map<String, dynamic> map) => StockModel(
    id: map['id'] ?? '',
    fabricId: map['fabricId'] ?? '',
    inQty: (map['inQty'] as num?)?.toDouble() ?? 0,
    outQty: (map['outQty'] as num?)?.toDouble() ?? 0,
    reason: map['reason'] ?? '',
    orderId: map['orderId'],
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'fabricId': fabricId,
    'inQty': inQty,
    'outQty': outQty,
    'reason': reason,
    'orderId': orderId,
    'date': date.toIso8601String(),
  };
}
