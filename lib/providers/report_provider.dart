import 'package:flutter/foundation.dart';
import '../providers/order_provider.dart';
import '../providers/production_provider.dart';
import '../providers/expense_provider.dart';
import '../providers/stock_provider.dart';

class ReportProvider extends ChangeNotifier {
  final OrderProvider orderProvider;
  final ProductionProvider productionProvider;
  final ExpenseProvider expenseProvider;
  final StockProvider stockProvider;

  ReportProvider({
    required this.orderProvider,
    required this.productionProvider,
    required this.expenseProvider,
    required this.stockProvider,
  });

  // ── Production ─────────────────────────────────────────────────────────────
  Map<String, int> get processWiseOutput {
    final m = <String, int>{};
    for (final l in productionProvider.stitchingLogs) {
      m[l.processName] = (m[l.processName] ?? 0) + l.outQty;
    }
    return m;
  }

  Map<String, int> get workerWiseOutput {
    final m = <String, int>{};
    for (final l in productionProvider.stitchingLogs) {
      m[l.workerName] = (m[l.workerName] ?? 0) + l.outQty;
    }
    return m;
  }

  int get totalPiecesProduced =>
      productionProvider.stitchingLogs.fold(0, (s, l) => s + l.outQty);

  // ── WIP ────────────────────────────────────────────────────────────────────
  Map<String, int> get wipByStage => productionProvider.wipByStage;
  int get totalWip => wipByStage.values.fold(0, (s, v) => s + v);

  // ── Orders ─────────────────────────────────────────────────────────────────
  int get totalOrders => orderProvider.orders.length;
  int get plannedOrders => orderProvider.orders.where((o) => o.status == 'planned').length;
  int get inProductionOrders => orderProvider.orders.where((o) => o.status == 'in_production').length;
  int get completedOrders => orderProvider.orders.where((o) => o.status == 'completed').length;
  int get dispatchedOrders => orderProvider.orders.where((o) => o.status == 'dispatched').length;

  // ── Costing ────────────────────────────────────────────────────────────────
  double get totalSales =>
      orderProvider.orders.fold(0.0, (s, o) => s + (o.saleAmount ?? 0));

  double get materialCost => stockProvider.totalYarnCost;
  double get salaryCost => expenseProvider.totalSalaries;
  double get otherExpenses => expenseProvider.totalExpenses;
  double get totalCost => materialCost + salaryCost + otherExpenses;
  double get grossProfit => totalSales - totalCost;
  double get profitPercent => totalSales > 0 ? (grossProfit / totalSales * 100) : 0;

  double get costPerPiece {
    final pieces = orderProvider.orders.fold(0, (s, o) => s + o.completedQty);
    return pieces > 0 ? totalCost / pieces : 0;
  }

  // ── QC ─────────────────────────────────────────────────────────────────────
  double get overallRejectionPercent => productionProvider.getOverallRejectionPercent();

  // ── Stock ──────────────────────────────────────────────────────────────────
  double get totalFabricMeter => stockProvider.totalFabricMeter;
  double get availableFabricMeter => stockProvider.availableFabricMeter;
  bool get hasLowStock => stockProvider.hasLowStock;
}
