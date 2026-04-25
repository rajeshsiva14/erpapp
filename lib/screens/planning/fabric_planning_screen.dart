import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class FabricPlanningScreen extends StatefulWidget {
  const FabricPlanningScreen({super.key});
  @override
  State<FabricPlanningScreen> createState() => _FabricPlanningScreenState();
}

class _FabricPlanningScreenState extends State<FabricPlanningScreen> {
  String? _selectedOrderId;
  final _consumptionCtrl = TextEditingController(text: '1.5');

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final orders = context.watch<OrderProvider>().orders;
    final prod = context.watch<ProductionProvider>();

    final selectedOrder = _selectedOrderId != null
        ? context.read<OrderProvider>().getOrder(_selectedOrderId!)
        : null;

    final consumption = double.tryParse(_consumptionCtrl.text) ?? 1.5;
    final fabricRequired = selectedOrder != null
        ? selectedOrder.totalQty * consumption
        : 0.0;
    final availableFabric = prod.availableFabricMeter;
    final isEnough = availableFabric >= fabricRequired;

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(loc.t('Fabric Planning', 'துணி திட்டமிடல்'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          Text(loc.t('Plan fabric for orders', 'ஆர்டருக்கு துணி திட்டமிடு'),
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ]),
      ),
      drawer: const AppDrawer(currentRoute: '/planning'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // Order selector
          SectionHeader(title: 'Select Order', titleTa: 'ஆர்டர் தேர்வு'),
          DropdownButtonFormField<String>(
            value: _selectedOrderId,
            decoration: InputDecoration(
              labelText: loc.t('Order', 'ஆர்டர்'),
              prefixIcon: const Icon(Icons.assignment_rounded, size: 20),
            ),
            items: orders.map((o) => DropdownMenuItem(
              value: o.id,
              child: Text('${o.orderNo} – ${o.buyerName} (${o.totalQty} pcs)'),
            )).toList(),
            onChanged: (v) => setState(() => _selectedOrderId = v),
          ),

          const SizedBox(height: 16),

          // Consumption input
          SectionHeader(title: 'Fabric Consumption', titleTa: 'துணி நுகர்வு'),
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Consumption per piece (meters)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              const Text('ஒரு பீஸுக்கு துணி (மீட்டர்)', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _consumptionCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Meters/piece',
                      prefixIcon: Icon(Icons.straighten_rounded, size: 18),
                      suffixText: 'm',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(children: [
                    const Text('Formula', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                    Text('Qty × ${consumption}m', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ]),
            ]),
          ),

          const SizedBox(height: 16),

          // Calculation result
          if (selectedOrder != null) ...[
            SectionHeader(title: 'Fabric Requirement', titleTa: 'துணி தேவை'),
            GradientCard(
              gradient: isEnough ? AppColors.gradientGreen : AppColors.gradientRed,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(isEnough ? 'Sufficient Stock ✓' : 'Insufficient Stock ✗',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text(isEnough ? 'கையிருப்பு போதுமானது' : 'கையிருப்பு குறைவு',
                        style: const TextStyle(fontSize: 11, color: Colors.white70)),
                  ]),
                  Icon(isEnough ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: Colors.white, size: 36),
                ]),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                  _planMetric('Required', '${fabricRequired.toStringAsFixed(1)}m', 'தேவை'),
                  Container(width: 1, height: 40, color: Colors.white30),
                  _planMetric('Available', '${availableFabric.toStringAsFixed(1)}m', 'கிடைக்கும்'),
                  Container(width: 1, height: 40, color: Colors.white30),
                  _planMetric('Difference', '${(availableFabric - fabricRequired).toStringAsFixed(1)}m', 'வித்தியாசம்'),
                ]),
              ]),
            ),

            const SizedBox(height: 16),

            // Style-wise breakdown
            SectionHeader(title: 'Style-wise Requirement', titleTa: 'ஸ்டைல் வாரியான தேவை'),
            ...selectedOrder.styles.map((s) {
              final req = s.totalQty * consumption;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(8)),
                        child: Text(s.styleName, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 8),
                      Text('${s.fabricType} · ${s.color} · ${s.gsm}GSM',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const Spacer(),
                      Text('${req.toStringAsFixed(1)}m',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                    ]),
                    const SizedBox(height: 8),
                    // Size breakdown
                    Wrap(
                      spacing: 6, runSpacing: 4,
                      children: s.sizes.entries.where((e) => e.value > 0).map((e) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.grey200)),
                        child: Text('${e.key}: ${e.value}×${consumption}m = ${(e.value * consumption).toStringAsFixed(1)}m',
                            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
                      )).toList(),
                    ),
                  ]),
                ),
              );
            }),
          ] else ...[
            const SizedBox(height: 20),
            EmptyState(
              message: 'Select an order to plan fabric',
              messageTa: 'துணி திட்டமிட ஆர்டர் தேர்வு செய்யுங்கள்',
              icon: Icons.assignment_outlined,
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _planMetric(String label, String value, String labelTa) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
      Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white70)),
      Text(labelTa, style: const TextStyle(fontSize: 9, color: Colors.white54)),
    ],
  );
}
