import 'package:flutter/foundation.dart';
import '../models/expense_model.dart';
import '../models/salary_model.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<ExpenseModel> _expenses = [
    ExpenseModel(id: 'e1', type: 'eb', amount: 12500, description: 'April EB Bill', date: DateTime.now().subtract(const Duration(days: 5))),
    ExpenseModel(id: 'e2', type: 'thread', amount: 3200, description: 'Thread purchase - 40s white', date: DateTime.now().subtract(const Duration(days: 4))),
    ExpenseModel(id: 'e3', type: 'rent', amount: 25000, description: 'Factory rent - April', date: DateTime.now().subtract(const Duration(days: 10))),
    ExpenseModel(id: 'e4', type: 'button', amount: 1500, description: 'Buttons - 12mm white', date: DateTime.now().subtract(const Duration(days: 3))),
    ExpenseModel(id: 'e5', type: 'maintenance', amount: 4500, description: 'Machine service', date: DateTime.now().subtract(const Duration(days: 7))),
  ];

  final List<SalaryModel> _salaries = [];

  List<ExpenseModel> get expenses => List.unmodifiable(_expenses);
  List<SalaryModel> get salaries => List.unmodifiable(_salaries);

  double get totalExpenses => _expenses.fold(0, (s, e) => s + e.amount);
  double get totalSalaries => _salaries.fold(0, (s, sal) => s + sal.totalSalary);
  double get totalCost => totalExpenses + totalSalaries;

  // ── Expense types helper ──────────────────────────────────────────────────
  Map<String, double> get expenseByType {
    final Map<String, double> m = {};
    for (final e in _expenses) {
      m[e.type] = (m[e.type] ?? 0) + e.amount;
    }
    return m;
  }

  List<ExpenseModel> getExpensesByMonth(int month, int year) =>
      _expenses.where((e) => e.date.month == month && e.date.year == year).toList();

  // ── CRUD ──────────────────────────────────────────────────────────────────
  void addExpense(ExpenseModel e) { _expenses.add(e); notifyListeners(); }
  void updateExpense(ExpenseModel e) {
    final i = _expenses.indexWhere((ex) => ex.id == e.id);
    if (i != -1) { _expenses[i] = e; notifyListeners(); }
  }
  void deleteExpense(String id) { _expenses.removeWhere((e) => e.id == id); notifyListeners(); }

  void addSalary(SalaryModel s) { _salaries.add(s); notifyListeners(); }
  void updateSalary(SalaryModel s) {
    final i = _salaries.indexWhere((sal) => sal.id == s.id);
    if (i != -1) { _salaries[i] = s; notifyListeners(); }
  }
}
