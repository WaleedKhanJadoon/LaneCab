import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../domain/expense.dart';

class ExpenseService {
  final FlutterSecureStorage secureStorage;

  static const String _expensesKey = 'expenses';

  ExpenseService({required this.secureStorage});

  /// Get all expenses
  Future<List<Expense>> getExpenses() async {
    final json = await secureStorage.read(key: _expensesKey);
    if (json == null) return [];

    final List<dynamic> decoded = jsonDecode(json) as List<dynamic>;
    return decoded
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Add an expense
  Future<void> addExpense({
    required ExpenseCategory category,
    required double amount,
    required String description,
    String? receiptUrl,
  }) async {
    final expenses = await getExpenses();
    final newExpense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: category,
      amount: amount,
      description: description,
      date: DateTime.now(),
      receiptUrl: receiptUrl,
    );
    expenses.add(newExpense);
    await _saveExpenses(expenses);
  }

  /// Update an expense
  Future<void> updateExpense(Expense expense) async {
    final expenses = await getExpenses();
    final index = expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      expenses[index] = expense;
      await _saveExpenses(expenses);
    }
  }

  /// Delete an expense
  Future<void> deleteExpense(String id) async {
    final expenses = await getExpenses();
    expenses.removeWhere((e) => e.id == id);
    await _saveExpenses(expenses);
  }

  /// Get expenses for a date range
  Future<List<Expense>> getExpensesInRange({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final expenses = await getExpenses();
    return expenses.where((e) {
      return e.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          e.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  /// Get total expenses by category
  Future<Map<ExpenseCategory, double>> getExpensesByCategory() async {
    final expenses = await getExpenses();
    final Map<ExpenseCategory, double> result = {};
    for (final expense in expenses) {
      result[expense.category] =
          (result[expense.category] ?? 0) + expense.amount;
    }
    return result;
  }

  /// Get monthly expenses
  Future<double> getMonthlyExpenses({DateTime? month}) async {
    month ??= DateTime.now();
    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);
    final expenses =
        await getExpensesInRange(startDate: startDate, endDate: endDate);
    return expenses.fold<double>(0.0, (sum, e) => sum + e.amount);
  }

  /// Clear all expenses
  Future<void> clearExpenses() async {
    await secureStorage.delete(key: _expensesKey);
  }

  Future<void> _saveExpenses(List<Expense> expenses) async {
    final json = jsonEncode(expenses.map((e) => e.toJson()).toList());
    await secureStorage.write(key: _expensesKey, value: json);
  }
}
