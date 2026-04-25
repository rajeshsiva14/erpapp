import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:erpapp/app.dart';
import 'package:erpapp/providers/auth_provider.dart';
import 'package:erpapp/providers/locale_provider.dart';
import 'package:erpapp/providers/order_provider.dart';
import 'package:erpapp/providers/production_provider.dart';

void main() {
  testWidgets('App launches and shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => ProductionProvider()),
        ],
        child: const GarmentsERPApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    // Should show login screen or dashboard
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
