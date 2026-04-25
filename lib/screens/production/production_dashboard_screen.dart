import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

/// Full daily production dashboard with per-worker & per-process stats
class ProductionDashboardScreen extends StatelessWidget {
  const ProductionDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();
    final orders = context.watch<OrderProvider>().orders;

    final todayLogs = prod.stitchingLogs.where((l) {
      final now = DateTime.now();
      return l.date.year == now.year && l.date.month == now.month && l.date.day == now.day;
    }).toList();

    final todayOutput = todayLogs.fold(0, (s, l) => s + l.outQty);
    final todayWastage = todayLogs.fold(0, (s, l) => s + l.wastage);

    // Worker-wise today
    final Map<String, int> workerToday = {};
    for (final l in todayLogs) {
      workerToday[l.workerName] = (workerToday[l.workerName] ?? 0) + l.outQty;
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(loc.t('Production', 'உற்பத்தி'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            Text(loc.t("Today's overview", 'இன்றைய நிலை'),
                style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ]),
          bottom: TabBar(tabs: [
            Tab(text: loc.t('Daily', 'தினசரி')),
            Tab(text: loc.t('Workers', 'தொழிலாளர்')),
            Tab(text: loc.t('Orders', 'ஆர்டர்')),
          ]),
        ),
        drawer: const AppDrawer(currentRoute: '/production'),
        body: TabBarView(children: [

          // Daily tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Today's KPIs
              Row(children: [
                Expanded(child: StatTile(label: "Today's Output", labelTa: 'இன்று விளைச்சல்', value: '$todayOutput', icon: Icons.factory_rounded, gradient: AppColors.gradientBlack)),
                const SizedBox(width: 12),
                Expanded(child: StatTile(label: 'Wastage', labelTa: 'கழிவு', value: '$todayWastage', icon: Icons.delete_outline_rounded, gradient: AppColors.gradientGrey)),
              ]),
              const SizedBox(height: 16),
              SectionHeader(title: "Today's Stitching Logs", titleTa: 'இன்றைய பதிவுகள்'),
              todayLogs.isEmpty
                  ? EmptyState(message: 'No logs today', messageTa: 'இன்று பதிவு இல்லை', icon: Icons.edit_note_rounded)
                  : Column(children: todayLogs.map((l) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        child: Row(children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                            child: Center(child: Text(l.workerName.isNotEmpty ? l.workerName[0] : '?',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(l.workerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            Text('${AppConstants.stitchingProcessNames[l.processName] ?? l.processName} · ${l.bundleNo}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          ])),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text('↑${l.outQty} pcs', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.statusCompleted)),
                            if (l.wastage > 0) Text('↓${l.wastage} waste', style: const TextStyle(fontSize: 11, color: AppColors.statusError)),
                          ]),
                        ]),
                      ),
                    )).toList()),
            ],
          ),

          // Workers tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionHeader(title: 'Worker Performance', titleTa: 'தொழிலாளர் திறன்'),
              ...prod.workers.map((w) {
                final allLogs = prod.stitchingLogs.where((l) => l.workerId == w.id).toList();
                final total = allLogs.fold(0, (s, l) => s + l.outQty);
                final today = workerToday[w.name] ?? 0;
                final processName = AppConstants.stitchingProcessNames[w.assignedProcess] ?? w.assignedProcess;
                final processNameTa = AppConstants.stitchingProcessNamesTamil[w.assignedProcess] ?? w.assignedProcess;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.grey900,
                          child: Text(w.name[0].toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                          Row(children: [
                            Text(processName, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(width: 4),
                            Text('/ $processNameTa', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                          ]),
                        ])),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('$total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                          const Text('total pcs', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        ]),
                      ]),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Row(children: [
                        _workerStat("Today's Output", '$today pcs', AppColors.statusCompleted),
                        _workerStat('Salary Type', w.salaryType == 'piece_rate' ? 'Piece Rate' : 'Monthly', AppColors.textSecondary),
                        _workerStat('Est. Earnings', w.salaryType == 'piece_rate'
                            ? '₹${(total * w.pieceRate).toStringAsFixed(0)}'
                            : '₹${w.monthlySalary.toStringAsFixed(0)}', AppColors.textPrimary),
                      ]),
                    ]),
                  ),
                );
              }),
            ],
          ),

          // Orders tab
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionHeader(title: 'Order Progress', titleTa: 'ஆர்டர் முன்னேற்றம்'),
              ...orders.map((o) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o.orderNo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        Text(o.buyerName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ])),
                      StatusBadge(status: o.status),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      _orderMetric('Total', '${o.totalQty}'),
                      _orderMetric('Done', '${o.completedQty}', color: AppColors.statusCompleted),
                      _orderMetric('Pending', '${o.pendingQty}', color: o.pendingQty > 0 ? AppColors.statusProduction : AppColors.statusCompleted),
                      _orderMetric('Bundles', '${prod.getBundlesForOrder(o.id).length}'),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: o.totalQty > 0 ? o.completedQty / o.totalQty : 0,
                        backgroundColor: AppColors.grey100,
                        color: AppColors.primary,
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('${o.totalQty > 0 ? ((o.completedQty / o.totalQty) * 100).toStringAsFixed(0) : 0}% complete',
                        style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  ]),
                ),
              )),
            ],
          ),
        ]),
      ),
    );
  }

  Widget _workerStat(String label, String value, Color color) => Expanded(
    child: Column(children: [
      Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), textAlign: TextAlign.center),
    ]),
  );

  Widget _orderMetric(String label, String value, {Color? color}) => Expanded(
    child: Column(children: [
      Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color ?? AppColors.textPrimary)),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
    ]),
  );
}
