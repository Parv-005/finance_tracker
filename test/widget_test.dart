import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_tracker/features/dashboard/widgets/balance_card.dart';

void main() {
  testWidgets('BalanceCard renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BalanceCard(
            balance: '₹1000.00',
            income: '₹5000.00',
            expense: '₹4000.00',
          ),
        ),
      ),
    );

    expect(find.text('Net Balance'), findsOneWidget);
    expect(find.text('₹1000.00'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Expenses'), findsOneWidget);
    expect(find.text('₹5000.00'), findsOneWidget);
    expect(find.text('₹4000.00'), findsOneWidget);
  });
}
