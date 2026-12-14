import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wiremit_app/app/services.dart';
import 'package:wiremit_app/core/debug_flags.dart';
import 'package:wiremit_app/features/identity/identity_flow_controller.dart';
import 'package:wiremit_app/features/identity/liveness_screen.dart';

import '../helpers/test_app.dart';

/// Liveness screen on a device with no camera (simulator fallback).
Widget _livenessHome() => Builder(
  builder: (context) {
    final services = context.read<AppServices>();
    return ChangeNotifierProvider(
      create: (_) => IdentityFlowController(store: services.imageStore, onSubmitted: () async {}),
      child: const LivenessScreen(),
    );
  },
);

void main() {
  testWidgets('flow B: a failed check shows Liveness failed with advice, and retry resets', (tester) async {
    final flags = DebugFlags()..livenessCheckFails = true;
    await pumpApp(tester, flags: flags, home: _livenessHome());
    await tester.pumpAndSettle();

    // No camera: the placeholder explains it, and Start is still available.
    expect(find.text('No camera on this device'), findsOneWidget);
    expect(find.text('Position your face in the oval'), findsOneWidget);
    expect(find.text('Step 2 of 3: Liveness'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump(); // first frame of "running", before the first check is chosen
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();

    expect(find.text("Let's try that again"), findsOneWidget);
    expect(find.textContaining("We couldn't confirm"), findsOneWidget);
    expect(find.text('Your document photo is saved. You only need to redo this step.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Position your face in the oval'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('flow B: a check that never completes times out', (tester) async {
    final flags = DebugFlags()..livenessTimesOut = true;
    await pumpApp(tester, flags: flags, home: _livenessHome());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 9)); // past the 8 s per-check timeout
    await tester.pumpAndSettle();
    expect(find.textContaining('in time'), findsOneWidget);
  });
}
