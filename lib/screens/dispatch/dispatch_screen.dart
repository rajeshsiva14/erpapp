import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/dispatch_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class DispatchScreen extends StatelessWidget {
  const DispatchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Dispatch', 'அனுப்புதல்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: () => _showDispatchForm(context))],
      ),
      drawer: const AppDrawer(currentRoute: '/dispatch'),
      body: prod.dispatches.isEmpty
          ? EmptyState(message: 'No dispatch records', messageTa: 'அனுப்புதல் இல்லை', icon: Icons.local_shipping_outlined)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.dispatches.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final d = prod.dispatches[i];
                return AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text(d.orderNo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.statusDispatchedBg, borderRadius: BorderRadius.circular(8)),
                        child: Text('${d.dispatchQty} pcs', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.statusDispatched)),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                        onPressed: () async {
                          final confirmed = await DeleteConfirmDialog.show(
                            context,
                            title: 'Delete Dispatch Record?',
                            titleTa: 'இந்த அனுப்புதல் பதிவை நீக்கவா?',
                          );
                          if (confirmed && context.mounted) {
                            context.read<ProductionProvider>().deleteDispatch(d.id);
                          }
                        },
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text('Transport: ${d.transportName} · LR: ${d.lrNumber}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text('${d.date.day}/${d.date.month}/${d.date.year} · Balance: ${d.balanceQty} pcs', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDispatchForm(context),
        icon: const Icon(Icons.local_shipping_rounded),
        label: Text(loc.t('New Dispatch', 'அனுப்புதல்')),
      ),
    );
  }

  void _showDispatchForm(BuildContext context) {
    final _uuid = const Uuid();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        String? orderId;
        final dispatchCtrl = TextEditingController();
        final transportCtrl = TextEditingController();
        final lrCtrl = TextEditingController();
        return StatefulBuilder(builder: (ctx2, ss) {
          final orders = ctx2.read<OrderProvider>().orders;
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('New Dispatch / புதிய அனுப்புதல்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: orderId, decoration: const InputDecoration(labelText: 'Order'),
                items: orders.map((o) => DropdownMenuItem(value: o.id, child: Text('${o.orderNo} – ${o.buyerName}'))).toList(),
                onChanged: (v) => ss(() => orderId = v),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: TextField(controller: dispatchCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Dispatch Qty / அனுப்பு அளவு'))),
                const SizedBox(width: 10),
                Expanded(child: TextField(controller: transportCtrl, decoration: const InputDecoration(labelText: 'Transport / போக்குவரத்து'))),
              ]),
              const SizedBox(height: 10),
              TextField(controller: lrCtrl, decoration: const InputDecoration(labelText: 'LR Number', prefixIcon: Icon(Icons.receipt_outlined, size: 18))),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  if (orderId == null) return;
                  final order = ctx.read<OrderProvider>().getOrder(orderId!);
                  final dQty = int.tryParse(dispatchCtrl.text) ?? 0;
                  ctx.read<ProductionProvider>().addDispatch(DispatchModel(
                    id: _uuid.v4(), orderId: orderId!, orderNo: order?.orderNo ?? '',
                    dispatchQty: dQty, balanceQty: (order?.totalQty ?? 0) - dQty,
                    transportName: transportCtrl.text, lrNumber: lrCtrl.text, date: DateTime.now(),
                  ));
                  ctx.read<OrderProvider>().updateOrder(order!.copyWith(status: 'dispatched'));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Dispatched successfully!')));
                },
                icon: const Icon(Icons.local_shipping_rounded),
                label: const Text('Confirm Dispatch / அனுப்பு'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
              ),
            ]),
          );
        });
      },
    );
  }
}
