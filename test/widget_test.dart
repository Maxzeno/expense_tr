import 'package:expense_tr/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('supports filtering, editing, navigation, and persistence', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Expense Tracker'), findsOneWidget);
    expect(find.text('No expenses yet'), findsOneWidget);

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
    expect(find.text('₦45'), findsWidgets);

    await tester.enterText(
      find.byKey(const Key('expenseSearchField')),
      'transport',
    );
    await tester.pumpAndSettle();
    expect(find.text('No matching expenses'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('expenseSearchField')), 'gym');
    await tester.pumpAndSettle();
    expect(find.text('Gym'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('expenseMenuButton')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expenseMenuButton')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('amountField')), '65');
    await tester.ensureVisible(find.byKey(const Key('saveExpenseButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('saveExpenseButton')));
    await tester.pumpAndSettle();
    expect(find.text('₦65'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('openUpcomingPageButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openUpcomingPageButton')));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming schedule'), findsOneWidget);
    expect(find.text('Gym'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('settingsNavItem')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Manage local data, export reports, and keep a backup of your expenses.',
      ),
      findsOneWidget,
    );
    expect(find.text('Export as CSV'), findsOneWidget);
    expect(find.text('Export as PDF'), findsOneWidget);

    await tester.tap(find.byKey(const Key('homeNavItem')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(const ExpenseTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Gym'), findsWidgets);
    expect(find.text('Health'), findsWidgets);
    expect(find.text('Monthly'), findsWidgets);
  });
}
