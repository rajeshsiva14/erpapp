import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final order = context.watch<OrderProvider>().getOrder(orderId);
    final prod = context.read<ProductionProvider>();

    if (order == null) {
      return const Scaffold(body: Center(child: Text('Order not found')));
    }

    final bundles = prod.getBundlesForOrder(orderId);
    final qcItems = prod.qcItems.where((q) => q.orderId == orderId).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(order.orderNo, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.pushNamed(context, '/orders/add', arguments: orderId),
          ),
          PopupMenuButton(
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'planned', child: Text('Mark Planned')),
              const PopupMenuItem(value: 'in_production', child: Text('Mark In Production')),
              const PopupMenuItem(value: 'completed', child: Text('Mark Completed')),
              const PopupMenuItem(value: 'dispatched', child: Text('Mark Dispatched')),
            ],
            onSelected: (v) {
              context.read<OrderProvider>().updateOrder(order.copyWith(status: v));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $v')));
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header card
          GradientCard(
            gradient: AppColors.gradientBlack,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order.orderNo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                    StatusBadge(status: order.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(order.buyerName, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7))),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _stat('Total', '${order.totalQty}'),
                    _divider(),
                    _stat('Completed', '${order.completedQty}'),
                    _divider(),
                    _stat('Pending', '${order.pendingQty}'),
                    _divider(),
                    _stat('Delivery', '${order.deliveryDate.day}/${order.deliveryDate.month}'),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: order.totalQty > 0 ? order.completedQty / order.totalQty : 0,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    color: Colors.white,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Styles
          SectionHeader(title: 'Styles', titleTa: 'ஸ்டைல்கள்'),
          ...order.styles.map((s) => AppCard(
            margin: const EdgeInsets.only(bottom: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.grey900, borderRadius: BorderRadius.circular(8)),
                  child: Text(s.styleName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
                const SizedBox(width: 8),
                Text('${s.fabricType} · ${s.color} · ${s.gsm}GSM', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: s.sizes.entries
                    .where((e) => e.value > 0)
                    .map((e) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.grey200)),
                          child: Column(children: [
                            Text(e.key, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
                            Text('${e.value}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                          ]),
                        ))
                    .toList(),
              ),
            ]),
          )),

          // Bundles
          if (bundles.isNotEmpty) ...[
            const SizedBox(height: 10),
            SectionHeader(title: 'Bundles (${bundles.length})', titleTa: 'மூட்டைகள்',
              trailing: TextButton(onPressed: () => Navigator.pushNamed(context, '/bundles'), child: const Text('All Bundles'))),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: bundles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final b = bundles[i];
                  return Container(
                    width: 140,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.bundleNo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      Text('Size: ${b.size} · ${b.quantity} pcs', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(6)),
                        child: Text(b.currentStage.replaceAll('_', ' '), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  );
                },
              ),
            ),
          ],

          // QC summary
          if (qcItems.isNotEmpty) ...[
            const SizedBox(height: 20),
            SectionHeader(title: 'QC Summary', titleTa: 'தர சோதனை சுருக்கம்'),
            ...qcItems.map((q) => AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  StatusBadge(status: q.type),
                  const SizedBox(width: 12),
                  _qcStat('Target', '${q.totalTarget}', AppColors.grey500),
                  _qcStat('Pass', '${q.totalPass}', AppColors.statusCompleted),
                  _qcStat('Reject', '${q.totalReject}', AppColors.statusError),
                  _qcStat('Rate', '${q.passPercent.toStringAsFixed(0)}%', AppColors.accent),
                ],
              ),
            )),
          ],

          if (order.saleAmount != null) ...[
            const SizedBox(height: 20),
            SectionHeader(title: 'Financials', titleTa: 'நிதி'),
            AppCard(
              child: Row(children: [
                const Icon(Icons.currency_rupee, size: 20),
                const SizedBox(width: 8),
                Text('Sale Amount', style: Theme.of(context).textTheme.bodyMedium),
                const Spacer(),
                Text('₹${order.saleAmount!.toStringAsFixed(0)}', style: Theme.of(context).textTheme.headlineSmall),
              ]),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
    child: Column(children: [
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
      Text(label, style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.6))),
    ]),
  );

  Widget _divider() => Container(width: 1, height: 30, color: Colors.white.withOpacity(0.2));

  Widget _qcStat(String label, String value, Color color) => Expanded(
    child: Column(children: [
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
    ]),
  );
}


