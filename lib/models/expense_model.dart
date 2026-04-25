class ExpenseModel {
  final String id;
  final String type;
  final String? orderId;
  final double amount;
  final String description;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.type,
    this.orderId,
    required this.amount,
    required this.description,
    required this.date,
  });

  factory ExpenseModel.fromMap(Map<String, dynamic> map) => ExpenseModel(
    id: map['id'] ?? '',
    type: map['type'] ?? '',
    orderId: map['orderId'],
    amount: (map['amount'] as num?)?.toDouble() ?? 0,
    description: map['description'] ?? '',
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type,
    'orderId': orderId,
    'amount': amount,
    'description': description,
    'date': date.toIso8601String(),
  };
}
