import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../database/database_helper.dart';

class ExpenseProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();

  List<Expense> _expenses = [];
  bool _isLoading = false;
  DateTime _selectedMonth = DateTime.now();

  List<Expense> get expenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  DateTime get selectedMonth => _selectedMonth;

  List<Expense> get currentMonthExpenses {
    return _expenses
        .where(
          (e) =>
              e.date.year == _selectedMonth.year &&
              e.date.month == _selectedMonth.month,
        )
        .toList();
  }

  double get totalAmount =>
      currentMonthExpenses.fold(0.0, (sum, e) => sum + e.amount);

  Map<ExpenseCategory, double> get spendingByCategory {
    final map = <ExpenseCategory, double>{};
    for (final expense in currentMonthExpenses) {
      map[expense.category] = (map[expense.category] ?? 0) + expense.amount;
    }
    return map;
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();
    try {
      _expenses = await _db.getAllExpenses();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addExpense(Expense expense) async {
    final id = await _db.insertExpense(expense);
    _expenses.insert(0, expense.copyWith(id: id));
    _expenses.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      _expenses.sort((a, b) => b.date.compareTo(a.date));
    }
    notifyListeners();
  }

  Future<void> deleteExpense(int id) async {
    await _db.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void setSelectedMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void previousMonth() {
    setSelectedMonth(
      DateTime(_selectedMonth.year, _selectedMonth.month - 1),
    );
  }

  void nextMonth() {
    final next = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    if (next.isBefore(DateTime.now().add(const Duration(days: 1)))) {
      setSelectedMonth(next);
    }
  }
}
