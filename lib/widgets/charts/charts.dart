import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/colors.dart';

// ─── Production Bar Chart ─────────────────────────────────────────────────────
class ProductionChart extends StatelessWidget {
  final Map<String, int> data; // processName → qty
  final String title;
  final String titleTa;

  const ProductionChart({
    super.key,
    required this.data,
    this.title = 'Production Output',
    this.titleTa = 'உற்பத்தி விளைச்சல்',
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final entries = data.entries.toList();
    final maxY = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        Text(titleTa, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 12),
        SizedBox(
          height: 160,
          child: BarChart(
            BarChartData(
              maxY: maxY * 1.2,
              barGroups: entries.asMap().entries.map((e) => BarChartGroupData(
                x: e.key,
                barRods: [BarChartRodData(
                  toY: e.value.value.toDouble(),
                  color: AppColors.primary,
                  width: 14,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                )],
              )).toList(),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    if (idx < 0 || idx >= entries.length) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(entries[idx].key.split('_').first, style: const TextStyle(fontSize: 8)),
                    );
                  },
                  reservedSize: 24,
                )),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Order Status Pie Chart ───────────────────────────────────────────────────
class OrderStatusChart extends StatelessWidget {
  final int planned;
  final int inProduction;
  final int completed;
  final int dispatched;

  const OrderStatusChart({
    super.key,
    required this.planned,
    required this.inProduction,
    required this.completed,
    required this.dispatched,
  });

  @override
  Widget build(BuildContext context) {
    final total = planned + inProduction + completed + dispatched;
    if (total == 0) return const SizedBox.shrink();

    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections: [
                  if (planned > 0) PieChartSectionData(value: planned.toDouble(), color: AppColors.statusPlanned, title: '', radius: 40),
                  if (inProduction > 0) PieChartSectionData(value: inProduction.toDouble(), color: AppColors.statusProduction, title: '', radius: 40),
                  if (completed > 0) PieChartSectionData(value: completed.toDouble(), color: AppColors.statusCompleted, title: '', radius: 40),
                  if (dispatched > 0) PieChartSectionData(value: dispatched.toDouble(), color: AppColors.statusDispatched, title: '', radius: 40),
                ],
                sectionsSpace: 2,
                centerSpaceRadius: 36,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _legend('Planned', 'திட்டம்', AppColors.statusPlanned, planned),
              _legend('Production', 'உற்பத்தி', AppColors.statusProduction, inProduction),
              _legend('Completed', 'முடிந்தது', AppColors.statusCompleted, completed),
              _legend('Dispatched', 'அனுப்பியது', AppColors.statusDispatched, dispatched),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, String labelTa, Color color, int count) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text('$label ($count)', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
    ]),
  );
}

// ─── Expense Donut Chart ──────────────────────────────────────────────────────
class ExpenseChart extends StatelessWidget {
  final Map<String, double> data; // type → amount

  const ExpenseChart({super.key, required this.data});

  static const _colors = [
    Color(0xFF1A1A1A), Color(0xFF6B6B6B), Color(0xFFBFAB52),
    Color(0xFF4CAF50), Color(0xFF2196F3), Color(0xFFFF5722),
    Color(0xFF9C27B0), Color(0xFFFF9800), Color(0xFF00BCD4),
  ];

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();
    final entries = data.entries.toList();

    return SizedBox(
      height: 160,
      child: Row(
        children: [
          Expanded(
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((e) => PieChartSectionData(
                  value: e.value.value,
                  color: _colors[e.key % _colors.length],
                  title: '',
                  radius: 40,
                )).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 36,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.asMap().entries.take(5).map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: _colors[e.key % _colors.length], shape: BoxShape.circle)),
                const SizedBox(width: 5),
                Text('${e.value.key}: ₹${e.value.value.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 10)),
              ]),
            )).toList(),
          ),
        ],
      ),
    );
  }
}
