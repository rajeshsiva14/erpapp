import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';

/// Full log list for all stitching entries
class StitchingLogScreen extends StatelessWidget {
  const StitchingLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();
    final logs = prod.stitchingLogs.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Stitching Logs', 'தையல் பதிவுகள்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      ),
      body: logs.isEmpty
          ? EmptyState(message: 'No stitching logs', messageTa: 'தையல் பதிவு இல்லை', icon: Icons.list_alt_rounded)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final l = logs[i];
                return AppCard(
                  child: Row(children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Text(l.workerName.isNotEmpty ? l.workerName[0] : '?',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.workerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      Text('${AppConstants.stitchingProcessNames[l.processName] ?? l.processName}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      Text('Bundle: ${l.bundleNo} · ${l.date.day}/${l.date.month}/${l.date.year}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ])),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Row(children: [
                        const Icon(Icons.input_rounded, size: 12, color: AppColors.textMuted),
                        const SizedBox(width: 3),
                        Text('${l.inQty}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        const SizedBox(width: 8),
                        const Icon(Icons.output_rounded, size: 12, color: AppColors.statusCompleted),
                        const SizedBox(width: 3),
                        Text('${l.outQty}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.statusCompleted)),
                      ]),
                      if (l.wastage > 0)
                        Text('↓${l.wastage} waste', style: const TextStyle(fontSize: 11, color: AppColors.statusError)),
                      if (l.timeTakenMinutes > 0)
                        Text('${l.timeTakenMinutes}min', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                    ]),
                  ]),
                );
              },
            ),
    );
  }
}

/// Worker Detail Screen
class WorkerDetailScreen extends StatelessWidget {
  final String workerId;
  const WorkerDetailScreen({super.key, required this.workerId});

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final worker = prod.getWorker(workerId);

    if (worker == null) return const Scaffold(body: Center(child: Text('Worker not found')));

    final logs = prod.stitchingLogs.where((l) => l.workerId == workerId).toList();
    final totalPieces = logs.fold(0, (s, l) => s + l.outQty);
    final totalWastage = logs.fold(0, (s, l) => s + l.wastage);
    final earnedAmount = worker.salaryType == 'piece_rate'
        ? totalPieces * worker.pieceRate
        : worker.monthlySalary;

    final processName = AppConstants.stitchingProcessNames[worker.assignedProcess] ?? worker.assignedProcess;
    final processNameTa = AppConstants.stitchingProcessNamesTamil[worker.assignedProcess] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(worker.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => Navigator.pop(context))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile header
          GradientCard(
            gradient: AppColors.gradientBlack,
            child: Row(children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                child: Text(worker.name[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(worker.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                if (worker.phone != null) Text(worker.phone!, style: const TextStyle(fontSize: 13, color: Colors.white60)),
                const SizedBox(height: 6),
                Row(children: [
                  Text(processName, style: const TextStyle(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 6),
                  Text('/ $processNameTa', style: TextStyle(fontSize: 10, color: Colors.white.withValues(alpha: 0.4))),
                ]),
              ])),
            ]),
          ),

          const SizedBox(height: 20),

          // Stats
          SectionHeader(title: 'Performance', titleTa: 'திறன் அளவீடு'),
          Row(children: [
            Expanded(child: _statCard('Total Output', '$totalPieces pcs', AppColors.statusCompleted)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('Wastage', '$totalWastage pcs', AppColors.statusError)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _statCard('Total Logs', '${logs.length}', AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(child: _statCard('Estimated Earnings', '₹${earnedAmount.toStringAsFixed(0)}', AppColors.accent)),
          ]),

          const SizedBox(height: 20),

          // Salary info
          SectionHeader(title: 'Salary Info', titleTa: 'சம்பள தகவல்'),
          AppCard(
            child: Column(children: [
              _row('Salary Type', worker.salaryType == 'piece_rate' ? 'Piece Rate / பீஸ் விலை' : 'Monthly / மாதாந்திர'),
              const Divider(height: 16),
              if (worker.salaryType == 'piece_rate')
                _row('Rate Per Piece', '₹${worker.pieceRate}')
              else
                _row('Monthly Salary', '₹${worker.monthlySalary}'),
              const Divider(height: 16),
              _row('Total Pieces Done', '$totalPieces'),
              const Divider(height: 16),
              _row('Estimated Earnings', '₹${earnedAmount.toStringAsFixed(0)}', highlight: true),
            ]),
          ),

          const SizedBox(height: 20),

          // Recent logs
          SectionHeader(title: 'Recent Logs', titleTa: 'சமீபத்திய பதிவுகள்'),
          logs.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(16), child: Text('No logs yet', style: TextStyle(color: AppColors.textMuted))))
              : Column(
                  children: logs.reversed.take(10).map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(AppConstants.stitchingProcessNames[l.processName] ?? l.processName,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                          Text('${l.date.day}/${l.date.month} · Bundle: ${l.bundleNo}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ])),
                        Text('${l.outQty} pcs', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.statusCompleted)),
                      ]),
                    ),
                  )).toList(),
                ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color)),
    ]),
  );

  Widget _row(String label, String value, {bool highlight = false}) => Row(children: [
    Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
    Text(value, style: TextStyle(fontSize: 13, fontWeight: highlight ? FontWeight.w900 : FontWeight.w700,
        color: highlight ? AppColors.accent : AppColors.textPrimary)),
  ]);
}
