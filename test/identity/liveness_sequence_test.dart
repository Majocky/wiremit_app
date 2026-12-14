import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/debug_flags.dart';
import 'package:wiremit_app/features/identity/liveness_controller.dart';
import 'package:wiremit_app/features/identity/liveness_sequence.dart';

/// Answers each check from a script: index → result, or null to never answer.
class ScriptedDetector implements FaceCheckDetector {
  ScriptedDetector([this.script = const {}]);
  final Map<int, CheckResult?> script;
  final List<LivenessCheck> seen = [];

  @override
  Future<CheckResult> run(LivenessCheck check, int index) {
    seen.add(check);
    if (script.containsKey(index) && script[index] == null) {
      return Completer<CheckResult>().future;
    }
    return Future.value(script[index] ?? CheckResult.passed);
  }
}

void main() {
  group('LivenessSequence', () {
    test('passes when every check passes, running each check once', () async {
      final detector = ScriptedDetector();
      final seq = LivenessSequence(detector: detector, random: Random(1));
      final outcome = await seq.run();
      expect(outcome.passed, isTrue);
      expect(detector.seen.toSet(), LivenessCheck.values.toSet());
      expect(detector.seen.length, LivenessCheck.values.length);
    });

    test('stops at the first failed check', () async {
      final detector = ScriptedDetector({2: CheckResult.failed});
      final seq = LivenessSequence(detector: detector, random: Random(1));
      final outcome = await seq.run();
      expect(outcome.passed, isFalse);
      expect(outcome.reason, CheckResult.failed);
      expect(outcome.failedCheck, detector.seen[2]);
      expect(detector.seen.length, 3);
    });

    test('times out when a check never completes', () async {
      final detector = ScriptedDetector({1: null});
      final seq = LivenessSequence(
        detector: detector,
        random: Random(1),
        timeoutPerCheck: const Duration(milliseconds: 20),
      );
      final outcome = await seq.run();
      expect(outcome.passed, isFalse);
      expect(outcome.reason, CheckResult.timedOut);
      expect(livenessAdvice(outcome), contains('in time'));
    });

    test('order is random but always contains every check once', () {
      final seq = LivenessSequence(detector: ScriptedDetector(), random: Random(7));
      final orders = {for (var i = 0; i < 10; i++) seq.buildOrder().join(',')};
      expect(orders.length, greaterThan(1));
      for (final o in orders) {
        expect(o.split(',').toSet().length, LivenessCheck.values.length);
      }
    });

    test('reports each check as it starts', () async {
      final started = <int>[];
      final seq = LivenessSequence(detector: ScriptedDetector(), random: Random(3));
      await seq.run(onCheckStarted: (check, index, order) => started.add(index));
      expect(started, [0, 1, 2, 3, 4]);
    });
  });

  group('MockFaceCheckDetector debug switches', () {
    test('fails the third check', () async {
      final flags = DebugFlags()..livenessCheckFails = true;
      final detector = MockFaceCheckDetector(flags: flags, holdTime: Duration.zero);
      expect(await detector.run(LivenessCheck.blink, 1), CheckResult.passed);
      expect(await detector.run(LivenessCheck.smile, 2), CheckResult.failed);
    });
  });

  group('LivenessController', () {
    test('announces every prompt and the result, with haptics', () async {
      final announced = <String>[];
      var steps = 0;
      var successes = 0;
      final controller = LivenessController(
        sequence: LivenessSequence(detector: ScriptedDetector(), random: Random(2)),
        holdTime: Duration.zero,
        announce: announced.add,
        stepHaptic: () => steps++,
        successHaptic: () => successes++,
      );
      await controller.start();
      expect(controller.phase, LivenessPhase.passed);
      expect(controller.completed, controller.total);
      expect(announced.where((m) => m.startsWith('Step ')).length, 5);
      expect(announced.last, 'Liveness check passed');
      expect(steps, 4);
      expect(successes, 1);
      controller.dispose();
    });

    test('a failure moves to failed with advice; reset returns to ready', () async {
      final announced = <String>[];
      final controller = LivenessController(
        sequence: LivenessSequence(detector: ScriptedDetector({0: CheckResult.failed})),
        holdTime: Duration.zero,
        announce: announced.add,
        stepHaptic: () {},
        successHaptic: () {},
      );
      await controller.start();
      expect(controller.phase, LivenessPhase.failed);
      expect(controller.outcome!.reason, CheckResult.failed);
      expect(announced.last, startsWith('Liveness check failed'));
      controller.reset();
      expect(controller.phase, LivenessPhase.ready);
      controller.dispose();
    });
  });
}
