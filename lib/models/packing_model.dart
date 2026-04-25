class PackingModel {
  final String id;
  final String orderId;
  final int foldedQty;
  final int ironedQty;
  final int packedQty;
  final int cartonCount;
  final DateTime date;

  PackingModel({
    required this.id,
    required this.orderId,
    this.foldedQty = 0,
    this.ironedQty = 0,
    this.packedQty = 0,
    this.cartonCount = 0,
    required this.date,
  });

  factory PackingModel.fromMap(Map<String, dynamic> map) => PackingModel(
    id: map['id'] ?? '',
    orderId: map['orderId'] ?? '',
    foldedQty: map['foldedQty'] ?? 0,
    ironedQty: map['ironedQty'] ?? 0,
    packedQty: map['packedQty'] ?? 0,
    cartonCount: map['cartonCount'] ?? 0,
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'foldedQty': foldedQty,
    'ironedQty': ironedQty,
    'packedQty': packedQty,
    'cartonCount': cartonCount,
    'date': date.toIso8601String(),
  };
}
