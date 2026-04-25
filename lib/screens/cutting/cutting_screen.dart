import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/cutting_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class CuttingScreen extends StatelessWidget {
  const CuttingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Cutting', 'வெட்டுதல்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: () => _showCuttingForm(context)),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/cutting'),
      body: prod.cuttings.isEmpty
          ? EmptyState(message: 'No cutting records', messageTa: 'வெட்டல் இல்லை', icon: Icons.content_cut_rounded,
              onAction: () => _showCuttingForm(context), actionLabel: 'Add Cutting')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.cuttings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final c = prod.cuttings[i];
                return AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.orderNo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        Text('Master: ${c.cuttingMaster} · ${c.date.day}/${c.date.month}/${c.date.year}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ])),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(10)),
                        child: Text('${c.totalPieces} pcs', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                        onPressed: () async {
                          final confirmed = await DeleteConfirmDialog.show(
                            context,
                            title: 'Delete Cutting Record?',
                            titleTa: 'இந்த வெட்டல் பதிவை நீக்கவா?',
                          );
                          if (confirmed && context.mounted) {
                            context.read<ProductionProvider>().deleteCutting(c.id);
                          }
                        },
                      ),
                    ]),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(children: [
                      _info('Fabric', '${c.fabricMeter}m'),
                      _info('Ratio', '${c.markerRatio}'),
                      _info('Bundles', '${c.bundleCount}'),
                      _info('Loss', '${c.lossPercent}%'),
                    ]),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCuttingForm(context),
        icon: const Icon(Icons.content_cut_rounded),
        label: Text(loc.t('New Cutting', 'புதிய வெட்டல்')),
      ),
    );
  }

  Widget _info(String label, String value) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
    ]),
  );

  void _showCuttingForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _CuttingFormSheet(),
    );
  }
}

class _CuttingFormSheet extends StatefulWidget {
  const _CuttingFormSheet();
  @override
  State<_CuttingFormSheet> createState() => _CuttingFormSheetState();
}

class _CuttingFormSheetState extends State<_CuttingFormSheet> {
  final _uuid = const Uuid();
  String? _orderId;
  final _fabricCtrl = TextEditingController();
  final _markerCtrl = TextEditingController(text: '1.5');
  final _masterCtrl = TextEditingController();
  final _lossCtrl = TextEditingController(text: '3');
  final _bundleSizeCtrl = TextEditingController(text: '25');

  int get totalPieces {
    final fabric = double.tryParse(_fabricCtrl.text) ?? 0;
    final ratio = double.tryParse(_markerCtrl.text) ?? 1;
    return (fabric / ratio).floor();
  }

  int get bundleCount {
    final size = int.tryParse(_bundleSizeCtrl.text) ?? 25;
    return size > 0 ? (totalPieces / size).ceil() : 0;
  }

  void _save() {
    if (_orderId == null || _masterCtrl.text.isEmpty) return;
    final orders = context.read<OrderProvider>().orders;
    final orderNo = orders.firstWhere((o) => o.id == _orderId!).orderNo;
    final prod = context.read<ProductionProvider>();
    prod.addCutting(CuttingModel(
      id: _uuid.v4(),
      orderId: _orderId!,
      orderNo: orderNo,
      fabricMeter: double.tryParse(_fabricCtrl.text) ?? 0,
      markerRatio: double.tryParse(_markerCtrl.text) ?? 1,
      totalPieces: totalPieces,
      bundleCount: bundleCount,
      bundleSize: int.tryParse(_bundleSizeCtrl.text) ?? 25,
      cuttingMaster: _masterCtrl.text,
      lossPercent: double.tryParse(_lossCtrl.text) ?? 0,
      date: DateTime.now(),
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$bundleCount bundles created!')));
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('New Cutting / புதிய வெட்டல்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _orderId,
            decoration: const InputDecoration(labelText: 'Select Order'),
            items: orders.map((o) => DropdownMenuItem(value: o.id, child: Text('${o.orderNo} – ${o.buyerName}'))).toList(),
            onChanged: (v) => setState(() => _orderId = v),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _fabricCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Fabric (m)'), onChanged: (_) => setState(() {}))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _markerCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Marker Ratio'), onChanged: (_) => setState(() {}))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: _bundleSizeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bundle Size (pcs)'), onChanged: (_) => setState(() {}))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _lossCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Loss %'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _masterCtrl, decoration: const InputDecoration(labelText: 'Cutting Master'))),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.grey200)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Total Pieces / மொத்த பீஸ்:', style: Theme.of(context).textTheme.labelLarge),
                Text('Bundles / மூட்டைகள்:', style: Theme.of(context).textTheme.labelLarge),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('$totalPieces', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                Text('$bundleCount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.content_cut_rounded),
            label: const Text('Create Cutting & Bundles'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
