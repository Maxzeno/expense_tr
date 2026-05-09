import '../models/expense_entry.dart';

enum ExpenseFilterOption {
  all('All'),
  oneTime('One time'),
  weekly('Weekly'),
  biweekly('Biweekly'),
  monthly('Monthly'),
  yearly('Yearly');

  const ExpenseFilterOption(this.label);

  final String label;
}

enum ExpenseSortOption {
  nextDue('Next due'),
  highestAmount('Highest amount'),
  alphabetical('A-Z');

  const ExpenseSortOption(this.label);

  final String label;
}

List<ExpenseEntry> filterAndSortExpenses(
  List<ExpenseEntry> expenses, {
  required String query,
  required ExpenseFilterOption filter,
  required ExpenseSortOption sort,
}) {
  final normalizedQuery = query.trim().toLowerCase();

  final filtered = expenses.where((expense) {
    final matchesQuery =
        normalizedQuery.isEmpty ||
        expense.title.toLowerCase().contains(normalizedQuery) ||
        expense.category.toLowerCase().contains(normalizedQuery);
    final matchesFilter = switch (filter) {
      ExpenseFilterOption.all => true,
      ExpenseFilterOption.oneTime =>
        expense.frequency == ExpenseFrequency.oneTime,
      ExpenseFilterOption.weekly =>
        expense.frequency == ExpenseFrequency.weekly,
      ExpenseFilterOption.biweekly =>
        expense.frequency == ExpenseFrequency.biweekly,
      ExpenseFilterOption.monthly =>
        expense.frequency == ExpenseFrequency.monthly,
      ExpenseFilterOption.yearly =>
        expense.frequency == ExpenseFrequency.yearly,
    };
    return matchesQuery && matchesFilter;
  }).toList();

  switch (sort) {
    case ExpenseSortOption.nextDue:
      filtered.sort(
        (a, b) => (a.nextOccurrenceFrom(DateTime.now()) ?? a.startDate)
            .compareTo(b.nextOccurrenceFrom(DateTime.now()) ?? b.startDate),
      );
    case ExpenseSortOption.highestAmount:
      filtered.sort((a, b) => b.amount.compareTo(a.amount));
    case ExpenseSortOption.alphabetical:
      filtered.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
  }

  return filtered;
}
