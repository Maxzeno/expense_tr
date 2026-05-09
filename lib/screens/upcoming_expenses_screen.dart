import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/upcoming_expense.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/expense_tile.dart';

class UpcomingExpensesScreen extends StatelessWidget {
  const UpcomingExpensesScreen({required this.upcoming, super.key});

  final List<UpcomingExpense> upcoming;

  @override
  Widget build(BuildContext context) {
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
                  Expanded(
                    child: upcoming.isEmpty
                        ? const EmptyStateCard(
                            icon: Icons.event_note_outlined,
                            title: 'No upcoming expenses',
                            message:
                                'You have no one-time or recurring expenses due in the next 30 days.',
                          )
                        : ListView.builder(
                            itemCount: upcoming.length,
                            itemBuilder: (context, index) {
                              final item = upcoming[index];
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
