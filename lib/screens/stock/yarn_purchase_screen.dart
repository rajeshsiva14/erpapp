import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/stock_provider.dart';
import '../../models/yarn_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class YarnPurchaseScreen extends StatelessWidget {
  const YarnPurchaseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final stock = context.watch<StockProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t('Yarn Purchase', 'நூல் கொள்முதல்'),
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showMultiForm(context),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/stock/yarn'),
      body: stock.yarns.isEmpty
          ? EmptyState(
              message: 'No yarn purchases',
              messageTa: 'நூல் கொள்முதல் இல்லை',
              icon: Icons.circle_outlined,
              onAction: () => _showMultiForm(context),
              actionLabel: 'Add Yarn Purchase',
            )
          : Column(
              children: [
                // Summary
                Container(
                  color: AppColors.grey50,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      _summary(
                        context,
                        'Total Cost',
                        '₹${stock.yarns.fold(0.0, (s, y) => s + y.totalCost).toStringAsFixed(0)}',
                      ),
                      const SizedBox(width: 24),
                      _summary(
                        context,
                        'Total Count',
                        '${stock.yarns.fold(0.0, (s, y) => s + y.quantity).toStringAsFixed(1)}',
                      ),
                      const SizedBox(width: 24),
                      _summary(context, 'Entries', '${stock.yarns.length}'),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: stock.yarns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final y = stock.yarns[i];
                      return AppCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.grey100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.circle_outlined,
                                size: 24,
                                color: AppColors.grey900,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    y.supplierName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${y.yarnName.isNotEmpty ? '${y.yarnName} · ' : ''}${y.color} · ${y.yarnNumber}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '${y.quantity} (Count) @ ₹${y.rate}/unit',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    '${y.createdAt.day}/${y.createdAt.month}/${y.createdAt.year}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${y.totalCost.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const Text(
                                  'total cost',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showMultiForm(context),
        icon: const Icon(Icons.add),
        label: Text(loc.t('Bulk Add', 'மொத்தமாக சேர்')),
      ),
    );
  }

  Widget _summary(BuildContext ctx, String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
      Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
      ),
    ],
  );

  void _showMultiForm(BuildContext context) {
    final uuid = const Uuid();
    final suppCtrl = TextEditingController();
    final List<_YarnFormItem> items = [_YarnFormItem()];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx1) => StatefulBuilder(
        builder: (ctx2, ss) {
          double total = 0;
          for (var item in items) {
            final q = double.tryParse(item.quantity.text) ?? 0;
            final r = double.tryParse(item.rate.text) ?? 0;
            total += (q * r);
          }

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx1).viewInsets.bottom + 16,
              left: 16,
              right: 16,
              top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Yarn Entry / நூல் கொள்முதல்',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx1),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: suppCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Supplier Name / சப்ளையர் பெயர்',
                  ),
                ),
                const SizedBox(height: 16),

                // Item List
                Flexible(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx1).size.height * 0.4,
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      itemBuilder: (c, idx) {
                        final itm = items[idx];
                        return Column(
                          children: [
                            TextField(
                              controller: itm.name,
                              decoration: const InputDecoration(
                                labelText: 'Yarn Name / நூல் பெயர்',
                                hintText: 'Cotton, Polyester',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: itm.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Yarn No (Count spec)',
                                      hintText: '40s',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: itm.color,
                                    decoration: const InputDecoration(
                                      labelText: 'Yarn Color / நிறம்',
                                    ),
                                  ),
                                ),
                                if (items.length > 1)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      color: AppColors.statusError,
                                    ),
                                    onPressed: () =>
                                        ss(() => items.removeAt(idx)),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: itm.quantity,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Count (Quantity)',
                                      suffixText: 'qty',
                                    ),
                                    onChanged: (_) => ss(() {}),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextField(
                                    controller: itm.rate,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Rate',
                                      prefixText: '₹',
                                    ),
                                    onChanged: (_) => ss(() {}),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => ss(() => items.add(_YarnFormItem())),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Add Another Yarn Type'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                  ),
                ),

                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Purchase:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '₹${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    if (suppCtrl.text.isEmpty) return;
                    final List<YarnModel> toAdd = [];
                    for (var itm in items) {
                      if (itm.quantity.text.isEmpty || itm.rate.text.isEmpty)
                        continue;
                      toAdd.add(
                        YarnModel(
                          id: uuid.v4(),
                          supplierName: suppCtrl.text,
                          yarnName: itm.name.text,
                          yarnNumber: itm.number.text.isEmpty
                              ? '40s'
                              : itm.number.text,
                          color: itm.color.text,
                          quantity: double.tryParse(itm.quantity.text) ?? 0,
                          rate: double.tryParse(itm.rate.text) ?? 0,
                          createdAt: DateTime.now(),
                        ),
                      );
                    }
                    if (toAdd.isNotEmpty) {
                      context.read<StockProvider>().addYarns(toAdd);
                      Navigator.pop(ctx1);
                      ScaffoldMessenger.of(ctx1).showSnackBar(
                        SnackBar(
                          content: Text('${toAdd.length} yarn items added!'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Total Purchase'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _YarnFormItem {
  final name = TextEditingController();
  final number = TextEditingController(text: '40s');
  final color = TextEditingController();
  final quantity = TextEditingController();
  final rate = TextEditingController();
}
