import 'package:flutter/material.dart';

void main() {
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0E7490),
      brightness: Brightness.light,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      theme: ThemeData(
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
          margin: EdgeInsets.zero,
        ),
      ),
      home: const ExpenseDashboard(),
    );
  }
}

enum ExpenseFrequency {
  oneTime('One time'),
  weekly('Weekly'),
  biweekly('Biweekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const ExpenseFrequency(this.label);

  final String label;

  bool get isRecurring => this != ExpenseFrequency.oneTime;
}

class ExpenseEntry {
  const ExpenseEntry({
    required this.title,
    required this.category,
    required this.amount,
    required this.startDate,
    required this.frequency,
  });

  final String title;
  final String category;
  final double amount;
  final DateTime startDate;
  final ExpenseFrequency frequency;

  DateTime? nextOccurrenceFrom(DateTime from) {
    if (!frequency.isRecurring) {
      return startDate.isBefore(_startOfDay(from)) ? null : startDate;
    }

    var next = startDate;
    final target = _startOfDay(from);
    while (next.isBefore(target)) {
      next = _advanceDate(next, frequency);
    }
    return next;
  }

  bool occursInMonth(DateTime month) {
    final monthStart = DateTime(month.year, month.month);
    final monthEnd = DateTime(month.year, month.month + 1);

    if (!frequency.isRecurring) {
      return !startDate.isBefore(monthStart) && startDate.isBefore(monthEnd);
    }

    var occurrence = startDate;
    while (occurrence.isBefore(monthEnd)) {
      if (!occurrence.isBefore(monthStart)) {
        return true;
      }
      occurrence = _advanceDate(occurrence, frequency);
    }
    return false;
  }

  int occurrencesInMonth(DateTime month) {
    final monthStart = DateTime(month.year, month.month);
    final monthEnd = DateTime(month.year, month.month + 1);

    if (!frequency.isRecurring) {
      return occursInMonth(month) ? 1 : 0;
    }

    var count = 0;
    var occurrence = startDate;
    while (occurrence.isBefore(monthEnd)) {
      if (!occurrence.isBefore(monthStart)) {
        count++;
      }
      occurrence = _advanceDate(occurrence, frequency);
    }
    return count;
  }
}

class ExpenseDashboard extends StatefulWidget {
  const ExpenseDashboard({super.key});

  @override
  State<ExpenseDashboard> createState() => _ExpenseDashboardState();
}

class _ExpenseDashboardState extends State<ExpenseDashboard> {
  final List<ExpenseEntry> _expenses = [
    ExpenseEntry(
      title: 'Rent',
      category: 'Housing',
      amount: 1450,
      startDate: DateTime.now().copyWith(day: 1),
      frequency: ExpenseFrequency.monthly,
    ),
    ExpenseEntry(
      title: 'Groceries',
      category: 'Food',
      amount: 95,
      startDate: DateTime.now().subtract(const Duration(days: 2)),
      frequency: ExpenseFrequency.weekly,
    ),
    ExpenseEntry(
      title: 'Streaming',
      category: 'Subscriptions',
      amount: 18,
      startDate: DateTime.now().copyWith(day: 8),
      frequency: ExpenseFrequency.monthly,
    ),
    ExpenseEntry(
      title: 'Car insurance',
      category: 'Transport',
      amount: 220,
      startDate: DateTime.now().copyWith(month: 7, day: 15),
      frequency: ExpenseFrequency.yearly,
    ),
    ExpenseEntry(
      title: 'Laptop repair',
      category: 'Unexpected',
      amount: 310,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      frequency: ExpenseFrequency.oneTime,
    ),
  ];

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
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthTotal = _monthlyTotal(now);
    final recurringTotal = _monthlyRecurringCommitment(now);
    final upcoming = _upcomingExpenses(now, windowInDays: 30);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpenseFab'),
        onPressed: _openAddExpenseSheet,
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Expense Tracker',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Track one-time purchases and recurring expenses without income planning.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFF526071),
                          ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: 'This month',
                            value: _formatCurrency(monthTotal),
                            accent: const Color(0xFF0F766E),
                            subtitle: 'Planned expense load',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SummaryCard(
                            title: 'Recurring',
                            value: _formatCurrency(recurringTotal),
                            accent: const Color(0xFFB45309),
                            subtitle: 'Monthly equivalent',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SummaryStrip(
                      items: [
                        SummaryStripItem(
                          label: 'Entries',
                          value: '${_expenses.length}',
                        ),
                        SummaryStripItem(
                          label: 'Upcoming 30d',
                          value: '${upcoming.length}',
                        ),
                        SummaryStripItem(
                          label: 'Categories',
                          value: '${_categoryCount()}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _SectionCard(
                  title: 'Upcoming expenses',
                  subtitle: 'Next 30 days',
                  child: upcoming.isEmpty
                      ? const EmptyState(message: 'No upcoming expenses yet.')
                      : Column(
                          children: upcoming
                              .map(
                                (item) => ExpenseTile(
                                  entry: item.entry,
                                  date: item.date,
                                ),
                              )
                              .toList(),
                        ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: _SectionCard(
                  title: 'All expenses',
                  subtitle: 'One-time and recurring',
                  child: Column(
                    children: _expenses
                        .map(
                          (entry) => ExpenseTile(
                            entry: entry,
                            date: entry.nextOccurrenceFrom(now) ?? entry.startDate,
                            showNextLabel: true,
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _categoryCount() => _expenses.map((expense) => expense.category).toSet().length;

  double _monthlyTotal(DateTime month) {
    return _expenses.fold<double>(
      0,
      (sum, entry) => sum + (entry.occurrencesInMonth(month) * entry.amount),
    );
  }

  double _monthlyRecurringCommitment(DateTime month) {
    return _expenses
        .where((entry) => entry.frequency.isRecurring)
        .fold<double>(
          0,
          (sum, entry) => sum + _monthlyEquivalent(entry, month),
        );
  }

  double _monthlyEquivalent(ExpenseEntry entry, DateTime month) {
    switch (entry.frequency) {
      case ExpenseFrequency.oneTime:
        return 0;
      case ExpenseFrequency.weekly:
        return entry.amount * 52 / 12;
      case ExpenseFrequency.biweekly:
        return entry.amount * 26 / 12;
      case ExpenseFrequency.monthly:
        return entry.amount;
      case ExpenseFrequency.yearly:
        return entry.amount / 12;
    }
  }

  List<UpcomingExpense> _upcomingExpenses(DateTime now, {required int windowInDays}) {
    final end = _startOfDay(now).add(Duration(days: windowInDays));
    final upcoming = <UpcomingExpense>[];

    for (final entry in _expenses) {
      if (!entry.frequency.isRecurring) {
        if (!entry.startDate.isBefore(_startOfDay(now)) && !entry.startDate.isAfter(end)) {
          upcoming.add(UpcomingExpense(entry: entry, date: entry.startDate));
        }
        continue;
      }

      var occurrence = entry.nextOccurrenceFrom(now);
      while (occurrence != null && !occurrence.isAfter(end)) {
        upcoming.add(UpcomingExpense(entry: entry, date: occurrence));
        occurrence = entry.nextOccurrenceFrom(occurrence.add(const Duration(days: 1)));
      }
    }

    upcoming.sort((a, b) => a.date.compareTo(b.date));
    return upcoming;
  }
}

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({super.key});

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _amountController = TextEditingController();
  ExpenseFrequency _selectedFrequency = ExpenseFrequency.oneTime;
  DateTime _selectedDate = _startOfDay(DateTime.now());

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _selectedDate = _startOfDay(picked);
    });
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ExpenseEntry(
        title: _titleController.text.trim(),
        category: _categoryController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        startDate: _selectedDate,
        frequency: _selectedFrequency,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF4F7FB),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 56,
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8E1EB),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Add expense',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose a one-time payment or set a recurring schedule.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('titleField'),
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter an expense title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('categoryField'),
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter a category';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const Key('amountField'),
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '\$',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final amount = double.tryParse((value ?? '').trim());
                      if (amount == null || amount <= 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Schedule',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ExpenseFrequency.values
                        .map(
                          (frequency) => ChoiceChip(
                            label: Text(frequency.label),
                            selected: frequency == _selectedFrequency,
                            onSelected: (_) {
                              setState(() {
                                _selectedFrequency = frequency;
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const Key('datePickerButton'),
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      _selectedFrequency == ExpenseFrequency.oneTime
                          ? 'Expense date: ${_formatDate(_selectedDate)}'
                          : 'Starts on: ${_formatDate(_selectedDate)}',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('saveExpenseButton'),
                      onPressed: _saveExpense,
                      child: const Text('Save expense'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    required this.title,
    required this.value,
    required this.accent,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String value;
  final Color accent;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 18),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF526071),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryStripItem {
  const SummaryStripItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

class SummaryStrip extends StatelessWidget {
  const SummaryStrip({
    required this.items,
    super.key,
  });

  final List<SummaryStripItem> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: items
              .map(
                (item) => Expanded(
                  child: Column(
                    children: [
                      Text(
                        item.value,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF526071),
                            ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF526071),
                  ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F9FC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF526071),
            ),
      ),
    );
  }
}

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.entry,
    required this.date,
    this.showNextLabel = false,
    super.key,
  });

  final ExpenseEntry entry;
  final DateTime date;
  final bool showNextLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFD),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFD9F0F4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(_iconForCategory(entry.category), color: const Color(0xFF0F766E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.category} • ${entry.frequency.label}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF526071),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  showNextLabel
                      ? 'Next due ${_formatDate(date)}'
                      : _formatDate(date),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatCurrency(entry.amount),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class UpcomingExpense {
  const UpcomingExpense({
    required this.entry,
    required this.date,
  });

  final ExpenseEntry entry;
  final DateTime date;
}

DateTime _advanceDate(DateTime date, ExpenseFrequency frequency) {
  switch (frequency) {
    case ExpenseFrequency.oneTime:
      return date;
    case ExpenseFrequency.weekly:
      return date.add(const Duration(days: 7));
    case ExpenseFrequency.biweekly:
      return date.add(const Duration(days: 14));
    case ExpenseFrequency.monthly:
      return DateTime(date.year, date.month + 1, date.day);
    case ExpenseFrequency.yearly:
      return DateTime(date.year + 1, date.month, date.day);
  }
}

DateTime _startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

String _formatCurrency(double value) {
  return '\$${value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2)}';
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

IconData _iconForCategory(String category) {
  switch (category.toLowerCase()) {
    case 'housing':
      return Icons.home_rounded;
    case 'food':
      return Icons.shopping_basket_rounded;
    case 'subscriptions':
      return Icons.play_circle_outline_rounded;
    case 'transport':
      return Icons.directions_car_filled_rounded;
    case 'health':
      return Icons.favorite_rounded;
    case 'utilities':
      return Icons.bolt_rounded;
    default:
      return Icons.receipt_long_rounded;
  }
}
