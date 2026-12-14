import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'liveness_sequence.dart';

enum LivenessPhase { ready, running, passed, failed }

/// Drives the liveness screen: current prompt, per-check progress,
/// screen-reader announcements and haptics.
class LivenessController extends ChangeNotifier {
  LivenessController({
    required LivenessSequence sequence,
    required this.holdTime,
    void Function(String message)? announce,
    void Function()? stepHaptic,
    void Function()? successHaptic,
  }) : _sequence = sequence,
       _announce = announce ?? _defaultAnnounce,
       _stepHaptic = stepHaptic ?? HapticFeedback.selectionClick,
       _successHaptic = successHaptic ?? HapticFeedback.mediumImpact;

  final LivenessSequence _sequence;

  /// How long each pose is held; the ring animates over this time.
  final Duration holdTime;
  final void Function(String) _announce;
  final void Function() _stepHaptic;
  final void Function() _successHaptic;

  static void _defaultAnnounce(String message) {
    SemanticsService.announce(message, TextDirection.ltr);
  }

  LivenessPhase _phase = LivenessPhase.ready;
  List<LivenessCheck> _order = const [];
  int _index = 0;
  LivenessOutcome? _outcome;
  int _attempt = 0;
  bool _disposed = false;

  LivenessPhase get phase => _phase;
  List<LivenessCheck> get order => _order;
  int get index => _index;
  LivenessCheck? get current => _phase == LivenessPhase.running && _order.isNotEmpty ? _order[_index] : null;
  LivenessOutcome? get outcome => _outcome;
  int get attempt => _attempt;
  int get total => LivenessCheck.values.length;

  /// Checks completed so far.
  int get completed => switch (_phase) {
    LivenessPhase.passed => total,
    LivenessPhase.running => _index,
    LivenessPhase.failed => _index,
    LivenessPhase.ready => 0,
  };

  bool isDone(LivenessCheck c) {
    final i = _order.indexOf(c);
    return i >= 0 && i < completed;
  }

  Future<void> start() async {
    if (_phase == LivenessPhase.running) return;
    _attempt++;
    final attempt = _attempt;
    _phase = LivenessPhase.running;
    _index = 0;
    _outcome = null;
    _notify();

    final outcome = await _sequence.run(
      isCancelled: () => _disposed || attempt != _attempt,
      onCheckStarted: (check, index, order) {
        if (_disposed) return;
        if (index > 0) _stepHaptic(); // the previous check just passed
        _order = order;
        _index = index;
        _announce('Step ${index + 1} of ${order.length}. ${livenessPrompt(check)}');
        _notify();
      },
    );
    if (_disposed || attempt != _attempt) return;

    _outcome = outcome;
    if (outcome.passed) {
      _phase = LivenessPhase.passed;
      _successHaptic();
      _announce('Liveness check passed');
    } else {
      _phase = LivenessPhase.failed;
      _announce('Liveness check failed. ${livenessAdvice(outcome)}');
    }
    _notify();
  }

  /// Back to the ready state (used by "Try again").
  void reset() {
    _attempt++;
    _phase = LivenessPhase.ready;
    _order = const [];
    _index = 0;
    _outcome = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
