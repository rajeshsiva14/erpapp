import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../models/fabric_model.dart';
import '../../models/yarn_model.dart';
import '../../models/cutting_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

// ─── Stock Screen ────────────────────────────────────────────────────────────
class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            loc.t('Stock', 'கையிருப்பு'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: loc.t('Fabric', 'துணி')),
              Tab(text: loc.t('Yarn', 'நூல்')),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () {
                if (DefaultTabController.of(context).index == 0) {
                  _showFabricForm(context);
                } else {
                  _showYarnForm(context);
                }
              },
            ),
          ],
        ),
        drawer: const AppDrawer(currentRoute: '/stock'),
        body: TabBarView(
          children: [
            // Fabric tab
            Column(
              children: [
                _StockSummaryBar(prod: prod),
                Expanded(
                  child: prod.fabrics.isEmpty
                      ? EmptyState(
                          message: 'No fabric stock',
                          messageTa: 'துணி இல்லை',
                          icon: Icons.inventory_2_outlined,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: prod.fabrics.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) =>
                              _FabricCard(fabric: prod.fabrics[i]),
                        ),
                ),
              ],
            ),
            // Yarn tab
            prod.yarns.isEmpty
                ? EmptyState(
                    message: 'No yarn records',
                    messageTa: 'நூல் இல்லை',
                    icon: Icons.circle_outlined,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prod.yarns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final y = prod.yarns[i];
                      return AppCard(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.grey100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.circle_outlined,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    y.supplierName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                      fontFamilyFallback: [
                                        'Noto Sans Tamil',
                                        'sans-serif',
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${y.yarnName.isNotEmpty ? '${y.yarnName} · ' : ''}${y.color} · ${y.yarnNumber} · ${y.quantity} · ₹${y.rate}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${y.totalCost.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                              onPressed: () async {
                                final confirmed = await DeleteConfirmDialog.show(
                                  context,
                                  title: 'Delete Yarn Entry?',
                                  titleTa: 'நூலை நீக்கவா?',
                                );
                                if (confirmed && context.mounted) {
                                  context.read<ProductionProvider>().deleteYarn(y.id);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (ctx) => FloatingActionButton.extended(
            onPressed: () {
              if (DefaultTabController.of(ctx).index == 0) {
                _showFabricForm(context);
              } else {
                _showYarnForm(context);
              }
            },
            icon: const Icon(Icons.add),
            label: Text(
              loc.t('Add New', 'புதியது சேர்'),
              style: const TextStyle(
                fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showFabricForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _FabricFormSheet(),
    );
  }

  void _showYarnForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _YarnFormSheet(),
    );
  }
}

class _StockSummaryBar extends StatelessWidget {
  final ProductionProvider prod;
  const _StockSummaryBar({required this.prod});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _metric(
              context,
              'Total',
              '${prod.totalFabricMeter.toStringAsFixed(0)}m',
              AppColors.grey900,
            ),
          ),
          Expanded(
            child: _metric(
              context,
              'Available',
              '${prod.availableFabricMeter.toStringAsFixed(0)}m',
              AppColors.statusCompleted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
          ),
        ),
      ],
    );
  }
}

class _FabricCard extends StatelessWidget {
  final FabricModel fabric;
  const _FabricCard({required this.fabric});

  @override
  Widget build(BuildContext context) {
    final availPct = fabric.meter > 0
        ? fabric.availableMeter / fabric.meter
        : 0.0;
    final isLow = availPct < 0.2;

    return AppCard(
      borderColor: isLow ? AppColors.statusError.withOpacity(0.4) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          fabric.fabricType,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.textPrimary,
                            fontFamilyFallback: [
                              'Noto Sans Tamil',
                              'sans-serif',
                            ],
                          ),
                        ),
                        if (isLow) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.statusErrorBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Low Stock',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.statusError,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      'Roll: ${fabric.rollNo} · ${fabric.weight}kg',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${fabric.meter}m',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                onPressed: () async {
                  final confirmed = await DeleteConfirmDialog.show(
                    context,
                    title: 'Delete Fabric?',
                    titleTa: 'துணியை நீக்கவா?',
                  );
                  if (confirmed && context.mounted) {
                    context.read<ProductionProvider>().deleteFabric(fabric.id);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _stockPill(
                'Available',
                '${fabric.availableMeter}m',
                AppColors.statusCompletedBg,
                AppColors.statusCompleted,
              ),
              const SizedBox(width: 8),
              _stockPill(
                'Reserved',
                '${fabric.reservedMeter}m',
                AppColors.statusProductionBg,
                AppColors.statusProduction,
              ),
              const SizedBox(width: 8),
              _stockPill(
                'Used',
                '${fabric.usedMeter}m',
                AppColors.grey100,
                AppColors.grey600,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: availPct,
              backgroundColor: AppColors.grey100,
              color: isLow ? AppColors.statusError : AppColors.statusCompleted,
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stockPill(String label, String value, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.textMuted,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
        ],
      ),
    );
  }
}

class _FabricFormSheet extends StatefulWidget {
  const _FabricFormSheet();

  @override
  State<_FabricFormSheet> createState() => _FabricFormSheetState();
}

class _FabricFormSheetState extends State<_FabricFormSheet> {
  final _uuid = const Uuid();
  final _fabricTypeCtrl = TextEditingController();
  final _rollNoCtrl = TextEditingController();
  final _meterCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  void _save() {
    final meter = double.tryParse(_meterCtrl.text) ?? 0;
    if (_fabricTypeCtrl.text.isEmpty || meter == 0) return;
    context.read<ProductionProvider>().addFabric(
      FabricModel(
        id: _uuid.v4(),
        fabricType: _fabricTypeCtrl.text,
        rollNo: _rollNoCtrl.text,
        meter: meter,
        weight: double.tryParse(_weightCtrl.text) ?? 0,
        availableMeter: meter,
        createdAt: DateTime.now(),
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Fabric added to stock!')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Fabric / துணி சேர்',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _fabricTypeCtrl,
            decoration: const InputDecoration(
              labelText: 'Fabric Type / துணி வகை',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _rollNoCtrl,
                  decoration: const InputDecoration(labelText: 'Roll No'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _meterCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Meters / மீட்டர்',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _weightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Weight (kg)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Add to Stock / கையிருப்பு சேர்'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _YarnFormSheet extends StatefulWidget {
  const _YarnFormSheet();
  @override
  State<_YarnFormSheet> createState() => _YarnFormSheetState();
}

class _YarnFormSheetState extends State<_YarnFormSheet> {
  final _uuid = const Uuid();
  final _supplierCtrl = TextEditingController();
  final _yarnNameCtrl = TextEditingController();
  final _countCtrl = TextEditingController();
  final _kgsCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _yarnNameCtrl.dispose();
    _countCtrl.dispose();
    _kgsCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final kgs = double.tryParse(_kgsCtrl.text) ?? 0;
    final rate = double.tryParse(_rateCtrl.text) ?? 0;
    if (_supplierCtrl.text.isEmpty || kgs == 0) return;
    context.read<ProductionProvider>().addYarn(
      YarnModel(
        id: _uuid.v4(),
        supplierName: _supplierCtrl.text,
        yarnName: _yarnNameCtrl.text.isEmpty ? 'Cotton' : _yarnNameCtrl.text,
        yarnNumber: _countCtrl.text,
        color: 'White', // Default to white for this simple form
        quantity: kgs,
        rate: rate,
        createdAt: DateTime.now(),
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Yarn added to stock!')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Yarn / நூல் சேர்',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _supplierCtrl,
            decoration: const InputDecoration(labelText: 'Supplier Name / சப்ளையர் பெயர்'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _yarnNameCtrl,
            decoration: const InputDecoration(labelText: 'Yarn Type (Cotton/Poly)', hintText: 'Cotton'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _countCtrl,
                  decoration: const InputDecoration(labelText: 'Yarn No (Count)', hintText: '40s'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _kgsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Qty'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Rate', prefixText: '₹'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Add Yarn / நூல் சேர்'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    );
  }
}
