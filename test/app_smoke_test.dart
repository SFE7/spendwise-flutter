import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:spendwise/models/category.dart';
import 'package:spendwise/models/transaction_type.dart';
import 'package:spendwise/providers/spendwise_provider.dart';
import 'package:spendwise/ui/spendwise_app.dart';

void main() {
  testWidgets('loading, home, statistics, and settings screens render', (
    tester,
  ) async {
    final store = SpendWiseProvider(autoLoad: false);
    addTearDown(store.dispose);
    store.categories = const [
      Category(
        id: 1,
        name: 'Salary',
        type: TransactionType.income,
        colorValue: 0xFF72D7B3,
        iconKey: 'work',
      ),
      Category(
        id: 2,
        name: 'Food',
        type: TransactionType.expense,
        colorValue: 0xFFFFB46A,
        iconKey: 'food',
      ),
    ];

    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: store, child: const SpendWiseApp()),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    store.isLoading = false;
    store.notifyListeners();
    await tester.pump();
    expect(find.text('Your money, in balance'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No transactions yet'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No transactions yet'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('Spending by category'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Private & offline'), findsOneWidget);
    expect(find.text('Salary'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add category'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
  });

  testWidgets('load failures are shown with a retry action', (tester) async {
    final store = SpendWiseProvider(autoLoad: false)
      ..isLoading = false
      ..loadError = 'Could not load local data';
    addTearDown(store.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: store, child: const SpendWiseApp()),
    );

    expect(find.text('Could not load local data'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
