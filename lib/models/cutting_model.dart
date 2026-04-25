class CuttingModel {
  final String id;
  final String orderId;
  final String orderNo;
  final double fabricMeter;
  final double markerRatio;
  final int totalPieces;
  final int bundleCount;
  final int bundleSize; // pieces per bundle
  final String cuttingMaster;
  final double lossPercent;
  final DateTime date;

  CuttingModel({
    required this.id,
    required this.orderId,
    required this.orderNo,
    required this.fabricMeter,
    required this.markerRatio,
    required this.totalPieces,
    required this.bundleCount,
    this.bundleSize = 10,
    required this.cuttingMaster,
    this.lossPercent = 0,
    required this.date,
  });

  factory CuttingModel.fromMap(Map<String, dynamic> map) => CuttingModel(
    id: map['id'] ?? '',
    orderId: map['orderId'] ?? '',
    orderNo: map['orderNo'] ?? '',
    fabricMeter: (map['fabricMeter'] as num?)?.toDouble() ?? 0,
    markerRatio: (map['markerRatio'] as num?)?.toDouble() ?? 0,
    totalPieces: map['totalPieces'] ?? 0,
    bundleCount: map['bundleCount'] ?? 0,
    bundleSize: map['bundleSize'] ?? 10,
    cuttingMaster: map['cuttingMaster'] ?? '',
    lossPercent: (map['lossPercent'] as num?)?.toDouble() ?? 0,
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'orderNo': orderNo,
    'fabricMeter': fabricMeter,
    'markerRatio': markerRatio,
    'totalPieces': totalPieces,
    'bundleCount': bundleCount,
    'bundleSize': bundleSize,
    'cuttingMaster': cuttingMaster,
    'lossPercent': lossPercent,
    'date': date.toIso8601String(),
  };
}
