class CutPanelModel {
  final String id;
  final String orderId;
  final String styleName;
  final String color;
  final int frontQty;
  final int backQty;
  final int cuffQty;
  final int handCuffQty;
  final String? gadaType; // User mentioned "gada" for cuff
  final DateTime createdAt;

  CutPanelModel({
    required this.id,
    required this.orderId,
    required this.styleName,
    required this.color,
    this.frontQty = 0,
    this.backQty = 0,
    this.cuffQty = 0,
    this.handCuffQty = 0,
    this.gadaType,
    required this.createdAt,
  });

  factory CutPanelModel.fromMap(Map<String, dynamic> map) => CutPanelModel(
    id: map['id'] ?? '',
    orderId: map['orderId'] ?? '',
    styleName: map['styleName'] ?? '',
    color: map['color'] ?? '',
    frontQty: map['frontQty'] ?? 0,
    backQty: map['backQty'] ?? 0,
    cuffQty: map['cuffQty'] ?? 0,
    handCuffQty: map['handCuffQty'] ?? 0,
    gadaType: map['gadaType'],
    createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'orderId': orderId,
    'styleName': styleName,
    'color': color,
    'frontQty': frontQty,
    'backQty': backQty,
    'cuffQty': cuffQty,
    'handCuffQty': handCuffQty,
    'gadaType': gadaType,
    'createdAt': createdAt.toIso8601String(),
  };
}
