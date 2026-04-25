class StyleModel {
  final String styleName;
  final String fabricType;
  final int gsm;
  final String color;
  final Map<String, int> sizes; // e.g. {S: 100, M: 200, L: 150}

  // Expanded Specifications
  final String qualityNo;
  final String bodyColor;
  final String collar;
  final String cuff;
  final String patti;
  final String labelColor;
  final bool hasButton;
  final bool hasPocket;
  final bool hasEmbroidery;
  final String frontBackDetails;
  final String notes;

  StyleModel({
    required this.styleName,
    required this.fabricType,
    this.gsm = 180,
    required this.color,
    required this.sizes,
    this.qualityNo = '',
    this.bodyColor = '',
    this.collar = '',
    this.cuff = '',
    this.patti = '',
    this.labelColor = '',
    this.hasButton = false,
    this.hasPocket = false,
    this.hasEmbroidery = false,
    this.frontBackDetails = '',
    this.notes = '',
  });

  int get totalQty => sizes.values.fold(0, (a, b) => a + b);

  factory StyleModel.fromMap(Map<String, dynamic> map) => StyleModel(
    styleName: map['styleName'] ?? '',
    fabricType: map['fabricType'] ?? '',
    gsm: map['gsm'] ?? 180,
    color: map['color'] ?? '',
    sizes: Map<String, int>.from(
      (map['sizes'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
    ),
    qualityNo: map['qualityNo'] ?? '',
    bodyColor: map['bodyColor'] ?? '',
    collar: map['collar'] ?? '',
    cuff: map['cuff'] ?? '',
    patti: map['patti'] ?? '',
    labelColor: map['labelColor'] ?? '',
    hasButton: map['hasButton'] ?? false,
    hasPocket: map['hasPocket'] ?? false,
    hasEmbroidery: map['hasEmbroidery'] ?? false,
    frontBackDetails: map['frontBackDetails'] ?? '',
    notes: map['notes'] ?? '',
  );

  Map<String, dynamic> toMap() => {
    'styleName': styleName,
    'fabricType': fabricType,
    'gsm': gsm,
    'color': color,
    'sizes': sizes,
    'qualityNo': qualityNo,
    'bodyColor': bodyColor,
    'collar': collar,
    'cuff': cuff,
    'patti': patti,
    'labelColor': labelColor,
    'hasButton': hasButton,
    'hasPocket': hasPocket,
    'hasEmbroidery': hasEmbroidery,
    'frontBackDetails': frontBackDetails,
    'notes': notes,
  };

  StyleModel copyWith({
    String? styleName,
    String? fabricType,
    int? gsm,
    String? color,
    Map<String, int>? sizes,
    String? qualityNo,
    String? bodyColor,
    String? collar,
    String? cuff,
    String? patti,
    String? labelColor,
    bool? hasButton,
    bool? hasPocket,
    bool? hasEmbroidery,
    String? frontBackDetails,
    String? notes,
  }) => StyleModel(
    styleName: styleName ?? this.styleName,
    fabricType: fabricType ?? this.fabricType,
    gsm: gsm ?? this.gsm,
    color: color ?? this.color,
    sizes: sizes ?? this.sizes,
    qualityNo: qualityNo ?? this.qualityNo,
    bodyColor: bodyColor ?? this.bodyColor,
    collar: collar ?? this.collar,
    cuff: cuff ?? this.cuff,
    patti: patti ?? this.patti,
    labelColor: labelColor ?? this.labelColor,
    hasButton: hasButton ?? this.hasButton,
    hasPocket: hasPocket ?? this.hasPocket,
    hasEmbroidery: hasEmbroidery ?? this.hasEmbroidery,
    frontBackDetails: frontBackDetails ?? this.frontBackDetails,
    notes: notes ?? this.notes,
  );
}
