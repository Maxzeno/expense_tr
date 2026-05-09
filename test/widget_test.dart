import 'package:expense_tr/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('persists an expense and opens the upcoming page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(find.text('Nothing scheduled'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addExpenseFab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('titleField')), 'Gym');
    await tester.enterText(find.byKey(const Key('categoryField')), 'Health');
    await tester.enterText(find.byKey(const Key('amountField')), '45');
    await tester.tap(find.text('Monthly'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('saveExpenseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveExpenseButton')));
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsWidgets);
    expect(find.text('Health'), findsWidgets);
    expect(find.text('Monthly'), findsWidgets);
    expect(find.text('No expenses yet'), findsNothing);
    expect(find.text('Nothing scheduled'), findsNothing);
    expect(find.text('₦45'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('openUpcomingPageButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openUpcomingPageButton')));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming schedule'), findsOneWidget);
    expect(find.text('Gym'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsWidgets);
    expect(find.text('Health'), findsWidgets);
    expect(find.text('Monthly'), findsWidgets);
  });
}
