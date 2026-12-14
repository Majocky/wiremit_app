import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

/// Golden test: the status chip in every tone, in light and dark.
/// Regenerate with: flutter test --update-goldens
Widget _chips(WmColors colors, Brightness brightness) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildWmTheme(colors, brightness),
    home: Scaffold(
      body: Center(
        child: RepaintBoundary(
          key: const ValueKey('chips'),
          child: Container(
            color: colors.background,
            padding: const EdgeInsets.all(WmSpace.lg),
            child: const Wrap(
              spacing: WmSpace.sm,
              runSpacing: WmSpace.sm,
              children: [
                WmStatusChip(label: 'Pending', tone: ChipTone.warning),
                WmStatusChip(label: 'Paid', tone: ChipTone.success),
                WmStatusChip(label: 'Failed', tone: ChipTone.error),
                WmStatusChip(label: 'Cancelled', tone: ChipTone.neutral),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {});

  testWidgets('status chips, light', (tester) async {
    tester.view.physicalSize = const Size(400, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_chips(WmColors.light, Brightness.light));
    await expectLater(find.byKey(const ValueKey('chips')), matchesGoldenFile('goldens/status_chips_light.png'));
  });

  testWidgets('status chips, dark', (tester) async {
    tester.view.physicalSize = const Size(400, 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_chips(WmColors.dark, Brightness.dark));
    await expectLater(find.byKey(const ValueKey('chips')), matchesGoldenFile('goldens/status_chips_dark.png'));
  });

  testWidgets('primary button is 52 high and disabled without a callback', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWmTheme(WmColors.light, Brightness.light),
        home: const Scaffold(body: WmPrimaryButton(label: 'Submit', onPressed: null)),
      ),
    );
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.height, greaterThanOrEqualTo(WmSize.button));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
  });

  testWidgets('code input shows its error below the boxes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWmTheme(WmColors.light, Brightness.light),
        home: const Scaffold(body: WmCodeInput(errorText: 'Wrong code')),
      ),
    );
    final label = tester.getTopLeft(find.text('6-digit code').first);
    final error = tester.getTopLeft(find.text('Wrong code').last);
    expect(error.dy, greaterThan(label.dy));
  });

  testWidgets('segmented control marks the selected segment for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildWmTheme(WmColors.light, Brightness.light),
        home: Scaffold(
          body: WmSegmentedControl<int>(
            segments: const [WmSegment(0, 'Passport'), WmSegment(1, 'National ID')],
            selected: 1,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('National ID')),
      matchesSemantics(
        label: 'National ID',
        isSelected: true,
        isButton: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });
}
