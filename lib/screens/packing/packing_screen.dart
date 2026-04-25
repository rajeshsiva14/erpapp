import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/packing_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class PackingScreen extends StatelessWidget {
  const PackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Packing', 'பேக்கிங்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: () => _showPackingForm(context))],
      ),
      drawer: const AppDrawer(currentRoute: '/packing'),
      body: prod.packings.isEmpty
          ? EmptyState(message: 'No packing records', messageTa: 'பேக்கிங் இல்லை', icon: Icons.inventory_rounded)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.packings.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = prod.packings[i];
                return AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Icon(Icons.inventory_rounded, size: 18),
                      const SizedBox(width: 8),
                      Text('${p.date.day}/${p.date.month}/${p.date.year}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text('${p.cartonCount} cartons', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                        onPressed: () async {
                          final confirmed = await DeleteConfirmDialog.show(
                            context,
                            title: 'Delete Packing Record?',
                            titleTa: 'இந்த பேக்கிங் பதிவை நீக்கவா?',
                          );
                          if (confirmed && context.mounted) {
                            context.read<ProductionProvider>().deletePacking(p.id);
                          }
                        },
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                      _packMetric('Folded / மடித்தது', '${p.foldedQty}'),
                      _packMetric('Ironed / இஸ்திரி', '${p.ironedQty}'),
                      _packMetric('Packed / பேக்', '${p.packedQty}'),
                    ]),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPackingForm(context),
        icon: const Icon(Icons.inventory_rounded),
        label: Text(loc.t('Add Packing', 'பேக்கிங் சேர்')),
      ),
    );
  }

  Widget _packMetric(String label, String value) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
    Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted), textAlign: TextAlign.center),
  ]);

  void _showPackingForm(BuildContext context) {
    final _uuid = const Uuid();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        String? orderId;
        final foldCtrl = TextEditingController();
        final ironCtrl = TextEditingController();
        final packCtrl = TextEditingController();
        final cartonCtrl = TextEditingController();
        return StatefulBuilder(builder: (ctx2, ss) {
          final orders = ctx2.read<OrderProvider>().orders;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Packing Entry / பேக்கிங் பதிவு', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: orderId, decoration: const InputDecoration(labelText: 'Order'),
                items: orders.map((o) => DropdownMenuItem(value: o.id, child: Text('${o.orderNo} – ${o.buyerName}'))).toList(),
                onChanged: (v) => ss(() => orderId = v),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: foldCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Folded / மடித்தது'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: ironCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Ironed / இஸ்திரி'))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: packCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Packed / பேக்'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: cartonCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cartons / கார்ட்டன்'))),
              ]),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  if (orderId == null) return;
                  ctx.read<ProductionProvider>().addPacking(PackingModel(
                    id: _uuid.v4(), orderId: orderId!,
                    foldedQty: int.tryParse(foldCtrl.text) ?? 0,
                    ironedQty: int.tryParse(ironCtrl.text) ?? 0,
                    packedQty: int.tryParse(packCtrl.text) ?? 0,
                    cartonCount: int.tryParse(cartonCtrl.text) ?? 0,
                    date: DateTime.now(),
                  ));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Packing record saved!')));
                },
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save Packing'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              ),
            ]),
          );
        });
      },
    );
  }
}
