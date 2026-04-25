import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';
import '../../widgets/charts/charts.dart';

/// Stock overview — fabric + yarn summary with charts
class StockOverviewScreen extends StatelessWidget {
  const StockOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    final expenseByType = prod.expenses.fold<Map<String, double>>({}, (m, e) {
      m[e.type] = (m[e.type] ?? 0) + e.amount;
      return m;
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('Stock Overview', 'கையிருப்பு அவலோகனம்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => Navigator.pushNamed(context, '/stock/fabric'),
          ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/stock'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // KPIs
          Row(children: [
            Expanded(child: _kpiCard('Fabric', '${prod.totalFabricMeter.toStringAsFixed(0)}m', '${prod.availableFabricMeter.toStringAsFixed(0)}m available', AppColors.statusCompleted)),
            const SizedBox(width: 12),
            Expanded(child: _kpiCard('Yarn', '${prod.yarns.fold(0.0, (s, y) => s + y.quantity).toStringAsFixed(0)}', '${prod.yarns.length} purchases', AppColors.primary)),
          ]),
          const SizedBox(height: 20),

          // Fabric cards
          SectionHeader(title: 'Fabric Stock', titleTa: 'துணி கையிருப்பு',
            trailing: TextButton(onPressed: () => Navigator.pushNamed(context, '/stock/fabric'), child: const Text('+ Add'))),
          prod.fabrics.isEmpty
              ? EmptyState(message: 'No fabric added', messageTa: 'துணி இல்லை', icon: Icons.layers_outlined)
              : Column(
                  children: prod.fabrics.map((f) {
                    final pct = f.meter > 0 ? f.availableMeter / f.meter : 0.0;
                    final isLow = pct < 0.2;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        borderColor: isLow ? AppColors.statusError.withValues(alpha: 0.4) : null,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(children: [
                                Text(f.fabricType, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                if (isLow) ...[
                                  const SizedBox(width: 8),
                                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(color: AppColors.statusErrorBg, borderRadius: BorderRadius.circular(6)),
                                      child: const Text('Low', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.statusError))),
                                ],
                              ]),
                              Text('Roll: ${f.rollNo} · ${f.weight}kg', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ])),
                            Text('${f.meter}m', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            _pill('Available', '${f.availableMeter}m', AppColors.statusCompletedBg, AppColors.statusCompleted),
                            const SizedBox(width: 6),
                            _pill('Reserved', '${f.reservedMeter}m', AppColors.statusProductionBg, AppColors.statusProduction),
                            const SizedBox(width: 6),
                            _pill('Used', '${f.usedMeter}m', AppColors.grey100, AppColors.grey600),
                          ]),
                          const SizedBox(height: 6),
                          ClipRRect(borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(value: pct, backgroundColor: AppColors.grey100,
                                  color: isLow ? AppColors.statusError : AppColors.statusCompleted, minHeight: 5)),
                        ]),
                      ),
                    );
                  }).toList(),
                ),

          const SizedBox(height: 20),

          // Yarn quick view
          SectionHeader(title: 'Yarn - Recent', titleTa: 'நூல் - சமீபத்திய',
            trailing: TextButton(onPressed: () => Navigator.pushNamed(context, '/stock/yarn'), child: const Text('View All'))),
          ...prod.yarns.take(3).map((y) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(Icons.circle_outlined, size: 18, color: AppColors.grey500),
                const SizedBox(width: 10),
                Expanded(child: Text('${y.supplierName} · ${y.color} · ${y.yarnNumber} · ${y.quantity}', style: const TextStyle(fontSize: 12))),
                Text('₹${y.totalCost.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
            ),
          )),
          if (prod.yarns.length > 3)
            TextButton(onPressed: () => Navigator.pushNamed(context, '/stock/yarn'),
                child: Text('+ ${prod.yarns.length - 3} more')),
        ],
      ),
    );
  }

  Widget _kpiCard(String label, String value, String sub, Color color) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
      Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
    ]),
  );

  Widget _pill(String l, String v, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(v, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
      Text(l, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
    ]),
  );
}
