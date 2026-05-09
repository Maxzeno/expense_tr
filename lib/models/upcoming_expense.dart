import 'expense_entry.dart';

class UpcomingExpense {
  const UpcomingExpense({required this.entry, required this.date});

  final ExpenseEntry entry;
  final DateTime date;
}
