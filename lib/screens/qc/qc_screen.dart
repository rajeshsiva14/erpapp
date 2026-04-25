import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/qc_model.dart';
import '../../models/order_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';
import '../../services/pdf_service.dart';

class QcScreen extends StatelessWidget {
  const QcScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Quality Check', 'தர சோதனை'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/qc'),
      body: prod.qcItems.isEmpty
          ? EmptyState(message: 'No QC records', messageTa: 'தர சோதனை இல்லை', icon: Icons.verified_outlined)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.qcItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final q = prod.qcItems[i];
                return AppCard(
                  borderColor: q.passPercent < 90 ? AppColors.statusError.withOpacity(0.4) : null,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      StatusBadge(status: q.type),
                      const SizedBox(width: 10),
                      Text('${q.date.day}/${q.date.month}/${q.date.year}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      const Spacer(),
                       IconButton(
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 20, color: AppColors.accent),
                        onPressed: () => PdfService.generateQcReport(context, q),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                        onPressed: () async {
                          final confirmed = await DeleteConfirmDialog.show(
                            context,
                            title: 'Delete QC Record?',
                            titleTa: 'இந்த தர சோதனை பதிவை நீக்கவா?',
                          );
                          if (confirmed && context.mounted) {
                            context.read<ProductionProvider>().deleteQc(q.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('QC record deleted')),
                            );
                          }
                        },
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(q.orderNo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    Text(q.buyerName, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 14),
                    
                    // Size Overview
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: q.passSizes.entries.map((e) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.grey200)),
                        child: Text('${e.key}: ${e.value}/${q.targetSizes[e.key]}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      )).toList(),
                    ),
                    
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('Passed: ${q.totalPass} / ${q.totalTarget}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('${q.passPercent.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.w900, color: q.passPercent >= 95 ? AppColors.statusCompleted : AppColors.statusError)),
                    ]),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: q.passPercent / 100,
                        backgroundColor: AppColors.grey100,
                        color: q.passPercent >= 95 ? AppColors.statusCompleted : AppColors.statusError,
                        minHeight: 6,
                      ),
                    ),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showQcForm(context),
        icon: const Icon(Icons.verified_rounded),
        label: Text(loc.t('Add QC', 'QC சேர்')),
      ),
    );
  }

  void _showQcForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => const _QcFormSheet(),
    );
  }
}

class _QcFormSheet extends StatefulWidget {
  const _QcFormSheet();
  @override
  State<_QcFormSheet> createState() => _QcFormSheetState();
}

class _QcFormSheetState extends State<_QcFormSheet> {
  final _uuid = const Uuid();
  OrderModel? _selectedOrder;
  String _type = 'final';
  final Map<String, TextEditingController> _passCtrls = {};

  void _save() {
    if (_selectedOrder == null) return;
    final Map<String, int> passSizes = {};
    _passCtrls.forEach((key, ctrl) {
      passSizes[key] = int.tryParse(ctrl.text) ?? 0;
    });

    final qc = QcModel(
      id: _uuid.v4(),
      orderId: _selectedOrder!.id,
      orderNo: _selectedOrder!.orderNo,
      buyerName: _selectedOrder!.buyerName,
      type: _type,
      targetSizes: Map<String, int>.from(_selectedOrder!.styles.first.sizes),
      passSizes: passSizes,
      date: DateTime.now(),
    );

    context.read<ProductionProvider>().addQc(qc);
    Navigator.pop(context);
    PdfService.generateQcReport(context, qc);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QC Inspection saved & PDF generated!')));
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.read<OrderProvider>().orders;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Size-wise Quality Check / தர சோதனை', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            DropdownButtonFormField<OrderModel>(
              value: _selectedOrder,
              decoration: const InputDecoration(labelText: 'Select Order / ஆர்டரைத் தேர்வுசெய்'),
              items: orders.map((o) => DropdownMenuItem(value: o, child: Text('${o.orderNo} – ${o.buyerName}'))).toList(),
              onChanged: (v) => setState(() {
                _selectedOrder = v;
                _passCtrls.clear();
                if (v != null) {
                  for (final size in v.styles.first.sizes.keys) {
                    _passCtrls[size] = TextEditingController(text: v.styles.first.sizes[size].toString());
                  }
                }
              }),
            ),
            const SizedBox(height: 15),
            Row(children: [
              const Text('Inspection Type:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              ChoiceChip(label: const Text('Inline'), selected: _type == 'inline', onSelected: (_) => setState(() => _type = 'inline')),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Final'), selected: _type == 'final', selectedColor: Colors.black, onSelected: (_) => setState(() => _type = 'final')),
            ]),
            const SizedBox(height: 15),
            if (_selectedOrder != null) ...[
              const Text('Enter Passed Qty per Size:', style: TextStyle(fontWeight: FontWeight.w700, decoration: TextDecoration.underline)),
              const SizedBox(height: 10),
              Table(
                columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
                children: [
                  const TableRow(children: [
                    Padding(padding: EdgeInsets.only(bottom: 8), child: Text('Size', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.only(bottom: 8), child: Text('Order Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                    Padding(padding: EdgeInsets.only(bottom: 8), child: Text('Pass Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                  ]),
                  ..._selectedOrder!.styles.first.sizes.entries.map((e) => TableRow(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('${e.value}', style: const TextStyle(color: AppColors.textSecondary))),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: SizedBox(
                          height: 36,
                          child: TextField(
                            controller: _passCtrls[e.key],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            decoration: const InputDecoration(contentPadding: EdgeInsets.zero, border: OutlineInputBorder()),
                          ),
                        ),
                      ),
                    ],
                  )).toList(),
                ],
              ),
              const SizedBox(height: 20),
            ],
            ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.verified_rounded),
              label: const Text('Save & Generate Report'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48), backgroundColor: Colors.black, foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
