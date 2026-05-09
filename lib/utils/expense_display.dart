import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';

String formatNaira(double value) {
  final fixed = value.toStringAsFixed(
    value.truncateToDouble() == value ? 0 : 2,
  );
  final parts = fixed.split('.');
  final whole = parts.first;
  final buffer = StringBuffer();

  for (var i = 0; i < whole.length; i++) {
    final indexFromEnd = whole.length - i;
    buffer.write(whole[i]);
    if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
      buffer.write(',');
    }
  }

  if (parts.length == 1 || parts[1] == '00') {
    return '₦${buffer.toString()}';
  }

  return '₦${buffer.toString()}.${parts[1]}';
}

IconData categoryIcon(String category) {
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
    case 'education':
      return Icons.school_rounded;
    default:
      return Icons.receipt_long_rounded;
  }
}

Color frequencyTint(ExpenseFrequency frequency) {
  switch (frequency) {
    case ExpenseFrequency.oneTime:
      return AppColors.peach;
    case ExpenseFrequency.weekly:
      return const Color(0xFFD8F1FF);
    case ExpenseFrequency.biweekly:
      return const Color(0xFFE8E2FF);
    case ExpenseFrequency.monthly:
      return AppColors.mint;
    case ExpenseFrequency.yearly:
      return const Color(0xFFFFEDC8);
  }
}
