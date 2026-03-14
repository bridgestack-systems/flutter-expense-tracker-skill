import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/providers/expense_provider.dart';

void main() {
  group('Expense model', () {
    test('toMap and fromMap roundtrip', () {
      final expense = Expense(
        id: 1,
        amount: 42.50,
        category: ExpenseCategory.food,
        date: DateTime(2024, 3, 15),
        description: 'Lunch',
      );
      final map = expense.toMap();
      final restored = Expense.fromMap(map);

      expect(restored.id, expense.id);
      expect(restored.amount, expense.amount);
      expect(restored.category, expense.category);
      expect(restored.description, expense.description);
    });

    test('copyWith overrides fields', () {
      final original = Expense(
        amount: 10.0,
        category: ExpenseCategory.food,
        date: DateTime(2024, 1, 1),
        description: 'Coffee',
      );
      final updated = original.copyWith(amount: 20.0, category: ExpenseCategory.bills);

      expect(updated.amount, 20.0);
      expect(updated.category, ExpenseCategory.bills);
      expect(updated.description, original.description);
    });

    test('category fromString handles unknown value', () {
      final cat = ExpenseCategoryExtension.fromString('unknown_value');
      expect(cat, ExpenseCategory.other);
    });
  });

  group('ExpenseCategory extension', () {
    test('all categories have labels', () {
      for (final cat in ExpenseCategory.values) {
        expect(cat.label.isNotEmpty, true);
      }
    });

    test('all categories have icons', () {
      for (final cat in ExpenseCategory.values) {
        expect(cat.icon, isNotNull);
      }
    });

    test('all categories have colors', () {
      for (final cat in ExpenseCategory.values) {
        expect(cat.color, isNotNull);
      }
    });
  });

  group('ExpenseProvider', () {
    late ExpenseProvider provider;

    setUp(() {
      provider = ExpenseProvider();
    });

    test('initial state is empty', () {
      expect(provider.expenses, isEmpty);
      expect(provider.totalAmount, 0.0);
      expect(provider.isLoading, false);
    });

    test('selectedMonth defaults to current month', () {
      final now = DateTime.now();
      expect(provider.selectedMonth.year, now.year);
      expect(provider.selectedMonth.month, now.month);
    });

    test('spendingByCategory is empty with no expenses', () {
      expect(provider.spendingByCategory, isEmpty);
    });
  });
}
