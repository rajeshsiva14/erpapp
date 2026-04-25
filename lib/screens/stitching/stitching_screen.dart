import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../models/stitching_log_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class StitchingScreen extends StatelessWidget {
  const StitchingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();
    final bundles = prod.bundles;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Stitching', 'தையல்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/stitching'),
      body: bundles.isEmpty
          ? EmptyState(message: 'No bundles for stitching', messageTa: 'மூட்டைகள் இல்லை', icon: Icons.precision_manufacturing_rounded)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: bundles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final b = bundles[i];
                final stageIdx = AppConstants.stitchingProcesses.indexOf(b.currentStage);
                final stagePct = AppConstants.stitchingProcesses.isEmpty ? 0.0 : (stageIdx + 1) / AppConstants.stitchingProcesses.length;
                return AppCard(
                  onTap: () => _showLogEntry(context, b.id, b.bundleNo),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                        child: Text(b.bundleNo, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                      const SizedBox(width: 10),
                      Text('Size: ${b.size} · ${b.quantity} pcs', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text('${(stagePct * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    ]),
                    const SizedBox(height: 10),
                    // Process timeline
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.stitchingProcesses.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 4),
                        itemBuilder: (_, idx) {
                          final proc = AppConstants.stitchingProcesses[idx];
                          final isDone = idx < stageIdx;
                          final isCurrent = idx == stageIdx;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            decoration: BoxDecoration(
                              color: isDone ? AppColors.grey900 : isCurrent ? AppColors.accent : AppColors.grey100,
                              borderRadius: BorderRadius.circular(8),
                              border: isCurrent ? Border.all(color: AppColors.accent, width: 1.5) : null,
                            ),
                            child: Text(
                              AppConstants.stitchingProcessNames[proc]?.split(' ').first ?? proc,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                                color: isDone || isCurrent ? Colors.white : AppColors.textMuted,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        'Current: ${AppConstants.stitchingProcessNames[b.currentStage] ?? b.currentStage}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                      ),
                      const SizedBox(width: 6),
                      Text('/ ${AppConstants.stitchingProcessNamesTamil[b.currentStage] ?? ""}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: stagePct, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _showLogEntry(context, b.id, b.bundleNo),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Log Process', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), minimumSize: Size.zero),
                        ),
                      ],
                    ),
                  ]),
                );
              },
            ),
    );
  }

  void _showLogEntry(BuildContext context, String bundleId, String bundleNo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => _StitchingLogSheet(bundleId: bundleId, bundleNo: bundleNo),
    );
  }
}

class _StitchingLogSheet extends StatefulWidget {
  final String bundleId;
  final String bundleNo;
  const _StitchingLogSheet({required this.bundleId, required this.bundleNo});

  @override
  State<_StitchingLogSheet> createState() => _StitchingLogSheetState();
}

class _StitchingLogSheetState extends State<_StitchingLogSheet> {
  final _uuid = const Uuid();
  String? _selectedProcess;
  String? _selectedWorkerId;
  final _inQtyCtrl = TextEditingController();
  final _outQtyCtrl = TextEditingController();
  final _wastageCtrl = TextEditingController(text: '0');
  final _timeCtrl = TextEditingController();

  void _save() {
    final prod = context.read<ProductionProvider>();
    if (_selectedProcess == null || _selectedWorkerId == null) return;
    final worker = prod.getWorker(_selectedWorkerId!);
    prod.addStitchingLog(StitchingLogModel(
      id: _uuid.v4(),
      bundleId: widget.bundleId,
      bundleNo: widget.bundleNo,
      processName: _selectedProcess!,
      workerId: _selectedWorkerId!,
      workerName: worker?.name ?? '',
      inQty: int.tryParse(_inQtyCtrl.text) ?? 0,
      outQty: int.tryParse(_outQtyCtrl.text) ?? 0,
      wastage: int.tryParse(_wastageCtrl.text) ?? 0,
      timeTakenMinutes: int.tryParse(_timeCtrl.text) ?? 0,
      date: DateTime.now(),
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stitching log added!')));
  }

  @override
  Widget build(BuildContext context) {
    final prod = context.watch<ProductionProvider>();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(8)),
              child: Text(widget.bundleNo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 10),
            const Text('Log Process / செயல்முறை பதிவு', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedProcess,
            decoration: const InputDecoration(labelText: 'Process / செயல்முறை'),
            items: AppConstants.stitchingProcesses.map((p) => DropdownMenuItem(
              value: p,
              child: Text('${AppConstants.stitchingProcessNames[p]} / ${AppConstants.stitchingProcessNamesTamil[p]}'),
            )).toList(),
            onChanged: (v) => setState(() => _selectedProcess = v),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedWorkerId,
            decoration: const InputDecoration(labelText: 'Worker / தொழிலாளி'),
            items: prod.workers.map((w) => DropdownMenuItem(value: w.id, child: Text(w.name))).toList(),
            onChanged: (v) => setState(() => _selectedWorkerId = v),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _inQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'In Qty / உள் அளவு'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _outQtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Out Qty / வெளி அளவு'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _wastageCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Wastage / கழிவு'))),
          ]),
          const SizedBox(height: 10),
          TextField(controller: _timeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Time (mins) / நேரம் (நிமிடம்)', prefixIcon: Icon(Icons.timer_outlined, size: 18))),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save Log / பதிவு சேமி'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
        ],
      ),
    );
  }
}
