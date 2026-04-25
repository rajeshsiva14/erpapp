import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/colors.dart';
import '../../config/constants.dart';
import '../../providers/locale_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/production_provider.dart';
import '../../widgets/common/app_drawer.dart';
import '../../widgets/common/ui_components.dart';
import '../../widgets/common/app_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _testFirebaseConnection(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Testing Firebase connection...'),
          ],
        ),
      ),
    );

    try {
      final firestore = FirebaseFirestore.instance;

      // Test 1: Try to read from test collection
      final testDoc = await firestore
          .collection('test_connection')
          .doc('status')
          .get();

      String message = '✅ Firebase connected successfully!\n\n';

      if (testDoc.exists) {
        message += '• Database exists and is accessible\n';
      } else {
        // Create test document
        await firestore.collection('test_connection').doc('status').set({
          'connected': true,
          'timestamp': FieldValue.serverTimestamp(),
          'message': 'Firebase connection test successful',
        });
        message += '• Test document created successfully\n';
      }

      // Test 2: Check if our collections exist
      final collections = ['fabrics', 'bundles', 'workers', 'orders'];
      for (final collection in collections) {
        try {
          final snapshot = await firestore
              .collection(collection)
              .limit(1)
              .get();
          if (snapshot.docs.isNotEmpty) {
            message += '• $collection collection exists with data\n';
          } else {
            message += '• $collection collection exists (empty)\n';
          }
        } catch (e) {
          message += '• $collection collection: Error - $e\n';
        }
      }

      Navigator.of(context).pop(); // Close loading dialog

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Firebase Connection Test'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      Navigator.of(context).pop(); // Close loading dialog

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Firebase Connection Failed'),
          content: Text(
            '❌ Error: $e\n\nPlease check:\n• Firebase project configuration\n• Firestore database is enabled\n• Internet connection\n• Firebase security rules',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final orders = context.watch<OrderProvider>();
    final prod = context.watch<ProductionProvider>();

    // Load data if not loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (orders.orders.isEmpty) {
        orders.loadBuyers();
        orders.loadOrders();
      }
    });

    final bestWorker = prod.getBestWorker();
    final slowProcess = prod.getSlowProcess();
    final rejectionPct = prod.getOverallRejectionPercent();
    final wip = prod.wipByStage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 40, width: 40, errorBuilder: (_, __, ___) => const Icon(Icons.factory)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.t('Dashboard', 'டாஷ்போர்டு'),
                  style: Theme.of(
                    context,
                  ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  loc.t('Overview', 'அவலோகனம்'),
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_done_outlined),
            tooltip: 'Test Firebase Connection',
            onPressed: () => _testFirebaseConnection(context),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(currentRoute: '/dashboard'),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // KPI Grid
              SectionHeader(title: 'Key Metrics', titleTa: 'முக்கிய அளவீடுகள்'),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  StatTile(
                    label: 'Total Orders',
                    labelTa: 'மொத்த ஆர்டர்',
                    value: '${orders.totalOrders}',
                    icon: Icons.assignment_rounded,
                    gradient: AppColors.gradientBlack,
                  ),
                  StatTile(
                    label: 'In Production',
                    labelTa: 'உற்பத்தியில்',
                    value: '${orders.inProductionOrders}',
                    icon: Icons.precision_manufacturing_rounded,
                    gradient: AppColors.gradientGold,
                  ),
                  StatTile(
                    label: 'Workers',
                    labelTa: 'தொழிலாளர்கள்',
                    value: '${prod.workers.length}',
                    icon: Icons.badge_rounded,
                    gradient: AppColors.gradientGrey,
                  ),
                  StatTile(
                    label: 'Total Qty',
                    labelTa: 'மொத்த அளவு',
                    value: '${orders.totalQty}',
                    icon: Icons.inventory_rounded,
                    gradient: AppColors.gradientBlue,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Order Status
              SectionHeader(
                title: 'Order Status',
                titleTa: 'ஆர்டர் நிலை',
                trailing: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/orders'),
                  child: const Text('View All'),
                ),
              ),
              AppCard(
                child: Column(
                  children: [
                    _statusRow(
                      context,
                      'Planned',
                      'திட்டமிட்டது',
                      orders.plannedOrders,
                      orders.totalOrders,
                      AppColors.statusPlanned,
                    ),
                    const Divider(height: 16),
                    _statusRow(
                      context,
                      'In Production',
                      'உற்பத்தியில்',
                      orders.inProductionOrders,
                      orders.totalOrders,
                      AppColors.statusProduction,
                    ),
                    const Divider(height: 16),
                    _statusRow(
                      context,
                      'Completed',
                      'முடிந்தது',
                      orders.completedOrders,
                      orders.totalOrders,
                      AppColors.statusCompleted,
                    ),
                    const Divider(height: 16),
                    _statusRow(
                      context,
                      'Dispatched',
                      'அனுப்பியது',
                      orders.dispatchedOrders,
                      orders.totalOrders,
                      AppColors.statusDispatched,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Stock overview
              SectionHeader(
                title: 'Fabric Stock',
                titleTa: 'துணி கையிருப்பு',
                trailing: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/stock'),
                  child: const Text('View'),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _stockCard(
                      context,
                      'Total',
                      'மொத்தம்',
                      '${prod.totalFabricMeter.toStringAsFixed(0)} m',
                      AppColors.grey900,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _stockCard(
                      context,
                      'Available',
                      'கிடைக்கும்',
                      '${prod.availableFabricMeter.toStringAsFixed(0)} m',
                      AppColors.statusCompleted,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // WIP Pipeline
              SectionHeader(
                title: 'WIP – Stitching Pipeline',
                titleTa: 'தையல் பைப்லைன்',
              ),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: wip.isEmpty
                      ? [
                          Center(
                            child: Text(
                              'No active bundles',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ]
                      : wip.entries.map((e) {
                          final procName =
                              AppConstants.stitchingProcessNames[e.key] ??
                              e.key;
                          final procNameTa =
                              AppConstants.stitchingProcessNamesTamil[e.key] ??
                              e.key;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          procName,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                            fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                                          ),
                                        ),
                                        Text(
                                          procNameTa,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textMuted,
                                            fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.grey900,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${e.value} pcs',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: e.value / 200,
                                    backgroundColor: AppColors.grey100,
                                    color: AppColors.primary,
                                    minHeight: 6,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // Smart Insights
              SectionHeader(
                title: 'Smart Insights',
                titleTa: 'ஸ்மார்ட் நுண்ணறிவு',
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _insightCard(
                    context,
                    Icons.emoji_events_rounded,
                    'Best Worker',
                    'சிறந்த தொழிலாளி',
                    bestWorker?.name ?? '—',
                    AppColors.gradientGold,
                  ),
                  _insightCard(
                    context,
                    Icons.timer_outlined,
                    'Slow Process',
                    'மெதுவான செயல்',
                    AppConstants.stitchingProcessNames[slowProcess] ?? '—',
                    AppColors.gradientGrey,
                  ),
                  _insightCard(
                    context,
                    Icons.do_not_disturb_on_rounded,
                    'Rejection %',
                    'நிராகரிப்பு %',
                    '${rejectionPct.toStringAsFixed(1)}%',
                    rejectionPct > 5
                        ? AppColors.gradientRed
                        : AppColors.gradientGreen,
                  ),
                  _insightCard(
                    context,
                    Icons.content_cut_rounded,
                    'Bundles Active',
                    'செயல் மூட்டைகள்',
                    '${prod.bundles.length}',
                    AppColors.gradientBlack,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Expense overview
              SectionHeader(
                title: 'Expenses This Month',
                titleTa: 'இம்மாத செலவுகள்',
              ),
              GradientCard(
                gradient: AppColors.gradientBlack,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Expenses / மொத்த செலவு',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                          Text(
                            '₹${prod.totalExpenses.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/expenses'),
                      child: const Text(
                        'Details',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusRow(
    BuildContext context,
    String label,
    String labelTa,
    int count,
    int total,
    Color color,
  ) {
    final pct = total > 0 ? count / total : 0.0;
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
              Text(
                labelTa,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textMuted,
                  fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
                ),
              ),
            ],
          ),
        ),
        Text(
          '$count',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: AppColors.grey100,
              color: color,
              minHeight: 6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _stockCard(
    BuildContext context,
    String label,
    String labelTa,
    String value,
    Color color,
  ) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          Text(
            labelTa,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _insightCard(
    BuildContext context,
    IconData icon,
    String label,
    String labelTa,
    String value,
    List<Color> gradient,
  ) {
    return GradientCard(
      gradient: gradient,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white70, size: 22),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
          Text(
            labelTa,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white54,
              fontFamilyFallback: ['Noto Sans Tamil', 'sans-serif'],
            ),
          ),
        ],
      ),
    );
  }
}
