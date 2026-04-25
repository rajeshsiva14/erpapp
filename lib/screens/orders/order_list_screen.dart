import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class OrderListScreen extends StatelessWidget {
  const OrderListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prov = context.watch<OrderProvider>();
    final auth = context.watch<AuthProvider>();
    final canAdd = auth.isAdmin || (auth.currentUser?.permissions['canAdd'] ?? false);

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            loc.t('Orders', 'ஆர்டர்கள்'),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
                ),
          ),
          Text(
            '${prov.totalOrders} ${loc.t("total", "மொத்தம்")}',
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
        ]),
        actions: [
          if (canAdd)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => Navigator.pushNamed(context, '/orders/add'),
            ),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/orders'),
      body: Column(
        children: [
          // Search + filter bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: prov.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: loc.t('Search orders...', 'ஆர்டர் தேடு...'),
                      prefixIcon: const Icon(Icons.search, size: 20),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                PopupMenuButton<String?>(
                  icon: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: prov.statusFilter != null ? AppColors.primary : AppColors.grey100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.filter_list_rounded, size: 20, color: prov.statusFilter != null ? Colors.white : AppColors.grey600),
                  ),
                  onSelected: prov.setStatusFilter,
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: null, child: Text('All')),
                    const PopupMenuItem(value: 'planned', child: Text('Planned')),
                    const PopupMenuItem(value: 'in_production', child: Text('In Production')),
                    const PopupMenuItem(value: 'completed', child: Text('Completed')),
                    const PopupMenuItem(value: 'dispatched', child: Text('Dispatched')),
                  ],
                ),
              ],
            ),
          ),

          // Status chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _chip(context, prov, null, loc.t('All', 'அனைத்தும்'), prov.totalOrders),
                _chip(context, prov, 'planned', loc.t('Planned', 'திட்டமிட்டது'), prov.plannedOrders),
                _chip(context, prov, 'in_production', loc.t('Production', 'உற்பத்தி'), prov.inProductionOrders),
                _chip(context, prov, 'completed', loc.t('Completed', 'முடிந்தது'), prov.completedOrders),
                _chip(context, prov, 'dispatched', loc.t('Dispatched', 'அனுப்பியது'), prov.dispatchedOrders),
              ],
            ),
          ),

          Expanded(
            child: prov.filteredOrders.isEmpty
                ? EmptyState(
                    message: 'No orders found',
                    messageTa: 'ஆர்டர்கள் இல்லை',
                    icon: Icons.assignment_outlined,
                    onAction: canAdd ? () => Navigator.pushNamed(context, '/orders/add') : null,
                    actionLabel: canAdd ? loc.t('Add Order', 'ஆர்டர் சேர்') : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: prov.filteredOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) => _OrderCard(order: prov.filteredOrders[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: canAdd 
        ? FloatingActionButton.extended(
            onPressed: () => Navigator.pushNamed(context, '/orders/add'),
            icon: const Icon(Icons.add),
            label: Text(loc.t('New Order', 'புதிய ஆர்டர்')),
          )
        : null,
    );
  }

  Widget _chip(BuildContext context, OrderProvider prov, String? status, String label, int count) {
    final isSelected = prov.statusFilter == status;
    return GestureDetector(
      onTap: () => prov.setStatusFilter(status),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.grey100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondary,
                fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : AppColors.grey300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final daysLeft = order.deliveryDate.difference(DateTime.now()).inDays;
    final isOverdue = daysLeft < 0 && order.status != 'dispatched';
    final auth = context.watch<AuthProvider>();
    final canDelete = auth.isAdmin || (auth.currentUser?.permissions['canDelete'] ?? false);

    return AppCard(
      borderColor: isOverdue ? AppColors.statusError.withOpacity(0.4) : null,
      onTap: () => Navigator.pushNamed(context, '/orders/detail', arguments: order.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    order.orderNo,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    order.buyerName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                    ),
                  ),
                ]),
              ),
              StatusBadge(status: order.status),
              if (canDelete) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.redAccent),
                  onPressed: () async {
                    final confirmed = await DeleteConfirmDialog.show(
                      context,
                      title: 'Delete Order ${order.orderNo}?',
                      titleTa: 'ஆர்டர் ${order.orderNo} ஐ நீக்கவா?',
                    );
                    if (confirmed && context.mounted) {
                      context.read<OrderProvider>().deleteOrder(order.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Order ${order.orderNo} deleted')),
                      );
                    }
                  },
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Styles summary
          ...order.styles.map((s) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              const Icon(Icons.style_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                '${s.styleName} · ${s.fabricType} · ${s.color}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
            ]),
          )),

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),

          Row(
            children: [
              _info(Icons.inventory_2_outlined, '${order.totalQty} pcs'),
              const SizedBox(width: 16),
              _info(Icons.check_circle_outline, '${order.completedQty} done'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOverdue ? AppColors.statusErrorBg : AppColors.grey50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: isOverdue ? AppColors.statusError.withOpacity(0.3) : AppColors.grey200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 12, color: isOverdue ? AppColors.statusError : AppColors.textMuted),
                    const SizedBox(width: 4),
                    Text(
                      isOverdue ? '${-daysLeft}d overdue' : daysLeft == 0 ? 'Today' : '${daysLeft}d left',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isOverdue ? AppColors.statusError : AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (order.totalQty > 0) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: order.completedQty / order.totalQty,
                backgroundColor: AppColors.grey100,
                color: AppColors.primary,
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 4),
            Text('${((order.completedQty / order.totalQty) * 100).toStringAsFixed(0)}% completed',
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ],
        ],
      ),
    );
  }

  Widget _info(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 14, color: AppColors.textMuted),
      const SizedBox(width: 4),
      Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
          fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
        ),
      ),
    ],
  );
}
