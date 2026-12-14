import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/presentation.dart';
import 'identity_flow.dart';
import 'identity_flow_controller.dart';
import 'liveness_screen.dart';
import 'submitted_screen.dart';

/// Screen 6. Check both photos, retake either, confirm consent, submit.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final flow = context.watch<IdentityFlowController>();
    final c = WmColors.of(context);
    final doc = flow.document;
    final selfie = flow.selfie;

    return PopScope(
      canPop: !flow.submitting,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              WmTopBar(title: 'Check your photos', onAction: flow.submitting ? () {} : null),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.lg),
                  children: [
                    const WmStepIndicator(current: 3, total: 3, label: 'Review'),
                    const SizedBox(height: WmSpace.lg),
                    _ReviewRow(
                      thumbnail: _Thumb(bytes: doc?.preview, isPdf: doc?.isPdf ?? false, circle: false),
                      title: documentPageName(flow.documentType),
                      subtitle:
                          doc == null
                              ? 'Missing. Please add it again.'
                              : doc.isPdf
                              ? '${doc.name} · ${formatFileSize(doc.sizeBytes)}'
                              : 'Clear and readable',
                      onRetake:
                          flow.submitting
                              ? null
                              : () async {
                                final nav = Navigator.of(context);
                                await flow.retakeDocument();
                                nav.pop(); // back to the document step
                              },
                      retakeLabel: 'Retake document photo',
                    ),
                    const SizedBox(height: WmSpace.md),
                    _ReviewRow(
                      thumbnail: _Thumb(bytes: selfie?.preview, isPdf: false, circle: true),
                      title: 'Selfie check',
                      subtitle: selfie == null ? 'Missing. Please retake it.' : 'Liveness passed',
                      onRetake:
                          flow.submitting
                              ? null
                              : () async {
                                await flow.retakeSelfie();
                                if (context.mounted) {
                                  await pushFlowStep(context, const LivenessScreen(), replace: true);
                                }
                              },
                      retakeLabel: 'Retake selfie check',
                    ),
                    const SizedBox(height: WmSpace.xl),
                    WmCheckboxRow(
                      value: flow.consent,
                      onChanged: flow.submitting ? (_) {} : flow.setConsent,
                      child: Text(
                        'I confirm these photos are of me and agree to Wiremit checking them to verify my identity.',
                        style: WmText.caption.copyWith(color: c.textPrimary),
                      ),
                    ),
                    const SizedBox(height: WmSpace.sm),
                    const WmInfoRow(
                      icon: Icons.lock_outline,
                      text: 'Your photos are encrypted on this phone and deleted once submitted.',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: WmPrimaryButton(
                    label: 'Submit',
                    busy: flow.submitting,
                    onPressed:
                        flow.canSubmit
                            ? () async {
                              await flow.submit();
                              if (context.mounted) {
                                await pushFlowStep(context, const SubmittedScreen(), replace: true);
                              }
                            }
                            : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.thumbnail,
    required this.title,
    required this.subtitle,
    required this.onRetake,
    required this.retakeLabel,
  });

  final Widget thumbnail;
  final String title;
  final String subtitle;
  final VoidCallback? onRetake;
  final String retakeLabel;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return WmPanel(
      color: c.surfaceMuted,
      padding: const EdgeInsets.fromLTRB(WmSpace.md, WmSpace.md, WmSpace.xs, WmSpace.md),
      child: Row(
        children: [
          thumbnail,
          const SizedBox(width: WmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: WmText.body.copyWith(fontWeight: FontWeight.w500, color: c.textPrimary)),
                Text(subtitle, style: WmText.caption.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          WmTextButton(label: 'Retake', semanticLabel: retakeLabel, color: c.textPrimary, onPressed: onRetake),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.bytes, required this.isPdf, required this.circle});

  final Uint8List? bytes;
  final bool isPdf;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final size = circle ? 48.0 : 64.0;
    final data = bytes;
    final Widget content =
        data != null
            ? Image.memory(data, fit: BoxFit.cover, width: size, height: 48)
            : Icon(isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined, color: c.textSecondary);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: 48,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: c.border,
          shape: circle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: circle ? null : BorderRadius.circular(WmRadius.input),
        ),
        child: content,
      ),
    );
  }
}
