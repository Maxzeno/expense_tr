import 'package:expense_tr/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders dashboard and allows adding a recurring expense', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ExpenseTrackerApp());

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('Upcoming expenses'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addExpenseFab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('titleField')), 'Gym');
    await tester.enterText(find.byKey(const Key('categoryField')), 'Health');
    await tester.enterText(find.byKey(const Key('amountField')), '45');
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('saveExpenseButton')));
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Health • Monthly'), findsOneWidget);
    expect(find.text('\$45'), findsOneWidget);
  });
}
