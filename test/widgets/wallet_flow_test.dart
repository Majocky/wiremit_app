import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

Future<void> openWalletConfirm(WidgetTester tester) async {
  await pumpApp(tester);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pumpAndSettle();

  await tester.tap(find.text('Manage'));
  await tester.pumpAndSettle();
  // Android is the default test platform, so this is Google Wallet.
  await tester.tap(find.bySemanticsLabel('Add to Google Wallet').last);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('flow A: wrong code shows an error, the right code adds the card', (tester) async {
    await openWalletConfirm(tester);

    expect(find.text("Confirm it's you"), findsOneWidget);
    expect(find.textContaining('Resend code in'), findsOneWidget);

    // Verify is disabled until code + terms are complete.
    final verify = find.widgetWithText(FilledButton, 'Verify and add card');
    expect(tester.widget<FilledButton>(verify).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<FilledButton>(verify).onPressed, isNotNull);

    await tester.tap(verify);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.textContaining("That code didn't match"), findsWidgets);
    expect(find.textContaining('2 tries left'), findsWidgets);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(verify);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Card added'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    // The card screen no longer offers the wallet button.
    expect(find.text('In Google Wallet'), findsOneWidget);
    expect(find.bySemanticsLabel('Add to Google Wallet'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('In Google Wallet'), findsOneWidget, reason: 'dashboard chip');
  });

  testWidgets('flow A: three wrong codes end on the failure screen', (tester) async {
    await openWalletConfirm(tester);
    await tester.tap(find.byType(Checkbox));
    final verify = find.widgetWithText(FilledButton, 'Verify and add card');
    for (var i = 0; i < 3; i++) {
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump();
      await tester.tap(verify);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text("We couldn't confirm it's you"), findsOneWidget);
    expect(find.text('Back to my card'), findsOneWidget);
  });
}
