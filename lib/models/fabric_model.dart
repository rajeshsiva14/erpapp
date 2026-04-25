class FabricModel {
  final String id;
  final String fabricType;
  final String rollNo;
  final double meter;
  final double weight;
  final double availableMeter;
  final double reservedMeter;
  final double usedMeter;
  final String? orderId;
  final DateTime createdAt;

  FabricModel({
    required this.id,
    required this.fabricType,
    required this.rollNo,
    required this.meter,
    required this.weight,
    required this.availableMeter,
    this.reservedMeter = 0,
    this.usedMeter = 0,
    this.orderId,
    required this.createdAt,
  });

  factory FabricModel.fromMap(Map<String, dynamic> map) => FabricModel(
    id: map['id'] ?? '',
    fabricType: map['fabricType'] ?? '',
    rollNo: map['rollNo'] ?? '',
    meter: (map['meter'] as num?)?.toDouble() ?? 0,
    weight: (map['weight'] as num?)?.toDouble() ?? 0,
    availableMeter: (map['availableMeter'] as num?)?.toDouble() ?? 0,
    reservedMeter: (map['reservedMeter'] as num?)?.toDouble() ?? 0,
    usedMeter: (map['usedMeter'] as num?)?.toDouble() ?? 0,
    orderId: map['orderId'],
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'fabricType': fabricType,
    'rollNo': rollNo,
    'meter': meter,
    'weight': weight,
    'availableMeter': availableMeter,
    'reservedMeter': reservedMeter,
    'usedMeter': usedMeter,
    'orderId': orderId,
    'createdAt': createdAt.toIso8601String(),
  };

  FabricModel copyWith({double? availableMeter, double? reservedMeter, double? usedMeter}) =>
      FabricModel(
        id: id,
        fabricType: fabricType,
        rollNo: rollNo,
        meter: meter,
        weight: weight,
        availableMeter: availableMeter ?? this.availableMeter,
        reservedMeter: reservedMeter ?? this.reservedMeter,
        usedMeter: usedMeter ?? this.usedMeter,
        orderId: orderId,
        createdAt: createdAt,
      );
}
