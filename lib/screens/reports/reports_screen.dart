import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>(); // ignore: unused_local_variable

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.t('Reports', 'அறிக்கைகள்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: loc.t('Production', 'உற்பத்தி')),
              Tab(text: loc.t('Orders', 'ஆர்டர்')),
              Tab(text: loc.t('Stock', 'கையிருப்பு')),
              Tab(text: loc.t('Costing', 'செலவு')),
              Tab(text: loc.t('WIP', 'நடப்பு')),
            ],
          ),
        ),
        drawer: const AppDrawer(currentRoute: '/reports'),
        body: const TabBarView(
          children: [
            _ProductionReport(),
            _OrderReport(),
            _StockReport(),
            _CostingReport(),
            _WipReport(),
          ],
        ),
      ),
    );
  }
}

// ─── Production Report ────────────────────────────────────────────────────────
class _ProductionReport extends StatelessWidget {
  const _ProductionReport();

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final logs = prod.stitchingLogs;

    // Group by process
    final Map<String, int> byProcess = {};
    final Map<String, int> byWorker = {};
    for (final l in logs) {
      byProcess[l.processName] = (byProcess[l.processName] ?? 0) + l.outQty;
      byWorker[l.workerName] = (byWorker[l.workerName] ?? 0) + l.outQty;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(title: 'Process-wise Output', titleTa: 'செயல்முறை வாரியான விளைச்சல்'),
        byProcess.isEmpty
            ? _noData()
            : Column(
                children: byProcess.entries.map((e) {
                  final max = byProcess.values.reduce((a, b) => a > b ? a : b);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(AppConstants.stitchingProcessNames[e.key] ?? e.key, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            Text(AppConstants.stitchingProcessNamesTamil[e.key] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ])),
                          Text('${e.value} pcs', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        ]),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: max > 0 ? e.value / max : 0, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 6),
                        ),
                      ]),
                    ),
                  );
                }).toList(),
              ),

        const SizedBox(height: 20),
        SectionHeader(title: 'Worker-wise Output', titleTa: 'தொழிலாளர் வாரியான விளைச்சல்'),
        byWorker.isEmpty
            ? _noData()
            : () {
                final sorted = byWorker.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
                final max = sorted.isEmpty ? 1 : sorted.first.value;
                return Column(
                  children: sorted.asMap().entries.map((ent) {
                    final i = ent.key;
                    final e = ent.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        child: Row(children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: i == 0 ? AppColors.accentLight : AppColors.grey100,
                            child: Text(e.key[0], style: TextStyle(fontWeight: FontWeight.w900, color: i == 0 ? Colors.white : AppColors.grey700, fontSize: 14)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: max > 0 ? e.value / max : 0, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5)),
                          ])),
                          const SizedBox(width: 12),
                          Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        ]),
                      ),
                    );
                  }).toList(),
                );
              }(),
      ],
    );
  }

  Widget _noData() => const Padding(padding: EdgeInsets.all(20), child: Center(child: Text('No production data yet', style: TextStyle(color: AppColors.textMuted))));
}

// ─── Order Report ─────────────────────────────────────────────────────────────
class _OrderReport extends StatelessWidget {
  const _OrderReport();

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final totalQty = orders.fold(0, (s, o) => s + o.totalQty);
    final completedQty = orders.fold(0, (s, o) => s + o.completedQty);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GradientCard(
          gradient: AppColors.gradientBlack,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Order Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            const Text('ஆர்டர் சுருக்கம்', style: TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _whiteMetric('Total Orders', '${orders.length}'),
              _whiteMetric('Total Qty', '$totalQty'),
              _whiteMetric('Completed', '$completedQty'),
              _whiteMetric('Pending', '${totalQty - completedQty}'),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: 'Order Details', titleTa: 'ஆர்டர் விவரங்கள்'),
        ...orders.map((o) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(o.orderNo, style: const TextStyle(fontWeight: FontWeight.w800))),
                StatusBadge(status: o.status),
              ]),
              Text(o.buyerName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 8),
              Row(children: [
                _metric('Total', '${o.totalQty}'),
                _metric('Done', '${o.completedQty}'),
                _metric('Pending', '${o.pendingQty}'),
                _metric('Delivery', '${o.deliveryDate.day}/${o.deliveryDate.month}'),
              ]),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: o.totalQty > 0 ? o.completedQty / o.totalQty : 0,
                backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 4,
              ),
            ]),
          ),
        )),
      ],
    );
  }

  Widget _whiteMetric(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
    Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
  ]);

  Widget _metric(String l, String v) => Expanded(child: Column(children: [
    Text(v, style: const TextStyle(fontWeight: FontWeight.w800)),
    Text(l, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
  ]));
}

// ─── Stock Report ─────────────────────────────────────────────────────────────
class _StockReport extends StatelessWidget {
  const _StockReport();

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionHeader(title: 'Fabric Stock Report', titleTa: 'துணி கையிருப்பு அறிக்கை'),
        ...prod.fabrics.map((f) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(f.fabricType, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('Roll: ${f.rollNo}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _fabricMetric('Total', '${f.meter}m', AppColors.grey900),
                _fabricMetric('Available', '${f.availableMeter}m', AppColors.statusCompleted),
                _fabricMetric('Reserved', '${f.reservedMeter}m', AppColors.statusProduction),
                _fabricMetric('Used', '${f.usedMeter}m', AppColors.grey500),
              ]),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: f.meter > 0 ? f.availableMeter / f.meter : 0,
                backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5,
              ),
            ]),
          ),
        )),
        const SizedBox(height: 16),
        SectionHeader(title: 'Yarn Purchases', titleTa: 'நூல் கொள்முதல்'),
        ...prod.yarns.map((y) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: AppCard(
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${y.supplierName} · ${y.yarnNumber}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('${y.quantity} · ₹${y.rate}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ])),
              Text('₹${y.totalCost.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ]),
          ),
        )),
      ],
    );
  }

  Widget _fabricMetric(String l, String v, Color c) => Column(children: [
    Text(v, style: TextStyle(fontWeight: FontWeight.w800, color: c)),
    Text(l, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
  ]);
}

// ─── Costing Report ───────────────────────────────────────────────────────────
class _CostingReport extends StatelessWidget {
  const _CostingReport();

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final orders = context.watch<OrderProvider>().orders;

    final materialCost = prod.yarns.fold(0.0, (s, y) => s + y.totalCost);
    final salaryCost = prod.salaries.fold(0.0, (s, sal) => s + sal.totalSalary);
    final expenseCost = prod.totalExpenses;
    final totalCost = materialCost + salaryCost + expenseCost;

    final totalSales = orders.fold(0.0, (s, o) => s + (o.saleAmount ?? 0));
    final profit = totalSales - totalCost;
    final totalPieces = orders.fold(0, (s, o) => s + o.completedQty);
    final costPerPiece = totalPieces > 0 ? totalCost / totalPieces : 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GradientCard(
          gradient: profit >= 0 ? AppColors.gradientGreen : AppColors.gradientRed,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(profit >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: Colors.white, size: 28),
              const SizedBox(width: 10),
              const Text('Profit & Loss', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            ]),
            const Text('லாப நஷ்ட கணக்கு', style: TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 12),
            Text(profit >= 0 ? 'PROFIT / லாபம்' : 'LOSS / நஷ்டம்', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70, letterSpacing: 1)),
            Text('₹${profit.abs().toStringAsFixed(0)}', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Column(children: [
            _costRow('Sales Amount / விற்பனை', '₹${totalSales.toStringAsFixed(0)}', AppColors.statusCompleted),
            const Divider(height: 20),
            _costRow('Material Cost / பொருள் செலவு', '₹${materialCost.toStringAsFixed(0)}', AppColors.statusError),
            const SizedBox(height: 8),
            _costRow('Salary Cost / சம்பள செலவு', '₹${salaryCost.toStringAsFixed(0)}', AppColors.statusError),
            const SizedBox(height: 8),
            _costRow('Other Expenses / மற்ற செலவு', '₹${expenseCost.toStringAsFixed(0)}', AppColors.statusError),
            const Divider(height: 20),
            _costRow('Total Cost / மொத்த செலவு', '₹${totalCost.toStringAsFixed(0)}', AppColors.grey900, bold: true),
            const SizedBox(height: 8),
            _costRow('Cost Per Piece / ஒரு பீஸ் செலவு', '₹${costPerPiece.toStringAsFixed(2)}', AppColors.grey900),
          ]),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: 'Expense Breakdown', titleTa: 'செலவு பிரிவு'),
        ...prod.expenses.fold<Map<String, double>>({}, (m, e) { m[e.type] = (m[e.type] ?? 0) + e.amount; return m; }).entries.map((e) =>
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppCard(
              child: Row(children: [
                Text(e.key.replaceAll('_', ' ').toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                const Spacer(),
                Text('₹${e.value.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
              ]),
            ),
          )
        ),
      ],
    );
  }

  Widget _costRow(String label, String value, Color color, {bool bold = false}) {
    return Row(children: [
      Expanded(child: Text(label, style: TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
      Text(value, style: TextStyle(fontSize: 14, fontWeight: bold ? FontWeight.w900 : FontWeight.w700, color: color)),
    ]);
  }
}

// ─── WIP Report ───────────────────────────────────────────────────────────────
class _WipReport extends StatelessWidget {
  const _WipReport();

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final wip = prod.wipByStage;
    final totalWip = wip.values.fold(0, (s, v) => s + v);

    final qcPending = prod.bundles.where((b) => b.currentStage == 'final_stitch').length;
    final cutting = prod.cuttings.fold(0, (s, c) => s + c.totalPieces);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GradientCard(
          gradient: AppColors.gradientBlack,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Work In Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
            const Text('நடப்பு பணி அறிக்கை', style: TextStyle(fontSize: 12, color: Colors.white60)),
            const SizedBox(height: 14),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _whiteMetric('Cutting', '$cutting pcs'),
              _whiteMetric('In Stitch', '$totalWip pcs'),
              _whiteMetric('QC Pending', '$qcPending bundles'),
            ]),
          ]),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: 'Stitching Pipeline', titleTa: 'தையல் நிலை'),
        ...AppConstants.stitchingProcesses.map((proc) {
          final qty = wip[proc] ?? 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              child: Row(children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: qty > 0 ? AppColors.primary : AppColors.grey200,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(AppConstants.stitchingProcessNames[proc] ?? proc, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: qty > 0 ? AppColors.textPrimary : AppColors.textMuted)),
                  Text(AppConstants.stitchingProcessNamesTamil[proc] ?? '', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                ])),
                if (qty > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                    child: Text('$qty pcs', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                  )
                else
                  const Text('—', style: TextStyle(color: AppColors.textMuted)),
              ]),
            ),
          );
        }),
      ],
    );
  }

  Widget _whiteMetric(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
    Text(label, style: const TextStyle(fontSize: 10, color: Colors.white60)),
  ]);
}
