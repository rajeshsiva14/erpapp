class BillItem {
  final String description;
  final int quantity;
  final double unitPrice;

  BillItem({
    required this.description,
    required this.quantity,
    required this.unitPrice,
  });

  double get amount => quantity * unitPrice;

  Map<String, dynamic> toMap() => {
    'description': description,
    'quantity': quantity,
    'unitPrice': unitPrice,
  };

  factory BillItem.fromMap(Map<String, dynamic> map) => BillItem(
    description: map['description'] ?? '',
    quantity: map['quantity'] ?? 0,
    unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0,
  );
}

class BillModel {
  final String id;
  final String invoiceNo;
  final String orderId;
  final String orderNo;
  final String buyerName;
  final List<BillItem> items;
  final double discount;
  final double taxPercentage;
  final DateTime createdAt;

  BillModel({
    required this.id,
    required this.invoiceNo,
    required this.orderId,
    required this.orderNo,
    required this.buyerName,
    required this.items,
    this.discount = 0,
    this.taxPercentage = 5.0, // Default for Garments
    required this.createdAt,
  });

  double get subTotal => items.fold(0, (s, item) => s + item.amount);
  double get totalAfterDiscount => subTotal - discount;
  double get taxAmount => totalAfterDiscount * (taxPercentage / 100);
  double get grandTotal => totalAfterDiscount + taxAmount;

  Map<String, dynamic> toMap() => {
    'id': id,
    'invoiceNo': invoiceNo,
    'orderId': orderId,
    'orderNo': orderNo,
    'buyerName': buyerName,
    'items': items.map((x) => x.toMap()).toList(),
    'discount': discount,
    'taxPercentage': taxPercentage,
    'createdAt': createdAt.toIso8601String(),
  };

  factory BillModel.fromMap(Map<String, dynamic> map) => BillModel(
    id: map['id'] ?? '',
    invoiceNo: map['invoiceNo'] ?? '',
    orderId: map['orderId'] ?? '',
    orderNo: map['orderNo'] ?? '',
    buyerName: map['buyerName'] ?? '',
    items: (map['items'] as List? ?? [])
        .map((x) => BillItem.fromMap(Map<String, dynamic>.from(x)))
        .toList(),
    discount: (map['discount'] as num?)?.toDouble() ?? 0,
    taxPercentage: (map['taxPercentage'] as num?)?.toDouble() ?? 5.0,
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );
}
