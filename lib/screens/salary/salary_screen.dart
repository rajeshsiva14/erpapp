import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../config/colors.dart';
import '../../providers/locale_provider.dart';
import '../../providers/production_provider.dart';
import '../../providers/worker_provider.dart';
import '../../providers/order_provider.dart';
import '../../models/salary_model.dart';
import '../../models/process_model.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';
import '../../services/pdf_service.dart';
import '../../utils/date_utils.dart';

class SalaryScreen extends StatelessWidget {
  const SalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final prod = context.watch<ProductionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          loc.t('Salary', 'சம்பளம்'),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                fontFamilyFallback: const ['Noto Sans Tamil', 'sans-serif'],
              ),
        ),
      ),
      drawer: const AppDrawer(currentRoute: '/salary'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SectionHeader(title: 'Workers Performance', titleTa: 'தொழிலாளர்கள் செயல்பாடு'),
          ...prod.workers.map((w) {
            final logs = prod.stitchingLogs.where((l) => l.workerId == w.id);
            final totalPieces = logs.fold(0, (s, l) => s + l.outQty);
            return AppCard(
              margin: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                CircleAvatar(backgroundColor: AppColors.grey100, child: Text(w.name[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.grey900))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text('Completed: ${totalPieces} pieces', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ]),
                ),
                Text('Status: Active', style: const TextStyle(fontSize: 11, color: AppColors.statusCompleted, fontWeight: FontWeight.w600)),
              ]),
            );
          }),
          const SizedBox(height: 20),
          SectionHeader(title: 'Salary Records', titleTa: 'சம்பள பதிவுகள்'),
          prod.salaries.isEmpty
              ? const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No salary records yet.\nTap Calculate to create one.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted))))
              : Column(
                  children: () {
                    // Group salaries by week and year
                    final grouped = <String, List<SalaryModel>>{};
                    for (var s in prod.salaries) {
                      final key = '${s.year}-W${s.weekNumber.toString().padLeft(2, '0')}';
                      grouped.putIfAbsent(key, () => []).add(s);
                    }
                    
                    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

                    return sortedKeys.map((key) {
                      final weekSalaries = grouped[key]!;
                      final first = weekSalaries.first;
                      final weekLabel = first.weekStartDate != null 
                        ? 'Week ${first.weekNumber} (${AppDateUtils.formatWeekRange(first.weekStartDate!, first.weekEndDate!)})'
                        : 'Week ${first.weekNumber}';

                      return AppCard(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          shape: const RoundedRectangleBorder(side: BorderSide.none),
                          collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
                          tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                          title: Text(weekLabel, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                          subtitle: Text('${weekSalaries.length} workers • Total: ₹${weekSalaries.fold(0.0, (sum, s) => sum + s.totalSalary).toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                          children: [
                            const Divider(),
                            ...weekSalaries.map((s) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(radius: 16, backgroundColor: AppColors.grey100, child: Text(s.workerName[0], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                              title: Text(s.workerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              subtitle: Text('Paid: ₹${s.paidAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, color: AppColors.statusCompleted)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('₹${s.totalSalary.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.primary),
                                    onPressed: () => _showSalaryCalc(context, prod, existingSalary: s),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: AppColors.accent),
                                    onPressed: () => PdfService.generateSalarySlip(context, s),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                                    onPressed: () async {
                                      final confirmed = await DeleteConfirmDialog.show(
                                        context,
                                        title: 'Delete Record?',
                                        titleTa: 'நீக்கவா?',
                                      );
                                      if (confirmed && context.mounted) {
                                        context.read<ProductionProvider>().deleteSalary(s.id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            )),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () => _showSalaryCalc(context, prod, preSelectedWeek: {
                                'week': first.weekNumber,
                                'year': first.year,
                                'start': first.weekStartDate,
                                'end': first.weekEndDate,
                                'label': weekLabel,
                              }),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Add Worker Salary / தொழிலாளி சம்பளம் சேர்'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 40),
                                side: const BorderSide(color: AppColors.primary),
                                foregroundColor: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  }(),
                ),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSalaryCalc(context, prod),
        icon: const Icon(Icons.calculate_rounded),
        label: Text(loc.t('Calculate', 'கணக்கிடு')),
      ),
    );
  }

  String _month(int m) => ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][m];

  void _showSalaryCalc(BuildContext context, ProductionProvider prod, {Map<String, dynamic>? preSelectedWeek, SalaryModel? existingSalary}) {
    final _uuid = const Uuid();
    String? workerId = existingSalary?.workerId;
    String? selectedOrderId = existingSalary?.orderId;
    List<SalaryWorkItem> currentItems = existingSalary != null ? List.from(existingSalary.workItems) : [];
    final otHoursCtrl = TextEditingController(text: existingSalary != null ? existingSalary.otHours.toStringAsFixed(0) : '0');
    final otRateCtrl = TextEditingController(text: existingSalary != null ? existingSalary.otRate.toStringAsFixed(0) : '50');
    final paidCtrl = TextEditingController(text: existingSalary != null ? existingSalary.paidAmount.toStringAsFixed(0) : '');
    
    Map<String, dynamic>? selectedWeek;
    final allWeeks = AppDateUtils.getWeeksForYear(existingSalary?.year ?? DateTime.now().year);
    
    if (existingSalary != null) {
      selectedWeek = {
        'week': existingSalary.weekNumber,
        'year': existingSalary.year,
        'start': existingSalary.weekStartDate,
        'end': existingSalary.weekEndDate,
        'label': 'Week ${existingSalary.weekNumber}',
      };
    } else {
      selectedWeek = preSelectedWeek ?? AppDateUtils.getCurrentWeek();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Consumer2<WorkerProvider, OrderProvider>(
        builder: (ctx2, wp, op, child) => StatefulBuilder(
          builder: (ctx3, ss) {
            double baseSalary = currentItems.fold(0.0, (s, i) => s + i.amount);
            double otH = double.tryParse(otHoursCtrl.text) ?? 0;
            double otR = double.tryParse(otRateCtrl.text) ?? 50;
            double totalEarned = baseSalary + (otH * otR);

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx3).viewInsets.bottom + 16, left: 20, right: 20, top: 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(existingSalary != null ? 'Edit Salary / சம்பளத் திருத்தம்' : 'Calculate Salary / சம்பள கணக்கு', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary, fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'])),
                    const SizedBox(height: 14),

                    // 0. Week Selector
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: allWeeks.firstWhere((w) => w['week'] == selectedWeek!['week'], orElse: () => selectedWeek!),
                      decoration: const InputDecoration(labelText: 'Select Week / வாரத்தைத் தேர்ந்தெடுக்கவும்', prefixIcon: Icon(Icons.calendar_today_outlined, size: 20)),
                      items: allWeeks.map((w) => DropdownMenuItem(value: w, child: Text(w['label']))).toList(),
                      onChanged: (v) => ss(() => selectedWeek = v!),
                    ),
                    const SizedBox(height: 12),

                    // 1. Worker Selector
                    DropdownButtonFormField<String>(
                      value: workerId,
                      decoration: const InputDecoration(labelText: 'Worker / தொழிலாளி', prefixIcon: Icon(Icons.person_outline, size: 20)),
                      items: () {
                        final seen = <String>{};
                        return prod.workers
                            .where((w) => seen.add(w.id)) // Only unique IDs
                            .map((w) => DropdownMenuItem(value: w.id, child: Text(w.name)))
                            .toList();
                      }(),
                      onChanged: (v) => ss(() { 
                        workerId = v; 
                        currentItems.clear(); 
                      }),
                    ),
                    const SizedBox(height: 12),

                    // 2. Order Selector
                    DropdownButtonFormField<String>(
                      value: selectedOrderId,
                      decoration: const InputDecoration(labelText: 'Order / ஆர்டர்', prefixIcon: Icon(Icons.shopping_bag_outlined, size: 20)),
                      items: op.orders.map((o) => DropdownMenuItem(value: o.id, child: Text('${o.orderNo} - ${o.buyerName}'))).toList(),
                      onChanged: (v) => ss(() => selectedOrderId = v),
                    ),
                    const SizedBox(height: 12),

                    // Duplicate Check Warning
                    if (workerId != null && existingSalary == null)
                      FutureBuilder<bool>(
                        future: Future.value(prod.isSalaryDuplicate(workerId!, selectedWeek!['week'], selectedWeek!['year'])),
                        builder: (context, snapshot) {
                          if (snapshot.data == true) {
                            return Container(
                              padding: const EdgeInsets.all(8),
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.red.shade200)),
                              child: const Row(children: [
                                Icon(Icons.error_outline, color: Colors.red, size: 18),
                                SizedBox(width: 8),
                                Expanded(child: Text('Salary already exists for this worker in selected week!', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold))),
                              ]),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),

                    const Divider(),
                    const Text('Processes / வேலை விவரம்', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),

                    // Work Items List (Dynamic Rows)
                    ...currentItems.asMap().entries.map((entry) {
                      int idx = entry.key;
                      SalaryWorkItem item = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: AppColors.grey50, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.grey200)),
                        child: Row(children: [
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(item.processName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text('Rate: ₹${item.rate}', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ]),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 60,
                            child: TextField(
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 8), isCollapsed: true, hintText: 'pcs'),
                              autofocus: true,
                              onChanged: (v) => ss(() {
                                currentItems[idx] = SalaryWorkItem(processId: item.processId, processName: item.processName, rate: item.rate, pieces: int.tryParse(v) ?? 0);
                              }),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          Text('₹${item.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                          IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red, size: 20), onPressed: () => ss(() => currentItems.removeAt(idx))),
                        ]),
                      );
                    }).toList(),



                    // Add Process Button
                    if (workerId != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                        onPressed: () {
                          final w = prod.getWorker(workerId!);
                          final options = wp.processes.where((x) => w == null || w.skillIds.isEmpty || w.skillIds.contains(x.id)).toList();
                          _showProcessPicker(context, options, (id) {
                            final p = options.firstWhere((o) => o.id == id);
                            ss(() => currentItems.add(SalaryWorkItem(processId: p.id, processName: p.name, rate: p.rate, pieces: 0)));
                          });
                        },
                        icon: const Icon(Icons.add_circle_outline, size: 20),
                        label: const Text('Add Work / வேலை சேர்'),
                      ),

                    const Divider(),

                    // 4. OT Hours
                    Row(children: [
                      const Expanded(child: Text('Extra Time (OT Hours)', style: TextStyle(fontWeight: FontWeight.w600))),
                      SizedBox(
                        width: 80,
                        child: TextField(controller: otHoursCtrl, keyboardType: TextInputType.number, textAlign: TextAlign.right, decoration: const InputDecoration(hintText: '0'), onChanged: (_) => ss(() {})),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // Calculation Summary Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(12)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _salaryRowSummary('Base Work Total', '₹${baseSalary.toStringAsFixed(0)}', color: Colors.white70),
                        if (otH > 0) _salaryRowSummary('OT Amount (${otH}h x ₹${otR})', '₹${(otH * otR).toStringAsFixed(0)}', color: Colors.white70),
                        const Divider(color: Colors.white24, height: 16),
                        _salaryRowSummary('Total Earned', '₹${totalEarned.toStringAsFixed(0)}', isBold: true, color: Colors.white, fontSize: 16),
                      ]),
                    ),

                    const SizedBox(height: 14),
                    TextField(controller: paidCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Paid Amount (₹) / செலுத்திய தொகை', prefixIcon: Icon(Icons.currency_rupee, size: 18))),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final saved = _saveSalary(context, ctx, prod, ss, workerId, selectedWeek!, selectedOrderId, currentItems, otHoursCtrl, otRateCtrl, paidCtrl, existingSalaryId: existingSalary?.id);
                              if (saved) Navigator.pop(ctx);
                            },
                            icon: const Icon(Icons.save_rounded),
                            label: const Text('Save & Close'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 50), 
                              backgroundColor: Colors.black, 
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final saved = _saveSalary(context, ctx, prod, ss, workerId, selectedWeek!, selectedOrderId, currentItems, otHoursCtrl, otRateCtrl, paidCtrl, existingSalaryId: existingSalary?.id);
                              if (saved) {
                                // Clear worker specific fields but keep week and order
                                ss(() {
                                  workerId = null;
                                  currentItems.clear();
                                  paidCtrl.clear();
                                  otHoursCtrl.text = '0';
                                });
                              }
                            },
                            icon: const Icon(Icons.add_task_rounded),
                            label: const Text('Save & Add Another'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 50), 
                              backgroundColor: AppColors.primary, 
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showProcessPicker(BuildContext context, List<ProcessRateModel> options, Function(String) onSelect) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Process', style: TextStyle(fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: options.length,
            separatorBuilder: (_, __) => const Divider(),
            itemBuilder: (ctx2, i) {
              final p = options[i];
              return ListTile(
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Rate: ₹${p.rate.toStringAsFixed(2)}'),
                onTap: () { onSelect(p.id); Navigator.pop(ctx); },
              );
            },
          ),
        ),
      ),
    );
  }

  bool _saveSalary(
    BuildContext context, 
    BuildContext modalCtx,
    ProductionProvider prod,
    StateSetter ss,
    String? workerId,
    Map<String, dynamic> selectedWeek,
    String? selectedOrderId,
    List<SalaryWorkItem> currentItems,
    TextEditingController otHoursCtrl,
    TextEditingController otRateCtrl,
    TextEditingController paidCtrl,
    {String? existingSalaryId}
  ) {
    if (workerId == null || currentItems.isEmpty) {
      ScaffoldMessenger.of(modalCtx).showSnackBar(const SnackBar(content: Text('Select worker and add at least one work item!')));
      return false;
    }

    // Only check for duplicate if it's a NEW record
    if (existingSalaryId == null && prod.isSalaryDuplicate(workerId, selectedWeek['week'], selectedWeek['year'])) {
      ScaffoldMessenger.of(modalCtx).showSnackBar(const SnackBar(content: Text('Error: Salary record already exists for this week!'), backgroundColor: Colors.red));
      return false;
    }

    final w = prod.getWorker(workerId)!;
    final otH = double.tryParse(otHoursCtrl.text) ?? 0;
    final otR = double.tryParse(otRateCtrl.text) ?? 50;
    final baseSalary = currentItems.fold(0.0, (s, i) => s + i.amount);
    final totalEarned = baseSalary + (otH * otR);

    final salaryData = SalaryModel(
      id: existingSalaryId ?? const Uuid().v4(), 
      workerId: workerId, 
      workerName: w.name,
      month: selectedWeek['start'].month, 
      year: selectedWeek['year'],
      weekNumber: selectedWeek['week'],
      weekStartDate: selectedWeek['start'],
      weekEndDate: selectedWeek['end'],
      type: 'piece_rate', 
      workItems: List.from(currentItems),
      otHours: otH, 
      otRate: otR, 
      orderId: selectedOrderId,
      totalSalary: totalEarned,
      paidAmount: double.tryParse(paidCtrl.text) ?? totalEarned,
      createdAt: DateTime.now(),
    );

    if (existingSalaryId != null) {
      prod.updateSalary(salaryData);
    } else {
      prod.addSalary(salaryData);
    }
    
    PdfService.generateSalarySlip(context, salaryData);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(existingSalaryId != null ? 'Updated & PDF generated!' : 'Saved & PDF generated!')));
    return true;
  }

  Widget _salaryRowSummary(String label, String value, {bool isBold = false, Color color = Colors.black, double fontSize = 13}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        Text(value, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}
