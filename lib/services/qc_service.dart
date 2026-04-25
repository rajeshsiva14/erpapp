import '../models/qc_model.dart';
import '../models/packing_model.dart';
import '../models/dispatch_model.dart';
import '../models/expense_model.dart';
import '../models/salary_model.dart';

class QcService {
  Future<List<QcModel>> getQcItems() async => [];
  Future<void> addQc(QcModel q) async {}
  Future<void> updateQc(QcModel q) async {}
}

class PackingService {
  Future<List<PackingModel>> getPackings() async => [];
  Future<void> addPacking(PackingModel p) async {}
}

class DispatchService {
  Future<List<DispatchModel>> getDispatches() async => [];
  Future<void> addDispatch(DispatchModel d) async {}
}

class ExpenseService {
  Future<List<ExpenseModel>> getExpenses() async => [];
  Future<void> addExpense(ExpenseModel e) async {}
  Future<void> updateExpense(ExpenseModel e) async {}
  Future<void> deleteExpense(String id) async {}
}

class SalaryService {
  Future<List<SalaryModel>> getSalaries() async => [];
  Future<void> addSalary(SalaryModel s) async {}
  Future<void> updateSalary(SalaryModel s) async {}
}
