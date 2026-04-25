class WorkerModel {
  final String id;
  final String name;
  final String? phone;
  final String assignedProcess; // primary process
  final List<String> skillIds; // list of IDs from ProcessRateModel
  final String salaryType; // piece_rate or monthly
  final double pieceRate;
  final double monthlySalary;
  final DateTime createdAt;
  final String? employeeType; // worker, employee, supervisor
  final String? designation;
  final String? gender; // male, female

  WorkerModel({
    required this.id,
    required this.name,
    this.phone,
    required this.assignedProcess,
    this.skillIds = const [],
    this.salaryType = 'piece_rate',
    this.pieceRate = 0,
    this.monthlySalary = 0,
    required this.createdAt,
    this.employeeType = 'worker',
    this.designation,
    this.gender,
  });

  factory WorkerModel.fromMap(Map<String, dynamic> map) => WorkerModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    phone: map['phone'],
    assignedProcess: map['assignedProcess'] ?? '',
    skillIds: List<String>.from(map['skillIds'] ?? []),
    salaryType: map['salaryType'] ?? 'piece_rate',
    pieceRate: (map['pieceRate'] as num?)?.toDouble() ?? 0,
    monthlySalary: (map['monthlySalary'] as num?)?.toDouble() ?? 0,
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    employeeType: map['employeeType'] ?? 'worker',
    designation: map['designation'],
    gender: map['gender'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'phone': phone,
    'assignedProcess': assignedProcess,
    'skillIds': skillIds,
    'salaryType': salaryType,
    'pieceRate': pieceRate,
    'monthlySalary': monthlySalary,
    'createdAt': createdAt.toIso8601String(),
    'employeeType': employeeType,
    'designation': designation,
    'gender': gender,
  };

  WorkerModel copyWith({
    String? name,
    String? phone,
    String? assignedProcess,
    List<String>? skillIds,
    String? salaryType,
    double? pieceRate,
    double? monthlySalary,
    String? employeeType,
    String? designation,
    String? gender,
  }) => WorkerModel(
    id: id,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    assignedProcess: assignedProcess ?? this.assignedProcess,
    skillIds: skillIds ?? this.skillIds,
    salaryType: salaryType ?? this.salaryType,
    pieceRate: pieceRate ?? this.pieceRate,
    monthlySalary: monthlySalary ?? this.monthlySalary,
    createdAt: createdAt,
    employeeType: employeeType ?? this.employeeType,
    designation: designation ?? this.designation,
    gender: gender ?? this.gender,
  );
}
