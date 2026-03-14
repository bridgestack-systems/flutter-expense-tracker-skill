import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../widgets/category_pie_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        final month = provider.selectedMonth;
        final spendingByCategory = provider.spendingByCategory;
        final total = provider.totalAmount;
        final expenses = provider.currentMonthExpenses;

        // Build monthly breakdown for last 6 months
        final monthlyTotals = _getMonthlyTotals(provider.expenses);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Analytics'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Month navigator
                Card(
                  elevation: 0,
                  color: colorScheme.primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.chevron_left),
                          onPressed: provider.previousMonth,
                        ),
                        Column(
                          children: [
                            Text(
                              DateFormat('MMMM yyyy').format(month),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              'Total: \$${total.toStringAsFixed(2)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer
                                    .withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right),
                          onPressed: provider.nextMonth,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Pie chart section
                Text(
                  'Spending by Category',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  color: colorScheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      height: spendingByCategory.isEmpty ? 120 : 380,
                      child: CategoryPieChart(
                        spendingByCategory: spendingByCategory,
                        totalAmount: total,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Category breakdown list
                if (spendingByCategory.isNotEmpty) ...[
                  Text(
                    'Category Breakdown',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ExpenseCategory.values
                      .where((c) => spendingByCategory.containsKey(c))
                      .map((category) {
                    final amount = spendingByCategory[category]!;
                    final pct = total > 0 ? amount / total : 0.0;
                    return _CategoryRow(
                      category: category,
                      amount: amount,
                      percentage: pct,
                    );
                  }),
                  const SizedBox(height: 20),
                ],

                // Monthly history
                if (monthlyTotals.isNotEmpty) ...[
                  Text(
                    'Monthly History',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    color: colorScheme.surfaceContainerLow,
                    child: Column(
                      children: monthlyTotals.entries.map((entry) {
                        final maxVal = monthlyTotals.values
                            .reduce((a, b) => a > b ? a : b);
                        final barPct =
                            maxVal > 0 ? entry.value / maxVal : 0.0;
                        return _MonthlyBarRow(
                          label: entry.key,
                          amount: entry.value,
                          barPercent: barPct,
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, double> _getMonthlyTotals(List<dynamic> allExpenses) {
    final now = DateTime.now();
    final result = <String, double>{};
    for (int i = 5; i >= 0; i--) {
      final date = DateTime(now.year, now.month - i, 1);
      final key = DateFormat('MMM yy').format(date);
      final monthTotal = allExpenses
          .where(
            (e) =>
                (e as dynamic).date.year == date.year &&
                (e as dynamic).date.month == date.month,
          )
          .fold<double>(0.0, (sum, e) => sum + (e as dynamic).amount);
      if (monthTotal > 0) result[key] = monthTotal;
    }
    return result;
  }
}

class _CategoryRow extends StatelessWidget {
  final ExpenseCategory category;
  final double amount;
  final double percentage;

  const _CategoryRow({
    required this.category,
    required this.amount,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: theme.colorScheme.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: category.color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(category.icon, color: category.color, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    category.label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '\$${amount.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: category.color,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${(percentage * 100).toStringAsFixed(1)}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: category.color.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(category.color),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyBarRow extends StatelessWidget {
  final String label;
  final double amount;
  final double barPercent;

  const _MonthlyBarRow({
    required this.label,
    required this.amount,
    required this.barPercent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: barPercent,
                minHeight: 10,
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 72,
            child: Text(
              '\$${amount.toStringAsFixed(0)}',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
