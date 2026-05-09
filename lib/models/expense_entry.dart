import 'dart:math';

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
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.startDate,
    required this.frequency,
  });

  final String id;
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
      'id': id,
    };
  }

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id:
          json['id'] as String? ??
          '${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}',
      title: json['title'] as String,
      category: json['category'] as String,
      amount: (json['amount'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      frequency: ExpenseFrequency.values.byName(json['frequency'] as String),
    );
  }

  ExpenseEntry copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    DateTime? startDate,
    ExpenseFrequency? frequency,
  }) {
    return ExpenseEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      startDate: startDate ?? this.startDate,
      frequency: frequency ?? this.frequency,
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
