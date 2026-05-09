import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/expense_entry.dart';
import '../models/upcoming_expense.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/expense_tile.dart';

class UpcomingExpensesScreen extends StatefulWidget {
  const UpcomingExpensesScreen({required this.upcoming, super.key});

  final List<UpcomingExpense> upcoming;

  @override
  State<UpcomingExpensesScreen> createState() => _UpcomingExpensesScreenState();
}

class _UpcomingExpensesScreenState extends State<UpcomingExpensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  ExpenseFrequency? _selectedFrequency;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredUpcoming = widget.upcoming.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.entry.title.toLowerCase().contains(query) ||
          item.entry.category.toLowerCase().contains(query);
      final matchesFrequency =
          _selectedFrequency == null ||
          item.entry.frequency == _selectedFrequency;
      return matchesQuery && matchesFrequency;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: -70,
            left: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0x160B6E6E),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upcoming schedule',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Every expense due in the next 30 days.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    key: const Key('upcomingSearchField'),
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Search upcoming expenses',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _selectedFrequency == null,
                          onSelected: (_) {
                            setState(() {
                              _selectedFrequency = null;
                            });
                          },
                        ),
                        const SizedBox(width: 8),
                        ...ExpenseFrequency.values.map(
                          (frequency) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(frequency.label),
                              selected: _selectedFrequency == frequency,
                              onSelected: (_) {
                                setState(() {
                                  _selectedFrequency = frequency;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: filteredUpcoming.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.event_note_outlined,
                            title: 'No upcoming expenses',
                            message:
                                'You have no one-time or recurring expenses due in the next 30 days.',
                          )
                        : ListView.builder(
                            itemCount: filteredUpcoming.length,
                            itemBuilder: (context, index) {
                              final item = filteredUpcoming[index];
                              return ExpenseTile(
                                entry: item.entry,
                                date: item.date,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
