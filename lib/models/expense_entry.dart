import '../utils/date_helpers.dart';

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

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'amount': amount,
      'startDate': startDate.toIso8601String(),
      'frequency': frequency.name,
    };
  }

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      title: json['title'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      frequency: ExpenseFrequency.values.byName(json['frequency'] as String),
    );
  }

  DateTime? nextOccurrenceFrom(DateTime from) {
    if (!frequency.isRecurring) {
      return startDate.isBefore(startOfDay(from)) ? null : startDate;
    }

    var next = startDate;
    final target = startOfDay(from);
    while (next.isBefore(target)) {
      next = advanceDate(next, frequency);
    }
    return next;
  }

  int occurrencesInMonth(DateTime month) {
    final monthStart = DateTime(month.year, month.month);
    final monthEnd = DateTime(month.year, month.month + 1);

    if (!frequency.isRecurring) {
      return !startDate.isBefore(monthStart) && startDate.isBefore(monthEnd)
          ? 1
          : 0;
    }

    var count = 0;
    var occurrence = startDate;
    while (occurrence.isBefore(monthEnd)) {
      if (!occurrence.isBefore(monthStart)) {
        count++;
      }
      occurrence = advanceDate(occurrence, frequency);
    }
    return count;
  }
}
