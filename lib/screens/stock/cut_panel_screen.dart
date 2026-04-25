import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../models/cut_panel_model.dart';
import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_drawer.dart';

class CutPanelScreen extends StatefulWidget {
  const CutPanelScreen({super.key});

  @override
  State<CutPanelScreen> createState() => _CutPanelScreenState();
}

class _CutPanelScreenState extends State<CutPanelScreen> {
  final _uuid = const Uuid();
  String? _selectedOrderId;
  String? _selectedStyleKey; // styleName + color

  final _frontCtrl = TextEditingController();
  final _backCtrl = TextEditingController();
  final _cuffCtrl = TextEditingController();
  final _handCuffCtrl = TextEditingController();

  void _save(ProductionProvider pp, OrderProvider op) {
    if (_selectedOrderId == null || _selectedStyleKey == null) return;
    
    final order = op.getOrder(_selectedOrderId!);
    if (order == null) return;

    // split style key
    final parts = _selectedStyleKey!.split('|');
    final styleName = parts[0];
    final color = parts[1];

    final panel = CutPanelModel(
      id: _uuid.v4(),
      orderId: _selectedOrderId!,
      styleName: styleName,
      color: color,
      frontQty: int.tryParse(_frontCtrl.text) ?? 0,
      backQty: int.tryParse(_backCtrl.text) ?? 0,
      cuffQty: int.tryParse(_cuffCtrl.text) ?? 0,
      handCuffQty: int.tryParse(_handCuffCtrl.text) ?? 0,
      createdAt: DateTime.now(),
    );

    pp.addCutPanel(panel);
    
    // Clear
    _frontCtrl.clear();
    _backCtrl.clear();
    _cuffCtrl.clear();
    _handCuffCtrl.clear();

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Panel stock added!')));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final op = context.watch<OrderProvider>();
    final pp = context.watch<ProductionProvider>();

    final orders = op.orders;
    OrderModel? currentOrder;
    if (_selectedOrderId != null) {
      currentOrder = op.getOrder(_selectedOrderId!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Fabric Panel Stock', 'துணி பேனல் கையிருப்பு'), 
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      drawer: const AppDrawer(currentRoute: '/stock/panels'),
      body: Column(
        children: [
          // Entry Form
          Padding(
            padding: const EdgeInsets.all(16),
            child: AppCard(
              child: Column(children: [
                DropdownButtonFormField<String>(
                  value: _selectedOrderId,
                  decoration: const InputDecoration(labelText: 'Select Order / ஆர்டரைத் தேர்ந்தெடு'),
                  items: orders.map((o) => DropdownMenuItem(value: o.id, child: Text('${o.orderNo} - ${o.buyerName}'))).toList(),
                  onChanged: (v) => setState(() { _selectedOrderId = v; _selectedStyleKey = null; }),
                ),
                const SizedBox(height: 12),
                if (currentOrder != null)
                  DropdownButtonFormField<String>(
                    value: _selectedStyleKey,
                    decoration: const InputDecoration(labelText: 'Style & Color / ஸ்டைல் & நிறம்'),
                    items: currentOrder.styles.map((s) {
                       final key = '${s.styleName}|${s.color}';
                       return DropdownMenuItem(value: key, child: Text('${s.styleName} (${s.color})'));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedStyleKey = v),
                  ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: TextField(controller: _frontCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Front Panel / முன்பக்கம்'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _backCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Back Panel / பின்பக்கம்'))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: TextField(controller: _cuffCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Cuff (Gada)'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: _handCuffCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Hand Cuff'))),
                ]),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _save(pp, op),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
                  child: const Text('Add to Stock / சேமிக்க'),
                ),
              ]),
            ),
          ),

          // Overview / Recent
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: 'Recent Panel Entries', titleTa: 'சமீபத்திய பதிவுகள்'),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: pp.cutPanels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (ctx, i) {
                final p = pp.cutPanels[pp.cutPanels.length - 1 - i]; // Reverse order
                final order = op.getOrder(p.orderId);
                
                // Validation Logic
                int target = 0;
                if (order != null) {
                  final style = order.styles.where((s) => s.styleName == p.styleName && s.color == p.color).firstOrNull;
                  target = style?.totalQty ?? 0;
                }
                
                final status = pp.getPanelStatus(p.orderId, p.styleName, p.color);
                final fDone = status['front'] ?? 0;
                final bDone = status['back'] ?? 0;

                bool isFull = fDone >= target && bDone >= target && target > 0;
                bool missMatch = fDone != bDone;

                return AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text('${order?.orderNo ?? 'Unknown'} · ${p.color}', style: const TextStyle(fontWeight: FontWeight.w800))),
                      if (isFull)
                        const Badge(label: Text('Fully Added'), backgroundColor: AppColors.statusCompleted)
                      else if (fDone < target || bDone < target)
                         Badge(label: Text('Needed: ${target - fDone}F / ${target - bDone}B'), backgroundColor: AppColors.statusError),
                    ]),
                    const SizedBox(height: 8),
                    Text('Entries: F:${p.frontQty} B:${p.backQty} C:${p.cuffQty} H:${p.handCuffQty}', style: const TextStyle(fontSize: 12)),
                    const Divider(height: 16),
                    Row(children: [
                      Expanded(child: _statusItem('Front', fDone, target)),
                      Expanded(child: _statusItem('Back', bDone, target)),
                    ]),
                    if (missMatch)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('⚠️ Miss match between Front & Back', style: TextStyle(color: AppColors.statusError, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusItem(String label, int done, int target) {
    final pct = target > 0 ? (done / target).clamp(0, 1).toDouble() : 0.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('$label: $done / $target', style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
      const SizedBox(height: 4),
      LinearProgressIndicator(value: pct.toDouble(), minHeight: 4, backgroundColor: AppColors.grey100, color: done >= target ? AppColors.statusCompleted : AppColors.primary),
    ]);
  }
}
