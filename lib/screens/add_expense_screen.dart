import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_form.dart';

class AddExpenseScreen extends StatelessWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  Widget build(BuildContext context) {
    final isEditing = expense != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ExpenseForm(
          initialExpense: expense,
          onSubmit: (amount, category, date, description) async {
            final provider = context.read<ExpenseProvider>();
            if (isEditing) {
              await provider.updateExpense(
                expense!.copyWith(
                  amount: amount,
                  category: category,
                  date: date,
                  description: description,
                ),
              );
            } else {
              await provider.addExpense(
                Expense(
                  amount: amount,
                  category: category,
                  date: date,
                  description: description,
                ),
              );
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isEditing
                        ? 'Expense updated successfully'
                        : 'Expense added successfully',
                  ),
                  behavior: SnackBarBehavior.floating,
                ),
              );
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }
}
