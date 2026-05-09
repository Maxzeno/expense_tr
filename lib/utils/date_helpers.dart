import '../models/expense_entry.dart';

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime advanceDate(DateTime date, ExpenseFrequency frequency) {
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

String formatDisplayDate(DateTime date) {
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
