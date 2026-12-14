import 'dart:io';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/services.dart';
import 'camera_gate.dart';
import 'identity_flow.dart';
import 'identity_flow_controller.dart';
import 'liveness_controller.dart';
import 'liveness_sequence.dart';
import 'review_screen.dart';
import 'sample_capture.dart';

/// Screen 5 (selfie check) and the undrawn "Liveness failed" state.
class LivenessScreen extends StatelessWidget {
  const LivenessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    return ChangeNotifierProvider(
      create:
          (_) => LivenessController(
            sequence: LivenessSequence(detector: services.faceDetector, timeoutPerCheck: services.livenessTimeout),
            holdTime: services.livenessHoldTime,
          ),
      child: const _LivenessView(),
    );
  }
}

class _LivenessView extends StatefulWidget {
  const _LivenessView();

  @override
  State<_LivenessView> createState() => _LivenessViewState();
}

class _LivenessViewState extends State<_LivenessView> {
  late final LivenessController _liveness = context.read<LivenessController>();
  CameraController? _camera;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _liveness.addListener(_onChange);
  }

  @override
  void dispose() {
    _liveness.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (_liveness.phase == LivenessPhase.passed && !_saving) _saveSelfieAndContinue();
  }

  Future<void> _saveSelfieAndContinue() async {
    setState(() => _saving = true);
    final flow = context.read<IdentityFlowController>();
    var bytes = await _takeSelfie();
    bytes ??= await renderSampleCapture(selfie: true);
    await flow.saveSelfie(bytes);
    if (!mounted) return;
    await pushFlowStep(context, const ReviewScreen(), replace: true);
  }

  /// Takes the selfie kept for review. Null when there is no camera.
  Future<Uint8List?> _takeSelfie() async {
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return null;
    try {
      final shot = await camera.takePicture();
      final bytes = await shot.readAsBytes();
      // The plugin writes an unencrypted temp file: remove it straight away.
      try {
        await File(shot.path).delete();
      } catch (_) {}
      return bytes;
    } on CameraException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final liveness = context.watch<LivenessController>();
    final failed = liveness.phase == LivenessPhase.failed;

    return Scaffold(
      body: SafeArea(
        child: CameraGate(
          lens: CameraLensDirection.front,
          purpose:
              "We'll use your front camera to check it's really you. Nothing is recorded; one photo is kept for the review.",
          builder: (context, state, camera, preview) {
            _camera = camera;
            final cameraOk = state == CameraGateState.ready || state == CameraGateState.unavailable;
            return Column(
              children: [
                WmTopBar(
                  title: failed ? 'Liveness failed' : 'Selfie check',
                  action: WmTopBarAction.close,
                  onAction: () => leaveIdentityFlow(context),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: WmSpace.screen),
                  child: WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: WmMotion.of(context),
                    child:
                        failed
                            ? _FailedBody(key: const ValueKey('failed'), outcome: liveness.outcome!)
                            : _CheckBody(
                              key: const ValueKey('check'),
                              preview: preview,
                              showPreviewOnly: cameraOk,
                              saving: _saving,
                            ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
                  child: _Actions(cameraOk: cameraOk, saving: _saving),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CheckBody extends StatelessWidget {
  const _CheckBody({super.key, required this.preview, required this.showPreviewOnly, required this.saving});

  final Widget preview;
  final bool showPreviewOnly;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final liveness = context.watch<LivenessController>();
    final reduced = WmMotion.reduced(context);
    final running = liveness.phase == LivenessPhase.running;

    // While a check runs, the ring fills towards the next step over the hold
    // time. With reduce motion it only moves when a step completes.
    final total = liveness.total;
    final target = running && !reduced ? (liveness.completed + 1) / total : liveness.completed / total;

    final current = liveness.current;
    final prompt = switch (liveness.phase) {
      LivenessPhase.ready => 'Position your face in the oval',
      // `current` is briefly null between tapping Start and the first check.
      LivenessPhase.running => current == null ? 'Get ready…' : livenessPrompt(current),
      LivenessPhase.passed => saving ? 'Great, saving your selfie…' : 'All done',
      LivenessPhase.failed => '',
    };
    final checks = liveness.order.isEmpty ? LivenessCheck.values : liveness.order;

    return ListView(
      padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.lg, WmSpace.screen, WmSpace.lg),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: WmFaceOval(
              progress: target,
              progressDuration: running ? liveness.holdTime : WmMotion.normal,
              child: preview,
            ),
          ),
        ),
        const SizedBox(height: WmSpace.xl),
        // Prompts are announced by the controller, so this text is not a
        // live region (that would read every prompt twice).
        Text(prompt, textAlign: TextAlign.center, style: WmText.title.copyWith(color: c.textPrimary)),
        const SizedBox(height: WmSpace.xs),
        Text(
          running ? 'Hold each pose until the ring moves on' : 'Good light, no glasses or hat',
          textAlign: TextAlign.center,
          style: WmText.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: WmSpace.sm,
          runSpacing: WmSpace.sm,
          children: [
            for (final check in checks)
              WmTipChip(label: livenessChipLabel(check), done: liveness.isDone(check), active: check == current),
          ],
        ),
        if (running) ...[
          const SizedBox(height: WmSpace.md),
          Text(
            'Step ${liveness.completed + 1} of $total',
            textAlign: TextAlign.center,
            style: WmText.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// Undrawn screen: Liveness failed. Calm, specific advice and a retry.
class _FailedBody extends StatelessWidget {
  const _FailedBody({super.key, required this.outcome});
  final LivenessOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.xl, WmSpace.screen, WmSpace.lg),
      children: [
        WmResultView(
          icon: Icons.face_outlined,
          tone: ChipTone.warning,
          title: "Let's try that again",
          message: livenessAdvice(outcome),
          children: [
            Text('Before you retry', style: WmText.heading.copyWith(color: c.textPrimary)),
            const SizedBox(height: WmSpace.sm),
            const WmInfoRow(
              icon: Icons.wb_sunny_outlined,
              text: 'Face a window or a lamp so your whole face is evenly lit.',
            ),
            const WmInfoRow(
              icon: Icons.face_retouching_natural_outlined,
              text: 'Take off glasses, a hat or anything covering your face.',
            ),
            const WmInfoRow(
              icon: Icons.smartphone_outlined,
              text: 'Hold your phone at eye level, about an arm’s length away.',
            ),
            const SizedBox(height: WmSpace.md),
            WmInfoRow(
              icon: Icons.check_circle_outline,
              color: c.success,
              text: 'Your document photo is saved. You only need to redo this step.',
            ),
          ],
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.cameraOk, required this.saving});
  final bool cameraOk;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final liveness = context.watch<LivenessController>();
    final c = WmColors.of(context);
    return switch (liveness.phase) {
      LivenessPhase.ready => WmPrimaryButton(label: 'Start', onPressed: cameraOk ? liveness.start : null),
      LivenessPhase.running => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WmSize.button),
        child: Center(
          child: Text(
            'Checking… keep your face in the oval',
            textAlign: TextAlign.center,
            style: WmText.caption.copyWith(color: c.textSecondary),
          ),
        ),
      ),
      LivenessPhase.passed => WmPrimaryButton(label: 'Continue', busy: true, onPressed: null),
      LivenessPhase.failed => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WmPrimaryButton(label: 'Try again', onPressed: liveness.reset),
          const SizedBox(height: WmSpace.xs),
          Center(
            child: WmTextButton(
              label: 'Do this later',
              color: c.textPrimary,
              onPressed: () => leaveIdentityFlow(context),
            ),
          ),
        ],
      ),
    };
  }
}
