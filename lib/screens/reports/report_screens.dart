import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/charts/charts.dart';

/// Production Report — process + worker output
class ProductionReportScreen extends StatelessWidget {
  const ProductionReportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final logs = prod.stitchingLogs;
    final Map<String, int> byProcess = {};
    final Map<String, int> byWorker = {};
    for (final l in logs) {
      byProcess[l.processName] = (byProcess[l.processName] ?? 0) + l.outQty;
      byWorker[l.workerName] = (byWorker[l.workerName] ?? 0) + l.outQty;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Production Report / உற்பத்தி அறிக்கை')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SectionHeader(title: 'Process Output', titleTa: 'செயல்முறை விளைச்சல்'),
        AppCard(child: ProductionChart(data: byProcess)),
        const SizedBox(height: 20),
        SectionHeader(title: 'Worker-wise', titleTa: 'தொழிலாளர் வாரியான'),
        ...() {
          final sorted = byWorker.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
          final max = sorted.isEmpty ? 1 : sorted.first.value;
          return sorted.asMap().entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(child: Row(children: [
              CircleAvatar(radius: 18, backgroundColor: e.key == 0 ? AppColors.accentLight : AppColors.grey100,
                  child: Text(e.value.key[0], style: TextStyle(fontWeight: FontWeight.w900, color: e.key == 0 ? Colors.white : AppColors.grey700))),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.value.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ClipRRect(borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(value: max > 0 ? e.value.value / max : 0, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5)),
              ])),
              const SizedBox(width: 10),
              Text('${e.value.value} pcs', style: const TextStyle(fontWeight: FontWeight.w800)),
            ])),
          ));
        }(),
      ]),
    );
  }
}

/// Costing + Profit Report
class ProfitReportScreen extends StatelessWidget {
  const ProfitReportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final orders = context.watch<OrderProvider>().orders;
    final materialCost = prod.yarns.fold(0.0, (s, y) => s + y.totalCost);
    final salaryCost = prod.salaries.fold(0.0, (s, sal) => s + sal.totalSalary);
    final expenses = prod.totalExpenses;
    final totalCost = materialCost + salaryCost + expenses;
    final totalSales = orders.fold(0.0, (s, o) => s + (o.saleAmount ?? 0));
    final profit = totalSales - totalCost;
    final totalPieces = orders.fold(0, (s, o) => s + o.completedQty);

    return Scaffold(
      appBar: AppBar(title: const Text('Profit & Loss / லாப நஷ்டம்')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GradientCard(
          gradient: profit >= 0 ? AppColors.gradientGreen : AppColors.gradientRed,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(profit >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              Text(profit >= 0 ? 'PROFIT / லாபம்' : 'LOSS / நஷ்டம்',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
            ]),
            const SizedBox(height: 8),
            Text('₹${profit.abs().toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 20),
        AppCard(child: Column(children: [
          _row('Total Sales / விற்பனை', '₹${totalSales.toStringAsFixed(0)}', AppColors.statusCompleted),
          const Divider(height: 20),
          _row('Material Cost / பொருள்', '₹${materialCost.toStringAsFixed(0)}', AppColors.statusError),
          const SizedBox(height: 8),
          _row('Salary Cost / சம்பளம்', '₹${salaryCost.toStringAsFixed(0)}', AppColors.statusError),
          const SizedBox(height: 8),
          _row('Other Expenses / செலவு', '₹${expenses.toStringAsFixed(0)}', AppColors.statusError),
          const Divider(height: 20),
          _row('Total Cost / மொத்த செலவு', '₹${totalCost.toStringAsFixed(0)}', AppColors.grey900, bold: true),
          const SizedBox(height: 8),
          _row('Cost Per Piece / பீஸ் செலவு',
              totalPieces > 0 ? '₹${(totalCost / totalPieces).toStringAsFixed(2)}' : '—', AppColors.grey900),
        ])),
        const SizedBox(height: 20),
        SectionHeader(title: 'Expense Breakdown', titleTa: 'செலவு பிரிவு'),
        AppCard(child: ExpenseChart(data: prod.expenses.fold<Map<String, double>>({}, (m, e) {
          m[e.type] = (m[e.type] ?? 0) + e.amount; return m;
        }))),
      ]),
    );
  }

  Widget _row(String label, String value, Color color, {bool bold = false}) => Row(children: [
    Expanded(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
    Text(value, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w900 : FontWeight.w700, color: color)),
  ]);
}

/// WIP Report
class WipReportScreen extends StatelessWidget {
  const WipReportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final wip = prod.wipByStage;
    final totalWip = wip.values.fold(0, (s, v) => s + v);
    return Scaffold(
      appBar: AppBar(title: const Text('WIP Report / நடப்பு பணி')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        GradientCard(gradient: AppColors.gradientBlack, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Work In Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          const Text('நடப்பு பணி அறிக்கை', style: TextStyle(fontSize: 12, color: Colors.white60)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _whiteMetric('Total Bundles', '${prod.bundles.length}'),
            _whiteMetric('WIP Pieces', '$totalWip'),
            _whiteMetric('Cutting', '${prod.cuttings.fold(0, (s, c) => s + c.totalPieces)}'),
          ]),
        ])),
        const SizedBox(height: 20),
        SectionHeader(title: 'By Stage', titleTa: 'நிலை வாரியான'),
        ...AppConstants.stitchingProcesses.map((p) {
          final qty = wip[p] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(child: Row(children: [
              Container(width: 4, height: 36,
                  decoration: BoxDecoration(color: qty > 0 ? AppColors.primary : AppColors.grey200, borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppConstants.stitchingProcessNames[p] ?? p,
                    style: TextStyle(fontSize: 13, fontWeight: qty > 0 ? FontWeight.w700 : FontWeight.w400,
                        color: qty > 0 ? AppColors.textPrimary : AppColors.textMuted)),
                Text(AppConstants.stitchingProcessNamesTamil[p] ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
              ])),
              qty > 0
                  ? Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(8)),
                      child: Text('$qty pcs', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)))
                  : const Text('—', style: TextStyle(color: AppColors.textMuted)),
            ])),
          );
        }),
      ]),
    );
  }
  Widget _whiteMetric(String l, String v) => Column(children: [
    Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
    Text(l, style: const TextStyle(fontSize: 10, color: Colors.white60)),
  ]);
}

/// Stock Report
class StockReportScreen extends StatelessWidget {
  const StockReportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Stock Report / கையிருப்பு அறிக்கை')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SectionHeader(title: 'Fabric Stock', titleTa: 'துணி கையிருப்பு'),
        ...prod.fabrics.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(f.fabricType, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('Roll: ${f.rollNo} · ${f.weight}kg', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ])),
              Text('${f.meter}m total', style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _pill('Available', '${f.availableMeter}m', AppColors.statusCompletedBg, AppColors.statusCompleted),
              _pill('Reserved', '${f.reservedMeter}m', AppColors.statusProductionBg, AppColors.statusProduction),
              _pill('Used', '${f.usedMeter}m', AppColors.grey100, AppColors.grey500),
            ]),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: f.meter > 0 ? f.availableMeter / f.meter : 0,
                backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5),
          ])),
        )),
        const SizedBox(height: 20),
        SectionHeader(title: 'Yarn Purchases', titleTa: 'நூல் கொள்முதல்'),
        ...prod.yarns.map((y) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: AppCard(child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${y.supplierName} · ${y.yarnNumber}', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('${y.quantity} · ₹${y.rate}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ])),
            Text('₹${y.totalCost.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ])),
        )),
      ]),
    );
  }
  Widget _pill(String l, String v, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(v, style: TextStyle(fontWeight: FontWeight.w700, color: fg, fontSize: 12)),
      Text(l, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
    ]),
  );
}

/// Worker Report
class WorkerReportScreen extends StatelessWidget {
  const WorkerReportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Worker Report / தொழிலாளர் அறிக்கை')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SectionHeader(title: 'All Workers', titleTa: 'அனைத்து தொழிலாளர்கள்'),
        ...prod.workers.map((w) {
          final logs = prod.stitchingLogs.where((l) => l.workerId == w.id).toList();
          final total = logs.fold(0, (s, l) => s + l.outQty);
          final earned = w.salaryType == 'piece_rate' ? total * w.pieceRate : w.monthlySalary;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 22, backgroundColor: AppColors.grey900,
                    child: Text(w.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  Text(AppConstants.stitchingProcessNames[w.assignedProcess] ?? w.assignedProcess,
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('$total pcs', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  Text('₹${earned.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w700)),
                ]),
              ]),
            ])),
          );
        }),
      ]),
    );
  }
}

/// Costing Report
class CostingReportScreen extends StatelessWidget {
  const CostingReportScreen({super.key});
  @override
  Widget build(BuildContext context) => const ProfitReportScreen(); // reuse
}
