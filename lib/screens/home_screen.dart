import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../models/upcoming_expense.dart';
import '../services/expense_storage.dart';
import '../utils/expense_calculations.dart';
import '../utils/expense_display.dart';
import '../widgets/add_expense_sheet.dart';
import '../widgets/app_section_card.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/expense_tile.dart';
import '../widgets/metric_card.dart';
import '../widgets/stat_chip.dart';
import 'upcoming_expenses_screen.dart';

class ExpenseHomeScreen extends StatefulWidget {
  const ExpenseHomeScreen({super.key, this.storage = const ExpenseStorage()});

  final ExpenseStorage storage;

  @override
  State<ExpenseHomeScreen> createState() => _ExpenseHomeScreenState();
}

class _ExpenseHomeScreenState extends State<ExpenseHomeScreen> {
  final List<ExpenseEntry> _expenses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final expenses = await widget.storage.loadExpenses();
    if (!mounted) {
      return;
    }

    setState(() {
      _expenses
        ..clear()
        ..addAll(expenses);
      _isLoading = false;
    });
  }

  Future<void> _persistExpenses() async {
    await widget.storage.saveExpenses(_expenses);
  }

  Future<void> _openAddExpenseSheet() async {
    final newExpense = await showModalBottomSheet<ExpenseEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseSheet(),
    );

    if (newExpense == null) {
      return;
    }

    setState(() {
      _expenses.insert(0, newExpense);
    });
    await _persistExpenses();
  }

  void _openUpcomingPage(List<UpcomingExpense> upcoming) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UpcomingExpensesScreen(upcoming: upcoming),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    final now = DateTime.now();
    final monthTotalValue = monthlyTotal(_expenses, now);
    final recurringValue = monthlyRecurringCommitment(_expenses);
    final upcoming = upcomingExpenses(_expenses, from: now, windowInDays: 30);
    final previewUpcoming = upcoming.take(3).toList();
    final isEmpty = _expenses.isEmpty;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpenseFab'),
        onPressed: _openAddExpenseSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add expense'),
      ),
      body: Stack(
        children: [
          const _BackdropDecor(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroBanner(
                    totalValue: formatNaira(monthTotalValue),
                    recurringValue: formatNaira(recurringValue),
                    entries: '${_expenses.length}',
                    categories: '${categoryCount(_expenses)}',
                    onAddExpense: _openAddExpenseSheet,
                    onViewUpcoming: () => _openUpcomingPage(upcoming),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: MetricCard(
                          title: 'This month',
                          value: formatNaira(monthTotalValue),
                          subtitle: 'Scheduled spend for the current month',
                          gradient: const LinearGradient(
                            colors: [AppColors.ink, Color(0xFF29415E)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MetricCard(
                          title: 'Recurring',
                          value: formatNaira(recurringValue),
                          subtitle: 'Monthly equivalent of repeat expenses',
                          gradient: const LinearGradient(
                            colors: [AppColors.coral, AppColors.gold],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
                    ],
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
                    title: 'Upcoming window',
                    subtitle: 'The next 30 days at a glance',
                    trailing: TextButton(
                      key: const Key('openUpcomingPageButton'),
                      onPressed: () => _openUpcomingPage(upcoming),
                      child: const Text('See all'),
                    ),
                    child: upcoming.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.event_busy_outlined,
                            title: 'Nothing scheduled',
                            message:
                                'Once you add recurring or future one-time expenses, they will show up here.',
                            compact: true,
                          )
                        : Column(
                            children: previewUpcoming
                                .map(
                                  (item) => ExpenseTile(
                                    entry: item.entry,
                                    date: item.date,
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                  const SizedBox(height: 18),
                  AppSectionCard(
                    title: 'Saved expenses',
                    subtitle: 'Every one-time and recurring item on this phone',
                    child: _expenses.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.inbox_outlined,
                            title: 'No saved expenses',
                            message:
                                'Tap Add expense to create a one-time, weekly, biweekly, monthly, or yearly expense.',
                            compact: true,
                          )
                        : Column(
                            children: _expenses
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
    required this.entries,
    required this.categories,
    required this.onAddExpense,
    required this.onViewUpcoming,
  });

  final String totalValue;
  final String recurringValue;
  final String entries;
  final String categories;
  final VoidCallback onAddExpense;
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
                      'Track spending in naira, stay ahead of recurring bills, and keep every expense saved on-device.',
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
              StatChip(label: 'Entries', value: entries),
              StatChip(label: 'Categories', value: categories),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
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
                onPressed: onViewUpcoming,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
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
