import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/expense_entry.dart';

class ExpenseStorage {
  const ExpenseStorage();

  static const _storageKey = 'saved_expenses';

  Future<List<ExpenseEntry>> loadExpenses() async {
    final preferences = await SharedPreferences.getInstance();
    final savedExpenses = preferences.getStringList(_storageKey) ?? const [];
    final decodedExpenses = <ExpenseEntry>[];

    for (final item in savedExpenses) {
      try {
        decodedExpenses.add(
          ExpenseEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip malformed items instead of blocking the full experience.
      }
    }

    return decodedExpenses;
  }

  Future<void> saveExpenses(List<ExpenseEntry> expenses) async {
    final preferences = await SharedPreferences.getInstance();
    final serializedExpenses = expenses
        .map((entry) => jsonEncode(entry.toJson()))
        .toList();
    await preferences.setStringList(_storageKey, serializedExpenses);
  }

  Future<void> clearExpenses() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storageKey);
  }
}
