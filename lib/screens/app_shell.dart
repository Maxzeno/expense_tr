import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../models/upcoming_expense.dart';
import '../services/expense_export_service.dart';
import '../services/expense_storage.dart';
import '../utils/expense_calculations.dart';
import '../widgets/add_expense_sheet.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'upcoming_expenses_screen.dart';

class ExpenseAppShell extends StatefulWidget {
  const ExpenseAppShell({
    super.key,
    this.storage = const ExpenseStorage(),
    this.exportService = const ExpenseExportService(),
  });

  final ExpenseStorage storage;
  final ExpenseExportService exportService;

  @override
  State<ExpenseAppShell> createState() => _ExpenseAppShellState();
}

class _ExpenseAppShellState extends State<ExpenseAppShell> {
  final List<ExpenseEntry> _expenses = [];
  bool _isLoading = true;
  int _currentIndex = 0;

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

  Future<void> _editExpense(ExpenseEntry expense) async {
    final updatedExpense = await showModalBottomSheet<ExpenseEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddExpenseSheet(
        initialExpense: expense,
        sheetTitle: 'Edit expense',
        sheetDescription:
            'Update the details for this saved expense on this device.',
        submitLabel: 'Update expense',
      ),
    );

    if (updatedExpense == null) {
      return;
    }

    setState(() {
      final index = _expenses.indexWhere((item) => item.id == expense.id);
      if (index != -1) {
        _expenses[index] = updatedExpense;
      }
    });
    await _persistExpenses();
  }

  Future<void> _deleteExpense(ExpenseEntry expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text(
          'Remove ${expense.title} from this device? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) {
      return;
    }

    setState(() {
      _expenses.removeWhere((item) => item.id == expense.id);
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

  Future<void> _exportCsv() async {
    await widget.exportService.exportCsv(_expenses);
  }

  Future<void> _exportPdf() async {
    await widget.exportService.exportPdf(_expenses);
  }

  Future<void> _clearAllExpenses() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all expenses?'),
        content: const Text(
          'This removes every saved expense from this device. Export first if you want a backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );

    if (shouldClear != true) {
      return;
    }

    setState(() {
      _expenses.clear();
    });
    await widget.storage.clearExpenses();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Local expense data cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final upcoming = upcomingExpenses(
      _expenses,
      from: DateTime.now(),
      windowInDays: 30,
    );

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          ExpenseHomeScreen(
            expenses: _expenses,
            isLoading: _isLoading,
            onAddExpense: _openAddExpenseSheet,
            onViewUpcoming: () => _openUpcomingPage(upcoming),
            onEditExpense: _editExpense,
            onDeleteExpense: _deleteExpense,
          ),
          SettingsScreen(
            expenses: _expenses,
            isLoading: _isLoading,
            upcomingCount: upcoming.length,
            onExportCsv: _exportCsv,
            onExportPdf: _exportPdf,
            onClearData: _clearAllExpenses,
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _currentIndex,
        onSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    required this.currentIndex,
    required this.onSelected,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 28,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            _BottomNavItem(
              key: const Key('homeNavItem'),
              label: 'Home',
              icon: Icons.dashboard_rounded,
              selected: currentIndex == 0,
              onTap: () => onSelected(0),
            ),
            const SizedBox(width: 8),
            _BottomNavItem(
              key: const Key('settingsNavItem'),
              label: 'Settings',
              icon: Icons.tune_rounded,
              selected: currentIndex == 1,
              onTap: () => onSelected(1),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: selected ? Colors.white : AppColors.muted),
              const SizedBox(width: 10),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: selected ? Colors.white : AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
