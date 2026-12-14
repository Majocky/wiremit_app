import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/debug_flags.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('shows a skeleton, then the dashboard from the JSON', (tester) async {
    await pumpApp(tester);
    expect(find.bySemanticsLabel('Loading your dashboard'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text('Rudo'), findsOneWidget);
    expect(find.text('USD 1,240.50'), findsOneWidget);
    expect(find.text('Wiremit Visa'), findsOneWidget);
    expect(find.text('Not in wallet'), findsOneWidget);
    expect(find.text('Tariro M.'), findsOneWidget);
    expect(find.text('Verify your identity to unlock your card'), findsOneWidget);
  });

  testWidgets('hiding the balance replaces the amount with dots', (tester) async {
    await pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();
    expect(find.text('USD 1,240.50'), findsNothing);
    expect(find.text('USD ••••••'), findsOneWidget);
    expect(find.byTooltip('Show balance'), findsOneWidget);
  });

  testWidgets('error state with retry (debug switch on)', (tester) async {
    final flags = DebugFlags()..dashboardFails = true;
    await pumpApp(tester, flags: flags);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    expect(find.text("We couldn't load your dashboard"), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    // Fix the "network" and retry.
    flags.dashboardFails = false;
    await tester.tap(find.text('Try again'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('USD 1,240.50'), findsOneWidget);
  });

  testWidgets('activity tab lists the seeded items lazily', (tester) async {
    await pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();

    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.text('1000 transactions'), findsOneWidget);
    // Only the visible rows are built, not all 1,000.
    expect(find.text('Tariro M.').evaluate().length, lessThan(40));
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('no overflow at 200% text on a 360-wide phone (${theme.name})', (tester) async {
      await pumpApp(tester, size: const Size(360, 740), textScale: 2, themeMode: theme);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Rudo'), findsOneWidget);

      for (final tab in ['Cards', 'Activity', 'Profile']) {
        await tester.tap(find.text(tab).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$tab tab');
      }
    });
  }
}
