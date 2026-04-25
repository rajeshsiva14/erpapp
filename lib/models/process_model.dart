class ProcessRateModel {
  final String id;
  final String name;
  final String? nameTa;
  final double rate;

  ProcessRateModel({
    required this.id,
    required this.name,
    this.nameTa,
    required this.rate,
  });

  factory ProcessRateModel.fromMap(Map<String, dynamic> map) => ProcessRateModel(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    nameTa: map['nameTa'],
    rate: (map['rate'] as num?)?.toDouble() ?? 0,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'nameTa': nameTa,
    'rate': rate,
  };

  ProcessRateModel copyWith({
    String? id,
    String? name,
    String? nameTa,
    double? rate,
  }) => ProcessRateModel(
    id: id ?? this.id,
    name: name ?? this.name,
    nameTa: nameTa ?? this.nameTa,
    rate: rate ?? this.rate,
  );
}
