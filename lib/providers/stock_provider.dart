import 'package:flutter/foundation.dart';
import '../models/fabric_model.dart';
import '../models/yarn_model.dart';
import '../config/constants.dart';

class StockProvider extends ChangeNotifier {
  // ── Fabric ─────────────────────────────────────────────────────────────────
  final List<FabricModel> _fabrics = [
    FabricModel(
      id: 'f1',
      fabricType: 'Cotton Knit 180GSM',
      rollNo: 'R001',
      meter: 500,
      weight: 90,
      availableMeter: 350,
      reservedMeter: 100,
      usedMeter: 50,
      createdAt: DateTime.now(),
    ),
    FabricModel(
      id: 'f2',
      fabricType: 'Pique 220GSM',
      rollNo: 'R002',
      meter: 300,
      weight: 66,
      availableMeter: 300,
      createdAt: DateTime.now(),
    ),
    FabricModel(
      id: 'f3',
      fabricType: 'Cotton Jersey 160GSM',
      rollNo: 'R003',
      meter: 200,
      weight: 32,
      availableMeter: 80,
      usedMeter: 120,
      createdAt: DateTime.now(),
    ),
  ];

  List<FabricModel> get fabrics => List.unmodifiable(_fabrics);
  double get totalFabricMeter => _fabrics.fold(0, (s, f) => s + f.meter);
  double get availableFabricMeter =>
      _fabrics.fold(0, (s, f) => s + f.availableMeter);

  void addFabric(FabricModel f) {
    _fabrics.add(f);
    notifyListeners();
  }

  void updateFabric(FabricModel updated) {
    final i = _fabrics.indexWhere((f) => f.id == updated.id);
    if (i != -1) {
      _fabrics[i] = updated;
      notifyListeners();
    }
  }

  void reduceFabric(String id, double usedMeter) {
    final i = _fabrics.indexWhere((f) => f.id == id);
    if (i != -1) {
      _fabrics[i] = _fabrics[i].copyWith(
        availableMeter: _fabrics[i].availableMeter - usedMeter,
        usedMeter: _fabrics[i].usedMeter + usedMeter,
      );
      notifyListeners();
    }
  }

  void deleteFabric(String id) {
    _fabrics.removeWhere((f) => f.id == id);
    notifyListeners();
  }

  // ── Yarn ───────────────────────────────────────────────────────────────────
  final List<YarnModel> _yarns = [
    YarnModel(
      id: 'y1',
      supplierName: 'Murali Yarns',
      yarnName: 'Cotton',
      yarnNumber: '40s',
      color: 'White',
      rate: 250,
      quantity: 500,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
    ),
    YarnModel(
      id: 'y2',
      supplierName: 'Senthil Textiles',
      yarnName: 'Polyester',
      yarnNumber: '60s',
      color: 'Navy Blue',
      rate: 350,
      quantity: 300,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  List<YarnModel> get yarns => List.unmodifiable(_yarns);
  double get totalYarnQty => _yarns.fold(0, (s, y) => s + y.quantity);
  double get totalYarnCost => _yarns.fold(0, (s, y) => s + y.totalCost);

  void addYarn(YarnModel y) {
    _yarns.add(y);
    notifyListeners();
  }

  void addYarns(List<YarnModel> items) {
    _yarns.addAll(items);
    notifyListeners();
  }

  // ── Low stock helpers ──────────────────────────────────────────────────────
  List<FabricModel> get lowStockFabrics => _fabrics
      .where((f) => f.meter > 0 && f.availableMeter / f.meter < 0.2)
      .toList();

  bool get hasLowStock => lowStockFabrics.isNotEmpty;
}
