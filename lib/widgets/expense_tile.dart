import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../utils/date_helpers.dart';
import '../utils/expense_display.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    required this.entry,
    required this.date,
    this.showNextLabel = false,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final ExpenseEntry entry;
  final DateTime date;
  final bool showNextLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: frequencyTint(entry.frequency),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(categoryIcon(entry.category), color: AppColors.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      formatNaira(entry.amount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<_ExpenseTileAction>(
                        key: const Key('expenseMenuButton'),
                        icon: const Icon(Icons.more_horiz_rounded),
                        onSelected: (action) {
                          switch (action) {
                            case _ExpenseTileAction.edit:
                              onEdit?.call();
                            case _ExpenseTileAction.delete:
                              onDelete?.call();
                          }
                        },
                        itemBuilder: (context) => [
                          if (onEdit != null)
                            const PopupMenuItem(
                              value: _ExpenseTileAction.edit,
                              child: Text('Edit'),
                            ),
                          if (onDelete != null)
                            const PopupMenuItem(
                              value: _ExpenseTileAction.delete,
                              child: Text('Delete'),
                            ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MiniBadge(label: entry.category),
                    _MiniBadge(label: entry.frequency.label),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  showNextLabel
                      ? 'Next due ${formatDisplayDate(date)}'
                      : formatDisplayDate(date),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _ExpenseTileAction { edit, delete }

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.ink, fontSize: 12),
      ),
    );
  }
}
