import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/order_provider.dart';
import 'providers/production_provider.dart';
import 'providers/stock_provider.dart';
import 'providers/worker_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/report_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Lock to portrait for mobile optimization
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize providers and load data
  final authProvider = AuthProvider();
  final localeProvider = LocaleProvider();
  final orderProvider = OrderProvider();
  final productionProvider = ProductionProvider();
  final stockProvider = StockProvider();
  final workerProvider = WorkerProvider();
  final expenseProvider = ExpenseProvider();

  // Load data from Firestore
  await Future.wait([
    orderProvider.loadOrders(),
    orderProvider.loadBuyers(),
    productionProvider.loadAllData(),
    workerProvider.loadProcesses(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: localeProvider),
        ChangeNotifierProvider.value(value: orderProvider),
        ChangeNotifierProvider.value(value: productionProvider),
        ChangeNotifierProvider.value(value: stockProvider),
        ChangeNotifierProvider.value(value: workerProvider),
        ChangeNotifierProvider.value(value: expenseProvider),
        ProxyProvider4<
          OrderProvider,
          ProductionProvider,
          ExpenseProvider,
          StockProvider,
          ReportProvider
        >(
          update: (_, orders, production, expenses, stock, __) =>
              ReportProvider(
                orderProvider: orders,
                productionProvider: production,
                expenseProvider: expenses,
                stockProvider: stock,
              ),
        ),
      ],
      child: const GarmentsERPApp(),
    ),
  );
}
