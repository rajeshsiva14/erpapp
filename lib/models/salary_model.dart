class SalaryWorkItem {
  final String processId;
  final String processName;
  final double rate;
  final int pieces;

  SalaryWorkItem({
    required this.processId,
    required this.processName,
    required this.rate,
    required this.pieces,
  });

  double get amount => rate * pieces;

  Map<String, dynamic> toMap() => {
    'processId': processId,
    'processName': processName,
    'rate': rate,
    'pieces': pieces,
  };

  factory SalaryWorkItem.fromMap(Map<String, dynamic> map) => SalaryWorkItem(
    processId: map['processId'] ?? '',
    processName: map['processName'] ?? '',
    rate: (map['rate'] as num?)?.toDouble() ?? 0,
    pieces: map['pieces'] ?? 0,
  );
}

class SalaryModel {
  final String id;
  final String workerId;
  final String workerName;
  final int month;
  final int year;
  final int weekNumber;
  final DateTime? weekStartDate;
  final DateTime? weekEndDate;
  final String type; // piece_rate or monthly
  final List<SalaryWorkItem> workItems;
  final double otHours;
  final double otRate;
  final String? orderId;
  final double totalSalary;
  final double paidAmount;
  final DateTime createdAt;

  SalaryModel({
    required this.id,
    required this.workerId,
    required this.workerName,
    required this.month,
    required this.year,
    required this.weekNumber,
    this.weekStartDate,
    this.weekEndDate,
    required this.type,
    this.workItems = const [],
    this.otHours = 0,
    this.otRate = 0,
    this.orderId,
    required this.totalSalary,
    this.paidAmount = 0,
    required this.createdAt,
  });

  double get otAmount => otHours * otRate;
  double get totalPieces => workItems.fold(0.0, (s, item) => s + item.pieces);
  double get baseSalary => workItems.fold(0.0, (s, item) => s + item.amount);
  double get balanceAmount => totalSalary - paidAmount;

  factory SalaryModel.fromMap(Map<String, dynamic> map) => SalaryModel(
    id: map['id'] ?? '',
    workerId: map['workerId'] ?? '',
    workerName: map['workerName'] ?? '',
    month: map['month'] ?? 1,
    year: map['year'] ?? DateTime.now().year,
    weekNumber: map['weekNumber'] ?? 1,
    weekStartDate: DateTime.tryParse(map['weekStartDate'] ?? ''),
    weekEndDate: DateTime.tryParse(map['weekEndDate'] ?? ''),
    type: map['type'] ?? 'piece_rate',
    workItems: (map['workItems'] as List? ?? [])
        .map((x) => SalaryWorkItem.fromMap(Map<String, dynamic>.from(x)))
        .toList(),
    otHours: (map['otHours'] as num?)?.toDouble() ?? 0,
    otRate: (map['otRate'] as num?)?.toDouble() ?? 0,
    orderId: map['orderId'],
    totalSalary: (map['totalSalary'] as num?)?.toDouble() ?? 0,
    paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0,
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'workerId': workerId,
    'workerName': workerName,
    'month': month,
    'year': year,
    'weekNumber': weekNumber,
    'weekStartDate': weekStartDate?.toIso8601String(),
    'weekEndDate': weekEndDate?.toIso8601String(),
    'type': type,
    'workItems': workItems.map((x) => x.toMap()).toList(),
    'otHours': otHours,
    'otRate': otRate,
    'orderId': orderId,
    'totalSalary': totalSalary,
    'paidAmount': paidAmount,
    'createdAt': createdAt.toIso8601String(),
  };
}
