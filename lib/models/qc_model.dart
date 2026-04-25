class QcModel {
  final String id;
  final String orderId;
  final String orderNo;
  final String buyerName;
  final String type; // inline or final
  final Map<String, int> targetSizes;
  final Map<String, int> passSizes;
  final Map<String, int> rejectSizes;
  final List<Map<String, dynamic>> rejectReasons;
  final String checkedBy;
  final DateTime date;

  QcModel({
    required this.id,
    required this.orderId,
    required this.orderNo,
    required this.buyerName,
    required this.type,
    required this.targetSizes,
    required this.passSizes,
    this.rejectSizes = const {},
    this.rejectReasons = const [],
    this.checkedBy = 'QC Dept',
    required this.date,
  });

  int get totalTarget => targetSizes.values.fold(0, (a, b) => a + b);
  int get totalPass => passSizes.values.fold(0, (a, b) => a + b);
  int get totalReject => rejectSizes.values.fold(0, (a, b) => a + b);
  double get passPercent => totalTarget == 0 ? 0 : (totalPass / totalTarget) * 100;
  double get rejectPercent => totalTarget == 0 ? 0 : (totalReject / totalTarget) * 100;

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'orderNo': orderNo,
    'buyerName': buyerName,
    'type': type,
    'targetSizes': targetSizes,
    'passSizes': passSizes,
    'rejectSizes': rejectSizes,
    'rejectReasons': rejectReasons,
    'checkedBy': checkedBy,
    'date': date.toIso8601String(),
  };

  factory QcModel.fromMap(Map<String, dynamic> map) => QcModel(
    id: map['id'] ?? '',
    orderId: map['orderId'] ?? '',
    orderNo: map['orderNo'] ?? '',
    buyerName: map['buyerName'] ?? '',
    type: map['type'] ?? 'final',
    targetSizes: Map<String, int>.from(map['targetSizes'] ?? {}),
    passSizes: Map<String, int>.from(map['passSizes'] ?? {}),
    rejectSizes: Map<String, int>.from(map['rejectSizes'] ?? {}),
    rejectReasons: List<Map<String, dynamic>>.from(map['rejectReasons'] ?? []),
    checkedBy: map['checkedBy'] ?? 'QC Dept',
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );
}
