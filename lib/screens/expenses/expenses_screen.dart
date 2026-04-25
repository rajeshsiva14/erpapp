import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../models/expense_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  static const _expenseLabels = {
    'eb': ('EB Bill', 'மின் கட்டணம்', Icons.electric_bolt_rounded),
    'thread': ('Thread', 'நூல்', Icons.circle),
    'button': ('Button', 'பொத்தான்', Icons.radio_button_on_rounded),
    'label': ('Label', 'லேபல்', Icons.label_rounded),
    'zip': ('Zip', 'ஜிப்', Icons.merge_rounded),
    'transport': ('Transport', 'போக்குவரத்து', Icons.local_shipping_rounded),
    'rent': ('Rent', 'வாடகை', Icons.home_rounded),
    'salary': ('Salary', 'சம்பளம்', Icons.payments_rounded),
    'other': ('Other', 'மற்றவை', Icons.more_horiz_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();
    final expenses = prod.expenses;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t('Expenses', 'செலவுகள்'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => _showExpenseForm(context),
          )
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/expenses'),
      body: expenses.isEmpty
          ? EmptyState(message: 'No expenses recorded', messageTa: 'செலவு பதிவு இல்லை', icon: Icons.receipt_long_outlined)
          : Column(
              children: [
                GradientCard(
                  gradient: AppColors.gradientBlack,
                  borderRadius: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  child: Row(children: [
                    const Icon(Icons.receipt_long_rounded, color: Colors.white70, size: 22),
                    const SizedBox(width: 12),
                    Text(
                      'Total Expenses / மொத்த செலவு:',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '₹${prod.totalExpenses.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ]),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final e = expenses[i];
                      final meta = _expenseLabels[e.type];
                      return AppCard(
                        child: Row(children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: AppColors.grey100, borderRadius: BorderRadius.circular(10)),
                            child: Icon(meta?.$3 ?? Icons.receipt_rounded, size: 22, color: AppColors.grey700),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      meta?.$1 ?? e.type,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppColors.textPrimary,
                                        fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '/ ${meta?.$2 ?? e.type}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                        fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  e.description.isEmpty
                                      ? 'No description'
                                      : e.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${e.date.day}/${e.date.month}/${e.date.year}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${e.amount.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 16,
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
                                title: 'Delete Expense?',
                                titleTa: 'இந்த செலவை நீக்கவா?',
                              );
                              if (confirmed && context.mounted) {
                                context.read<ProductionProvider>().deleteExpense(e.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Expense deleted')),
                                );
                              }
                            },
                          ),
                        ]),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showExpenseForm(context),
        icon: const Icon(Icons.add),
        label: Text(loc.t('Add Expense', 'செலவு சேர்')),
      ),
    );
  }

  void _showExpenseForm(BuildContext context) {
    final _uuid = const Uuid();
    String? type;
    final amtCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx2, ss) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Expense / செலவு சேர்',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
              const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(labelText: 'Expense Type / வகை'),
              items: AppConstants.expenseTypes.map((t) {
                final meta = _expenseLabels[t];
                return DropdownMenuItem(value: t, child: Text('${meta?.$1 ?? t} / ${meta?.$2 ?? t}'));
              }).toList(),
              onChanged: (v) => ss(() => type = v),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount (₹) / தொகை', prefixIcon: Icon(Icons.currency_rupee, size: 18)))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description / விவரம்'))),
            ]),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                if (type == null || amtCtrl.text.isEmpty) return;
                ctx.read<ProductionProvider>().addExpense(ExpenseModel(
                  id: _uuid.v4(), type: type!,
                  amount: double.tryParse(amtCtrl.text) ?? 0,
                  description: descCtrl.text, date: DateTime.now(),
                ));
                Navigator.pop(ctx);
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('Expense added!')));
              },
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Expense'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 48)),
            ),
          ]),
        );
      }),
    );
  }
}
