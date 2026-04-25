class StitchingLogModel {
  final String id;
  final String bundleId;
  final String bundleNo;
  final String processName;
  final String workerId;
  final String workerName;
  final int inQty;
  final int outQty;
  final int wastage;
  final int timeTakenMinutes;
  final DateTime date;

  StitchingLogModel({
    required this.id,
    required this.bundleId,
    required this.bundleNo,
    required this.processName,
    required this.workerId,
    required this.workerName,
    required this.inQty,
    required this.outQty,
    this.wastage = 0,
    this.timeTakenMinutes = 0,
    required this.date,
  });

  factory StitchingLogModel.fromMap(Map<String, dynamic> map) => StitchingLogModel(
    id: map['id'] ?? '',
    bundleId: map['bundleId'] ?? '',
    bundleNo: map['bundleNo'] ?? '',
    processName: map['processName'] ?? '',
    workerId: map['workerId'] ?? '',
    workerName: map['workerName'] ?? '',
    inQty: map['inQty'] ?? 0,
    outQty: map['outQty'] ?? 0,
    wastage: map['wastage'] ?? 0,
    timeTakenMinutes: map['timeTakenMinutes'] ?? 0,
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'bundleId': bundleId,
    'bundleNo': bundleNo,
    'processName': processName,
    'workerId': workerId,
    'workerName': workerName,
    'inQty': inQty,
    'outQty': outQty,
    'wastage': wastage,
    'timeTakenMinutes': timeTakenMinutes,
    'date': date.toIso8601String(),
  };
}
