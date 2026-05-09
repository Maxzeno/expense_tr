import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../utils/date_helpers.dart';

class AddExpenseSheet extends StatefulWidget {
  const AddExpenseSheet({
    this.initialExpense,
    this.sheetTitle = 'Add expense',
    this.sheetDescription =
        'Save a one-time or recurring expense in naira on this device.',
    this.submitLabel = 'Save expense',
    super.key,
  });

  final ExpenseEntry? initialExpense;
  final String sheetTitle;
  final String sheetDescription;
  final String submitLabel;

  @override
  State<AddExpenseSheet> createState() => _AddExpenseSheetState();
}

class _AddExpenseSheetState extends State<AddExpenseSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _categoryController;
  late final TextEditingController _amountController;
  late ExpenseFrequency _selectedFrequency;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final initialExpense = widget.initialExpense;
    _titleController = TextEditingController(text: initialExpense?.title ?? '');
    _categoryController = TextEditingController(
      text: initialExpense?.category ?? '',
    );
    _amountController = TextEditingController(
      text: initialExpense == null
          ? ''
          : initialExpense.amount.truncateToDouble() == initialExpense.amount
          ? initialExpense.amount.toStringAsFixed(0)
          : initialExpense.amount.toStringAsFixed(2),
    );
    _selectedFrequency = initialExpense?.frequency ?? ExpenseFrequency.oneTime;
    _selectedDate = startOfDay(initialExpense?.startDate ?? DateTime.now());
  }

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
      _selectedDate = startOfDay(picked);
    });
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    Navigator.of(context).pop(
      ExpenseEntry(
        id:
            widget.initialExpense?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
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
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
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
                      width: 62,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    widget.sheetTitle,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.sheetDescription,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const Key('titleField'),
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Expense title',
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
                    decoration: const InputDecoration(labelText: 'Category'),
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
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '₦ ',
                    ),
                    validator: (value) {
                      final amount = double.tryParse((value ?? '').trim());
                      if (amount == null || amount <= 0) {
                        return 'Enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Schedule',
                    style: Theme.of(context).textTheme.titleMedium,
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
                          ? 'Expense date: ${formatDisplayDate(_selectedDate)}'
                          : 'Starts on: ${formatDisplayDate(_selectedDate)}',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const Key('saveExpenseButton'),
                      onPressed: _saveExpense,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: Text(widget.submitLabel),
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
