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
import '../../widgets/charts/charts.dart';

/// Stitching Dashboard — process overview + today's activity
class StitchingDashboardScreen extends StatelessWidget {
  const StitchingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    final wip = prod.wipByStage;
    final totalWip = wip.values.fold(0, (s, v) => s + v);
    final processOutput = <String, int>{};
    for (final l in prod.stitchingLogs) {
      processOutput[l.processName] = (processOutput[l.processName] ?? 0) + l.outQty;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Stitching', 'தையல்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/stitching'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header stats
          Row(children: [
            Expanded(child: _stat('Bundles Active', '${prod.bundles.length}', Icons.card_travel_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _stat('WIP Pieces', '$totalWip', Icons.precision_manufacturing_rounded)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _stat('Workers', '${prod.workers.length}', Icons.badge_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _stat('Total Logs', '${prod.stitchingLogs.length}', Icons.assignment_turned_in_rounded)),
          ]),

          const SizedBox(height: 20),

          // Process chart
          if (processOutput.isNotEmpty) ...[
            SectionHeader(title: 'Process Output', titleTa: 'செயல்முறை விளைச்சல்'),
            AppCard(
              child: ProductionChart(data: processOutput, title: 'Output by Process', titleTa: 'செயல்முறை வாரியான விளைச்சல்'),
            ),
            const SizedBox(height: 20),
          ],

          // WIP Pipeline
          SectionHeader(title: 'WIP Pipeline', titleTa: 'நடப்பு தையல் நிலை'),
          AppCard(
            child: Column(
              children: AppConstants.stitchingProcesses.map((proc) {
                final qty = wip[proc] ?? 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Container(width: 4, height: 32,
                        decoration: BoxDecoration(color: qty > 0 ? AppColors.primary : AppColors.grey200, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(AppConstants.stitchingProcessNames[proc] ?? proc,
                          style: TextStyle(fontSize: 12, fontWeight: qty > 0 ? FontWeight.w700 : FontWeight.w400,
                              color: qty > 0 ? AppColors.textPrimary : AppColors.textMuted)),
                      Text(AppConstants.stitchingProcessNamesTamil[proc] ?? '',
                          style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                    ])),
                    if (qty > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(8)),
                        child: Text('$qty pcs', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                      )
                    else
                      const Text('—', style: TextStyle(fontSize: 12, color: AppColors.grey300)),
                  ]),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Bundles needing attention
          SectionHeader(title: "Active Bundles", titleTa: 'செயல் மூட்டைகள்',
            trailing: TextButton(
              onPressed: () => Navigator.pushNamed(context, '/stitching/logs'),
              child: const Text('Log Process'),
            )),
          prod.bundles.isEmpty
              ? EmptyState(message: 'No bundles yet — create cutting first', messageTa: 'முதலில் வெட்டல் செய்யுங்கள்', icon: Icons.card_travel_rounded)
              : Column(
                  children: prod.bundles.take(5).map((b) {
                    final stageIdx = AppConstants.stitchingProcesses.indexOf(b.currentStage);
                    final pct = (stageIdx + 1) / AppConstants.stitchingProcesses.length;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        onTap: () => Navigator.pushNamed(context, '/stitching/logs'),
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                            child: Text(b.size, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(b.bundleNo, style: const TextStyle(fontWeight: FontWeight.w700)),
                            Text('${AppConstants.stitchingProcessNames[b.currentStage] ?? b.currentStage} · ${b.quantity} pcs',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            ClipRRect(borderRadius: BorderRadius.circular(3),
                                child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 4)),
                          ])),
                          const SizedBox(width: 8),
                          Text('${(pct * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                        ]),
                      ),
                    );
                  }).toList(),
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/stitching/logs'),
        icon: const Icon(Icons.add_rounded),
        label: Text(loc.t('Log Process', 'செயல் பதிவு')),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.cardBorder)),
    child: Row(children: [
      Icon(icon, size: 22, color: AppColors.grey600),
      const SizedBox(width: 10),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      ]),
    ]),
  );
}
