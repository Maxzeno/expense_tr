import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../utils/expense_calculations.dart';
import '../utils/expense_display.dart';
import '../widgets/app_section_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/expense_tile.dart';
import '../widgets/stat_chip.dart';

class ExpenseHomeScreen extends StatelessWidget {
  const ExpenseHomeScreen({
    required this.expenses,
    required this.isLoading,
    required this.onAddExpense,
    required this.onViewUpcoming,
    super.key,
  });

  final List<ExpenseEntry> expenses;
  final bool isLoading;
  final Future<void> Function() onAddExpense;
  final VoidCallback onViewUpcoming;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    final now = DateTime.now();
    final monthTotalValue = monthlyTotal(expenses, now);
    final recurringValue = monthlyRecurringCommitment(expenses);
    final isEmpty = expenses.isEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const _BackdropDecor(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroBanner(
                    totalValue: formatNaira(monthTotalValue),
                    recurringValue: formatNaira(recurringValue),
                    categories: '${categoryCount(expenses)}',
                    onAddExpense: onAddExpense,
                    onViewUpcoming: onViewUpcoming,
                  ),
                  if (isEmpty) ...[
                    const SizedBox(height: 18),
                    const EmptyStateCard(
                      icon: Icons.spa_outlined,
                      title: 'No expenses yet',
                      message:
                          'Start with one bill, rent payment, or weekly spend. Your expenses stay saved on this device.',
                    ),
                  ],
                  const SizedBox(height: 18),
                  AppSectionCard(
                    title: 'Saved expenses',
                    subtitle: 'Every one-time and recurring item on this phone',
                    child: expenses.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.inbox_outlined,
                            title: 'No saved expenses',
                            message:
                                'Tap Add expense to create a one-time, weekly, biweekly, monthly, or yearly expense.',
                            compact: true,
                          )
                        : Column(
                            children: expenses
                                .map(
                                  (entry) => ExpenseTile(
                                    entry: entry,
                                    date:
                                        entry.nextOccurrenceFrom(now) ??
                                        entry.startDate,
                                    showNextLabel: true,
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({
    required this.totalValue,
    required this.recurringValue,
    required this.categories,
    required this.onAddExpense,
    required this.onViewUpcoming,
  });

  final String totalValue;
  final String recurringValue;
  final String categories;
  final Future<void> Function() onAddExpense;
  final VoidCallback onViewUpcoming;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.teal, AppColors.aqua, AppColors.gold],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(34),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 24,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expense Tracker',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineLarge?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Track your spending, stay ahead of recurring bills, and keep every expense saved on-device.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              StatChip(label: 'This month', value: totalValue),
              StatChip(label: 'Recurring', value: recurringValue),
              StatChip(label: 'Category', value: categories),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    key: const Key('addExpenseFab'),
                    onPressed: onAddExpense,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add expense'),
                  ),
                  OutlinedButton.icon(
                    key: const Key('openUpcomingPageButton'),
                    onPressed: onViewUpcoming,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_outward_rounded),
                    label: const Text('View upcoming'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BackdropDecor extends StatelessWidget {
  const _BackdropDecor();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -40,
          child: Container(
            width: 220,
            height: 220,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x1AF47A4D),
            ),
          ),
        ),
        Positioned(
          top: 260,
          left: -60,
          child: Container(
            width: 160,
            height: 160,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x1A0B6E6E),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          right: -30,
          child: Container(
            width: 150,
            height: 150,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x14F0B35A),
            ),
          ),
        ),
      ],
    );
  }
}
