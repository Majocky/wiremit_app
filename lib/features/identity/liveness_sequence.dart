import 'dart:async';
import 'dart:math';

import '../../core/debug_flags.dart';

enum LivenessCheck { lookStraight, blink, turnLeft, turnRight, smile }

enum CheckResult { passed, failed, timedOut }

/// Detects one pose. Strategy pattern: the mock below simulates it; a real
/// on-device face detector would implement the same method.
abstract class FaceCheckDetector {
  /// [index] is the position of the check in this run (0-based).
  Future<CheckResult> run(LivenessCheck check, int index);
}

/// Passes each check after the customer has "held the pose" for [holdTime].
/// Debug switches make the third check fail or the second one time out.
class MockFaceCheckDetector implements FaceCheckDetector {
  MockFaceCheckDetector({required DebugFlags flags, this.holdTime = const Duration(milliseconds: 2200)})
    : _flags = flags;

  final DebugFlags _flags;
  final Duration holdTime;

  @override
  Future<CheckResult> run(LivenessCheck check, int index) async {
    if (_flags.livenessTimesOut && index == 1) {
      return Completer<CheckResult>().future; // never completes
    }
    await Future<void>.delayed(holdTime);
    if (_flags.livenessCheckFails && index == 2) return CheckResult.failed;
    return CheckResult.passed;
  }
}

class LivenessOutcome {
  const LivenessOutcome.passed() : passed = true, failedCheck = null, reason = null;

  const LivenessOutcome.failed(LivenessCheck this.failedCheck, CheckResult this.reason) : passed = false;

  final bool passed;
  final LivenessCheck? failedCheck;

  /// [CheckResult.failed] or [CheckResult.timedOut] when not passed.
  final CheckResult? reason;
}

/// Runs every check once, in a random order, each with its own timeout.
/// Stops at the first check that does not pass.
class LivenessSequence {
  LivenessSequence({required this.detector, Random? random, this.timeoutPerCheck = const Duration(seconds: 8)})
    : _random = random ?? Random();

  final FaceCheckDetector detector;
  final Duration timeoutPerCheck;
  final Random _random;

  List<LivenessCheck> buildOrder() => [...LivenessCheck.values]..shuffle(_random);

  Future<LivenessOutcome> run({
    void Function(LivenessCheck check, int index, List<LivenessCheck> order)? onCheckStarted,
    bool Function()? isCancelled,
  }) async {
    final order = buildOrder();
    for (var i = 0; i < order.length; i++) {
      if (isCancelled?.call() ?? false) break;
      final check = order[i];
      onCheckStarted?.call(check, i, order);
      final result = await detector.run(check, i).timeout(timeoutPerCheck, onTimeout: () => CheckResult.timedOut);
      if (result != CheckResult.passed) return LivenessOutcome.failed(check, result);
    }
    return const LivenessOutcome.passed();
  }
}

/// The prompt shown and announced for each check.
String livenessPrompt(LivenessCheck c) => switch (c) {
  LivenessCheck.lookStraight => 'Look straight at the camera',
  LivenessCheck.blink => 'Blink slowly',
  LivenessCheck.turnLeft => 'Turn your head slowly to the left',
  LivenessCheck.turnRight => 'Turn your head slowly to the right',
  LivenessCheck.smile => 'Smile',
};

/// Short labels for the progress chips.
String livenessChipLabel(LivenessCheck c) => switch (c) {
  LivenessCheck.lookStraight => 'Look straight',
  LivenessCheck.blink => 'Blink',
  LivenessCheck.turnLeft => 'Turn left',
  LivenessCheck.turnRight => 'Turn right',
  LivenessCheck.smile => 'Smile',
};

/// Clear, specific advice for the Liveness failed screen.
String livenessAdvice(LivenessOutcome o) {
  final check = o.failedCheck;
  if (check == null) return '';
  final step = livenessChipLabel(check).toLowerCase();
  return switch (o.reason) {
    CheckResult.timedOut =>
      "We didn't see the \"$step\" step in time. Take it slowly; you have 8 seconds for each step.",
    CheckResult.failed =>
      "We couldn't confirm the \"$step\" step. This usually happens in low light or when your face is partly covered.",
    _ => '',
  };
}
