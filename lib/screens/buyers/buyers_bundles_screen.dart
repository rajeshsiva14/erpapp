import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../models/buyer_model.dart';
import '../../models/cutting_model.dart';
import '../../models/bundle_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

// ─── Buyers Screen ────────────────────────────────────────────────────────────
class BuyersScreen extends StatelessWidget {
  const BuyersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prov = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Buyers', 'வாங்குபவர்கள்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [IconButton(icon: const Icon(Icons.add_circle_outline_rounded), onPressed: () => _showBuyerForm(context))],
      ),
      drawer: const AppDrawer(currentRoute: '/buyers'),
      body: prov.buyers.isEmpty
          ? EmptyState(message: 'No buyers added', messageTa: 'வாங்குபவர் இல்லை', icon: Icons.people_outline)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prov.buyers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final b = prov.buyers[i];
                final orderCount = prov.orders.where((o) => o.buyerId == b.id).length;
                return AppCard(
                  onTap: () => _showBuyerForm(context, existing: b),
                  child: Row(children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.grey900,
                      child: Text(b.name[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      if (b.phone != null) Text(b.phone!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      if (b.address != null) Text(b.address!, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(10)),
                      child: Column(children: [
                        Text('$orderCount', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        const Text('orders', style: TextStyle(fontSize: 9, color: AppColors.textMuted)),
                      ]),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                      onPressed: () async {
                        final confirmed = await DeleteConfirmDialog.show(
                          context,
                          title: 'Delete Buyer ${b.name}?',
                          titleTa: '${b.name} ஐ நீக்கவா?',
                        );
                        if (confirmed && context.mounted) {
                          context.read<OrderProvider>().deleteBuyer(b.id);
                        }
                      },
                    ),
                  ]),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBuyerForm(context),
        icon: const Icon(Icons.person_add_rounded),
        label: Text(loc.t('Add Buyer', 'வாங்குபவர் சேர்')),
      ),
    );
  }

  void _showBuyerForm(BuildContext context, {BuyerModel? existing}) {
    final _uuid = const Uuid();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing != null ? 'Edit Buyer / வாங்குபவர் திருத்து' : 'Add Buyer / வாங்குபவர் சேர்', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name / பெயர்'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone / தொலைபேசி'))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextField(controller: emailCtrl, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email'))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Address / முகவரி'))),
          ]),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              if (nameCtrl.text.isEmpty) return;
              final buyer = BuyerModel(
                id: existing?.id ?? _uuid.v4(),
                name: nameCtrl.text,
                phone: phoneCtrl.text.isEmpty ? null : phoneCtrl.text,
                email: emailCtrl.text.isEmpty ? null : emailCtrl.text,
                address: addressCtrl.text.isEmpty ? null : addressCtrl.text,
                createdAt: existing?.createdAt ?? DateTime.now(),
              );
              if (existing != null) ctx.read<OrderProvider>().updateBuyer(buyer);
              else ctx.read<OrderProvider>().addBuyer(buyer);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(existing != null ? 'Buyer updated!' : 'Buyer added!')));
            },
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save Buyer'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
          ),
        ]),
      ),
    );
  }
}

// ─── Bundles Screen ───────────────────────────────────────────────────────────
class BundlesScreen extends StatelessWidget {
  const BundlesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Bundles', 'மூட்டைகள்'), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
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
          ? EmptyState(message: 'No bundles yet', messageTa: 'மூட்டைகள் இல்லை', icon: Icons.card_travel_rounded,
              onAction: () => Navigator.pushNamed(context, '/cutting'), actionLabel: 'Go to Cutting')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: prod.bundles.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final b = prod.bundles[i];
                final stageIdx = prod.bundles[i].currentStage.isEmpty ? 0 : _stageIndex(b.currentStage);
                final total = 11;
                return AppCard(
                  child: Row(children: [
                    Container(
                      width: 50, height: 50,
                      decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(12)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(b.bundleNo, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white)),
                        Text(b.size, style: const TextStyle(fontSize: 10, color: Colors.white70)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${b.quantity} pieces', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(value: (stageIdx + 1) / total, backgroundColor: AppColors.grey100, color: AppColors.primary, minHeight: 5),
                      ),
                      const SizedBox(height: 4),
                      Row(children: [
                        Text(_stageName(b.currentStage), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                        const SizedBox(width: 4),
                        Text('/ ${_stageNameTa(b.currentStage)}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ]),
                    ])),
                    const SizedBox(width: 8),
                    Text('${((stageIdx + 1) / total * 100).toStringAsFixed(0)}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textSecondary)),
                  ]),
                );
              },
            ),
    );
  }

  int _stageIndex(String stage) {
    final idx = ['patti_heat','batlock','singer_patti','atam_folding','cuff_placement','cuff_attach','side_join','collar_attach','mel_tip','slit','final_stitch'].indexOf(stage);
    return idx < 0 ? 0 : idx;
  }

  String _stageName(String stage) {
    const names = {
      'patti_heat': 'Patti Heat', 'batlock': 'Batlock', 'singer_patti': 'Singer Patti',
      'atam_folding': 'Atam Folding', 'cuff_placement': 'Cuff Placement', 'cuff_attach': 'Cuff Attach',
      'side_join': 'Side Join', 'collar_attach': 'Collar Attach', 'mel_tip': 'Mel Tip',
      'slit': 'Slit', 'final_stitch': 'Final Stitch',
    };
    return names[stage] ?? stage;
  }

  String _stageNameTa(String stage) {
    const names = {
      'patti_heat': 'பட்டி ஹீட்', 'batlock': 'பேட்லாக்', 'singer_patti': 'சிங்கர் பட்டி',
      'atam_folding': 'ஆட்டம் மடிப்பு', 'cuff_placement': 'கஃப் வைப்பு', 'cuff_attach': 'கஃப் இணைப்பு',
      'side_join': 'பக்க இணைப்பு', 'collar_attach': 'காலர் இணைப்பு', 'mel_tip': 'மேல் டிப்',
      'slit': 'ஸ்லிட்', 'final_stitch': 'இறுதி தையல்',
    };
    return names[stage] ?? stage;
  }
}
