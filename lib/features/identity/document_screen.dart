import 'dart:io';

import 'package:camera/camera.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/presentation.dart';
import '../../core/validators.dart';
import '../../domain/models.dart';
import 'camera_gate.dart';
import 'identity_flow.dart';
import 'identity_flow_controller.dart';
import 'liveness_screen.dart';
import 'sample_capture.dart';

/// Screen 4. Pick a document type, capture it inside the frame or upload a
/// file, then retake or continue.
class DocumentScreen extends StatelessWidget {
  const DocumentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<IdentityFlowController>();
    final c = WmColors.of(context);

    return PopScope(
      canPop: flow.document == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leaveIdentityFlow(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: CameraGate(
            lens: CameraLensDirection.back,
            purpose:
                "We'll use your camera to photograph your ${documentLabel(flow.documentType).toLowerCase()}. "
                'Photos stay encrypted on this phone until you submit.',
            builder: (context, state, camera, preview) {
              final doc = flow.document;
              return Column(
                children: [
                  WmTopBar(
                    title: 'Verify identity',
                    onAction: () => leaveIdentityFlow(context, ask: flow.document != null),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.lg),
                      children: [
                        const WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
                        const SizedBox(height: WmSpace.lg),
                        WmSegmentedControl<DocumentType>(
                          segments: [for (final t in DocumentType.values) WmSegment(t, documentLabel(t))],
                          selected: flow.documentType,
                          onChanged: flow.saving ? null : flow.setDocumentType,
                        ),
                        const SizedBox(height: WmSpace.lg),
                        WmDocumentFrame(
                          aspectRatio: documentAspectRatio(flow.documentType),
                          highlight: doc != null,
                          semanticLabel:
                              doc == null
                                  ? 'Camera preview. ${documentFramingHint(flow.documentType)}'
                                  : 'Your ${documentLabel(flow.documentType)} photo',
                          child: doc == null ? preview : _CapturePreview(capture: doc),
                        ),
                        const SizedBox(height: WmSpace.md),
                        if (doc == null) ...[
                          Text(
                            documentFramingHint(flow.documentType),
                            textAlign: TextAlign.center,
                            style: WmText.body.copyWith(color: c.textPrimary),
                          ),
                          const SizedBox(height: WmSpace.sm),
                          const Wrap(
                            alignment: WrapAlignment.center,
                            spacing: WmSpace.sm,
                            runSpacing: WmSpace.sm,
                            children: [
                              WmTipChip(label: 'No glare'),
                              WmTipChip(label: 'All corners visible'),
                              WmTipChip(label: 'In focus'),
                            ],
                          ),
                        ] else
                          WmInfoRow(
                            icon: Icons.check_circle_outline,
                            color: c.success,
                            text:
                                doc.isPdf
                                    ? 'File added. Make sure it shows your ${documentPageName(flow.documentType).toLowerCase()}.'
                                    : 'Check that every corner is in the frame and the text is sharp. If not, retake it.',
                          ),
                        if (flow.uploadError != null) ...[
                          const SizedBox(height: WmSpace.md),
                          Semantics(
                            liveRegion: true,
                            child: WmInfoRow(icon: Icons.error_outline, color: c.error, text: flow.uploadError!),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
                    child: doc == null ? _CaptureBar(state: state, camera: camera) : _ReviewBar(capture: doc),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CapturePreview extends StatelessWidget {
  const _CapturePreview({required this.capture});
  final Capture capture;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final bytes = capture.preview;
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true);
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(WmSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.picture_as_pdf_outlined, size: 40, color: c.textPrimary),
            const SizedBox(height: WmSpace.sm),
            Text(
              capture.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: WmText.body.copyWith(color: c.textPrimary),
            ),
            Text(formatFileSize(capture.sizeBytes), style: WmText.caption.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Upload · Shutter · Flash, as in the wireframe.
class _CaptureBar extends StatefulWidget {
  const _CaptureBar({required this.state, required this.camera});
  final CameraGateState state;
  final CameraController? camera;

  @override
  State<_CaptureBar> createState() => _CaptureBarState();
}

class _CaptureBarState extends State<_CaptureBar> {
  bool _flashOn = false;
  bool _busy = false;

  bool get _canShoot =>
      !_busy && (widget.state == CameraGateState.ready || widget.state == CameraGateState.unavailable);

  Future<void> _shoot() async {
    final flow = context.read<IdentityFlowController>();
    setState(() => _busy = true);
    try {
      final camera = widget.camera;
      if (camera != null && widget.state == CameraGateState.ready) {
        final shot = await camera.takePicture();
        final bytes = await shot.readAsBytes();
        // The plugin writes an unencrypted temp file: remove it straight away.
        try {
          await File(shot.path).delete();
        } catch (_) {}
        await flow.saveDocumentPhoto(bytes);
      } else {
        await flow.saveDocumentPhoto(await renderSampleCapture(selfie: false));
      }
    } on CameraException {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("That photo didn't work. Please try again.")));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _upload() async {
    final flow = context.read<IdentityFlowController>();
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedUploadExtensions,
      withData: true,
    );
    final file = result?.files.single;
    if (file == null) return;
    await flow.uploadDocument(fileName: file.name, sizeBytes: file.size, bytes: file.bytes);
  }

  Future<void> _toggleFlash() async {
    final camera = widget.camera;
    if (camera == null) return;
    final next = !_flashOn;
    try {
      await camera.setFlashMode(next ? FlashMode.always : FlashMode.off);
      setState(() => _flashOn = next);
    } on CameraException {
      // Some front/simulated cameras have no flash; ignore.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final unavailable = widget.state == CameraGateState.unavailable;
    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: WmTextButton(
              label: 'Upload a file',
              semanticLabel: 'Upload a file. JPG, PNG or PDF, up to 5 MB',
              color: c.textPrimary,
              onPressed: _busy ? null : _upload,
            ),
          ),
        ),
        Semantics(
          button: true,
          enabled: _canShoot,
          label: unavailable ? 'Use a sample photo' : 'Take photo',
          onTap: _canShoot ? _shoot : null,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: _canShoot ? _shoot : null,
            child: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.textPrimary, width: 3)),
              child: Container(
                decoration: BoxDecoration(shape: BoxShape.circle, color: _canShoot ? c.primary : c.border),
                child:
                    _busy
                        ? Padding(
                          padding: const EdgeInsets.all(WmSpace.lg),
                          child: CircularProgressIndicator(strokeWidth: 2, color: c.onPrimary),
                        )
                        : null,
              ),
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: WmIconButton(
              icon: _flashOn ? Icons.flash_on_outlined : Icons.flash_off_outlined,
              label: _flashOn ? 'Flash on' : 'Flash off',
              onPressed: widget.camera == null ? null : _toggleFlash,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewBar extends StatelessWidget {
  const _ReviewBar({required this.capture});
  final Capture capture;

  @override
  Widget build(BuildContext context) {
    final flow = context.read<IdentityFlowController>();
    return Row(
      children: [
        Expanded(
          child: WmSecondaryButton(label: capture.isPdf ? 'Choose again' : 'Retake', onPressed: flow.retakeDocument),
        ),
        const SizedBox(width: WmSpace.md),
        Expanded(
          child: WmPrimaryButton(label: 'Continue', onPressed: () => pushFlowStep(context, const LivenessScreen())),
        ),
      ],
    );
  }
}
