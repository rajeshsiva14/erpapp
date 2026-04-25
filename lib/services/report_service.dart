import '../providers/order_provider.dart';
import '../providers/production_provider.dart';

/// Aggregates data from providers to generate report summaries.
class ReportService {
  final OrderProvider orderProvider;
  final ProductionProvider productionProvider;

  ReportService({required this.orderProvider, required this.productionProvider});

  // ── Production ─────────────────────────────────────────────────────────
  Map<String, int> getProcessWiseOutput() {
    final logs = productionProvider.stitchingLogs;
    final Map<String, int> result = {};
    for (final l in logs) {
      result[l.processName] = (result[l.processName] ?? 0) + l.outQty;
    }
    return result;
  }

  Map<String, int> getWorkerWiseOutput() {
    final logs = productionProvider.stitchingLogs;
    final Map<String, int> result = {};
    for (final l in logs) {
      result[l.workerName] = (result[l.workerName] ?? 0) + l.outQty;
    }
    return result;
  }

  // ── Costing ─────────────────────────────────────────────────────────────
  double getTotalSales() =>
      orderProvider.orders.fold(0.0, (s, o) => s + (o.saleAmount ?? 0));

  double getMaterialCost() =>
      productionProvider.yarns.fold(0.0, (s, y) => s + y.totalCost);

  double getSalaryCost() =>
      productionProvider.salaries.fold(0.0, (s, sal) => s + sal.totalSalary);

  double getOtherExpenses() => productionProvider.totalExpenses;

  double getTotalCost() => getMaterialCost() + getSalaryCost() + getOtherExpenses();

  double getProfit() => getTotalSales() - getTotalCost();

  double getCostPerPiece() {
    final pieces = orderProvider.orders.fold(0, (s, o) => s + o.completedQty);
    final cost = getTotalCost();
    return pieces > 0 ? cost / pieces : 0;
  }

  // ── WIP ─────────────────────────────────────────────────────────────────
  Map<String, int> getWipByStage() => productionProvider.wipByStage;

  double getOverallRejectionPercent() => productionProvider.getOverallRejectionPercent();
}
