import '../models/expense_entry.dart';
import '../models/upcoming_expense.dart';
import 'date_helpers.dart';

int categoryCount(List<ExpenseEntry> expenses) {
  return expenses.map((expense) => expense.category).toSet().length;
}

double monthlyTotal(List<ExpenseEntry> expenses, DateTime month) {
  return expenses.fold<double>(
    0,
    (sum, entry) => sum + (entry.occurrencesInMonth(month) * entry.amount),
  );
}

double monthlyRecurringCommitment(List<ExpenseEntry> expenses) {
  return expenses
      .where((entry) => entry.frequency.isRecurring)
      .fold<double>(0, (sum, entry) => sum + monthlyEquivalent(entry));
}

double monthlyEquivalent(ExpenseEntry entry) {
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

List<UpcomingExpense> upcomingExpenses(
  List<ExpenseEntry> expenses, {
  required DateTime from,
  required int windowInDays,
}) {
  final end = startOfDay(from).add(Duration(days: windowInDays));
  final upcoming = <UpcomingExpense>[];

  for (final entry in expenses) {
    if (!entry.frequency.isRecurring) {
      if (!entry.startDate.isBefore(startOfDay(from)) &&
          !entry.startDate.isAfter(end)) {
        upcoming.add(UpcomingExpense(entry: entry, date: entry.startDate));
      }
      continue;
    }

    var occurrence = entry.nextOccurrenceFrom(from);
    while (occurrence != null && !occurrence.isAfter(end)) {
      upcoming.add(UpcomingExpense(entry: entry, date: occurrence));
      occurrence = entry.nextOccurrenceFrom(
        occurrence.add(const Duration(days: 1)),
      );
    }
  }

  upcoming.sort((a, b) => a.date.compareTo(b.date));
  return upcoming;
}
