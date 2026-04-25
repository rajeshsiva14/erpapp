import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class BundleListScreen extends StatelessWidget {
  const BundleListScreen({super.key});

  static const _stages = [
    'patti_heat', 'batlock', 'singer_patti', 'atam_folding', 'cuff_placement',
    'cuff_attach', 'side_join', 'collar_attach', 'mel_tip', 'slit', 'final_stitch',
  ];

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Bundles', 'மூட்டைகள்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(20)),
              child: Text('${prod.bundles.length} bundles', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            )),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/bundles'),
      body: prod.bundles.isEmpty
          ? EmptyState(message: 'No bundles yet', messageTa: 'மூட்டைகள் இல்லை',
              icon: Icons.card_travel_rounded,
              onAction: () => Navigator.pushNamed(context, '/cutting'),
              actionLabel: 'Go to Cutting')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.bundles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final b = prod.bundles[i];
                final stageIdx = _stages.indexOf(b.currentStage);
                final pct = (stageIdx + 1) / _stages.length;

                return AppCard(
                  onTap: () => Navigator.pushNamed(context, '/bundles/detail', arguments: b.id),
                  child: Row(children: [
                    Container(
                      width: 54, height: 54,
                      decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(12)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(b.bundleNo, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                        Text(b.size, style: const TextStyle(fontSize: 11, color: Colors.white70)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Text(b.orderNo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                        const SizedBox(width: 6),
                        Text('· ${b.quantity} pcs', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5)),
                      const SizedBox(height: 4),
                      Row(children: [
                        Text(AppConstants.stitchingProcessNames[b.currentStage] ?? b.currentStage,
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        const SizedBox(width: 4),
                        Text('/ ${AppConstants.stitchingProcessNamesTamil[b.currentStage] ?? ""}',
                            style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                      ]),
                    ])),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${(pct * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const Text('done', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        const SizedBox(height: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                          onPressed: () async {
                            final confirmed = await DeleteConfirmDialog.show(
                              context,
                              title: 'Delete Bundle ${b.bundleNo}?',
                              titleTa: 'மூட்டை ${b.bundleNo} ஐ நீக்கவா?',
                            );
                            if (confirmed && context.mounted) {
                              context.read<ProductionProvider>().deleteBundle(b.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ]),
                );
              },
            ),
    );
  }
}

class BundleDetailScreen extends StatelessWidget {
  final String bundleId;
  const BundleDetailScreen({super.key, required this.bundleId});

  static const _stages = [
    'patti_heat', 'batlock', 'singer_patti', 'atam_folding', 'cuff_placement',
    'cuff_attach', 'side_join', 'collar_attach', 'mel_tip', 'slit', 'final_stitch',
  ];

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    final bundle = prod.bundles.where((b) => b.id == bundleId).firstOrNull;

    if (bundle == null) return const Scaffold(body: Center(child: Text('Bundle not found')));

    final logs = prod.stitchingLogs.where((l) => l.bundleId == bundleId).toList();
    final stageIdx = _stages.indexOf(bundle.currentStage);
    final pct = (stageIdx + 1) / _stages.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(bundle.bundleNo, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.pushNamed(context, '/stitching'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          GradientCard(
            gradient: AppColors.gradientBlack,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(bundle.bundleNo, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                  child: Text('Size: ${bundle.size}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 4),
              Text('Order: ${bundle.orderNo} · ${bundle.quantity} pieces',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13)),
              const SizedBox(height: 16),
              ClipRRect(borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(value: pct, backgroundColor: Colors.white.withValues(alpha: 0.2), color: Colors.white, minHeight: 8)),
              const SizedBox(height: 6),
              Text('${(pct * 100).toStringAsFixed(0)}% complete · Stage ${stageIdx + 1}/${_stages.length}',
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.7))),
            ]),
          ),

          const SizedBox(height: 20),

          // Stage timeline
          SectionHeader(title: 'Process Timeline', titleTa: 'செயல்முறை காலவரிசை'),
          AppCard(
            child: Column(
              children: _stages.asMap().entries.map((e) {
                final idx = e.key;
                final stage = e.value;
                final isDone = idx < stageIdx;
                final isCurrent = idx == stageIdx;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: isDone ? AppColors.grey900 : isCurrent ? AppColors.accent : AppColors.grey100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(isDone ? Icons.check : isCurrent ? Icons.play_arrow_rounded : Icons.circle_outlined,
                          size: 14, color: isDone || isCurrent ? Colors.white : AppColors.grey400),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(AppConstants.stitchingProcessNames[stage] ?? stage,
                          style: TextStyle(fontSize: 13, fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                              color: isDone ? AppColors.textSecondary : isCurrent ? AppColors.textPrimary : AppColors.textMuted)),
                      Text(AppConstants.stitchingProcessNamesTamil[stage] ?? '',
                          style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                    ])),
                    if (isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.accentMuted, borderRadius: BorderRadius.circular(6)),
                        child: const Text('CURRENT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AppColors.accent, letterSpacing: 0.5)),
                      ),
                  ]),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 20),

          // Stitching logs
          SectionHeader(title: 'Process Logs (${logs.length})', titleTa: 'செயல்முறை பதிவுகள்'),
          logs.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(16), child: Text('No logs yet', style: TextStyle(color: AppColors.textMuted))))
              : Column(
                  children: logs.map((l) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        CircleAvatar(radius: 18, backgroundColor: AppColors.grey100,
                            child: Text(l.workerName[0], style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
                        const SizedBox(width: 10),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l.workerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                          Text('${AppConstants.stitchingProcessNames[l.processName] ?? l.processName} · ${l.date.day}/${l.date.month}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ])),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Row(children: [
                            Text('↑${l.outQty}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.statusCompleted)),
                            const SizedBox(width: 4),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                              onPressed: () async {
                                final confirmed = await DeleteConfirmDialog.show(
                                  context,
                                  title: 'Delete Log?',
                                  titleTa: 'பதிவை நீக்கவா?',
                                );
                                if (confirmed && context.mounted) {
                                  context.read<ProductionProvider>().deleteStitchingLog(l.id);
                                }
                              },
                            ),
                          ]),
                          if (l.wastage > 0) Text('↓${l.wastage}', style: const TextStyle(fontSize: 11, color: AppColors.statusError)),
                        ]),
                      ]),
                    ),
                  )).toList(),
                ),
        ],
      ),
    );
  }
}
