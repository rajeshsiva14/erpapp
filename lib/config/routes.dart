import 'package:flutter/material.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/orders/order_list_screen.dart';
import '../screens/orders/order_form_screen.dart';
import '../screens/orders/order_detail_screen.dart';
import '../screens/buyers/buyers_bundles_screen.dart';
import '../screens/stock/stock_screen.dart';
import '../screens/stock/stock_overview_screen.dart';
import '../screens/stock/yarn_purchase_screen.dart';
import '../screens/stock/cut_panel_screen.dart';
import '../screens/planning/fabric_planning_screen.dart';
import '../screens/cutting/cutting_screen.dart';
import '../screens/bundles/bundle_screens.dart';
import '../screens/stitching/stitching_screen.dart';
import '../screens/stitching/stitching_dashboard_screen.dart';
import '../screens/qc/qc_screen.dart';
import '../screens/packing/packing_screen.dart';
import '../screens/dispatch/dispatch_screen.dart';
import '../screens/workers/workers_screen.dart';
import '../screens/expenses/expenses_screen.dart';
import '../screens/salary/salary_screen.dart';
import '../screens/salary/weekly_salary_report_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/reports/report_screens.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/production/production_dashboard_screen.dart';
import '../screens/admin/admin_panel_screen.dart';
import '../screens/billing/billing_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String admin = '/admin';
  // Orders
  static const String orders = '/orders';
  static const String orderAdd = '/orders/add';
  static const String orderDetail = '/orders/detail';
  // Buyers
  static const String buyers = '/buyers';
  // Stock
  static const String stock = '/stock';
  static const String stockFabric = '/stock/fabric';
  static const String stockYarn = '/stock/yarn';
  static const String stockPanels = '/stock/panels';
  // Planning
  static const String planning = '/planning';
  // Cutting
  static const String cutting = '/cutting';
  // Bundles
  static const String bundles = '/bundles';
  static const String bundleDetail = '/bundles/detail';
  // Stitching
  static const String stitching = '/stitching';
  static const String stitchingLogs = '/stitching/logs';
  // QC / Packing / Dispatch
  static const String qc = '/qc';
  static const String packing = '/packing';
  static const String dispatch = '/dispatch';
  // Workers / Expenses / Salary
  static const String workers = '/workers';
  static const String expenses = '/expenses';
  static const String salary = '/salary';
  static const String salaryWeekly = '/salary/weekly';
  static const String billing = '/billing';
  // Reports
  static const String reports = '/reports';
  static const String reportProduction = '/reports/production';
  static const String reportWorker = '/reports/worker';
  static const String reportStock = '/reports/stock';
  static const String reportProfit = '/reports/profit';
  static const String reportWip = '/reports/wip';
  // Production / Settings
  static const String production = '/production';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    dashboard: (_) => const DashboardScreen(),
    // Orders
    orders: (_) => const OrderListScreen(),
    orderAdd: (ctx) {
      final id = ModalRoute.of(ctx)?.settings.arguments as String?;
      return OrderFormScreen(orderId: id);
    },
    orderDetail: (ctx) {
      final id = ModalRoute.of(ctx)!.settings.arguments as String;
      return OrderDetailScreen(orderId: id);
    },
    // Buyers & Bundles
    buyers: (_) => const BuyersScreen(),
    bundles: (_) => const BundleListScreen(),
    bundleDetail: (ctx) {
      final id = ModalRoute.of(ctx)!.settings.arguments as String;
      return BundleDetailScreen(bundleId: id);
    },
    // Stock
    stock: (_) => const StockOverviewScreen(),
    stockFabric: (context) => const StockScreen(),
    stockYarn: (context) => const YarnPurchaseScreen(),
    stockPanels: (context) => const CutPanelScreen(),
    // Planning & Cutting
    planning: (_) => const FabricPlanningScreen(),
    cutting: (_) => const CuttingScreen(),
    // Stitching
    stitching: (_) => const StitchingDashboardScreen(),
    stitchingLogs: (_) => const StitchingScreen(),
    // QC / Packing / Dispatch
    qc: (_) => const QcScreen(),
    packing: (_) => const PackingScreen(),
    dispatch: (_) => const DispatchScreen(),
    // Workers / Expenses / Salary
    workers: (_) => const WorkersScreen(),
    expenses: (_) => const ExpensesScreen(),
    salary: (_) => const SalaryScreen(),
    salaryWeekly: (_) => const WeeklySalaryReportScreen(),
    billing: (_) => const BillingScreen(),
    // Reports
    reports: (_) => const ReportsScreen(),
    reportProduction: (_) => const ProductionReportScreen(),
    reportWorker: (_) => const WorkerReportScreen(),
    reportStock: (_) => const StockReportScreen(),
    reportProfit: (_) => const ProfitReportScreen(),
    reportWip: (_) => const WipReportScreen(),
    // Other
    production: (_) => const ProductionDashboardScreen(),
    settings: (_) => const SettingsScreen(),
    admin: (_) => const AdminPanelScreen(),
  };
}
