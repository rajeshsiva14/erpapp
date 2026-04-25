class DispatchModel {
  final String id;
  final String orderId;
  final String orderNo;
  final int dispatchQty;
  final int balanceQty;
  final String transportName;
  final String lrNumber;
  final DateTime date;

  DispatchModel({
    required this.id,
    required this.orderId,
    required this.orderNo,
    required this.dispatchQty,
    required this.balanceQty,
    required this.transportName,
    required this.lrNumber,
    required this.date,
  });

  factory DispatchModel.fromMap(Map<String, dynamic> map) => DispatchModel(
    id: map['id'] ?? '',
    orderId: map['orderId'] ?? '',
    orderNo: map['orderNo'] ?? '',
    dispatchQty: map['dispatchQty'] ?? 0,
    balanceQty: map['balanceQty'] ?? 0,
    transportName: map['transportName'] ?? '',
    lrNumber: map['lrNumber'] ?? '',
    date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'orderNo': orderNo,
    'dispatchQty': dispatchQty,
    'balanceQty': balanceQty,
    'transportName': transportName,
    'lrNumber': lrNumber,
    'date': date.toIso8601String(),
  };
}
