import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Full-screen error with a reassuring line and a retry button.
class LoadErrorView extends StatelessWidget {
  const LoadErrorView({super.key, required this.title, required this.onRetry});

  final String title;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpace.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: c.error.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.cloud_off_outlined, color: c.error, size: 32),
            ),
            const SizedBox(height: WmSpace.xl),
            Semantics(
              header: true,
              liveRegion: true,
              child: Text(title, textAlign: TextAlign.center, style: WmText.title.copyWith(color: c.textPrimary)),
            ),
            const SizedBox(height: WmSpace.sm),
            Text(
              'Your money is safe. This is a problem on our side or with your connection.',
              textAlign: TextAlign.center,
              style: WmText.body.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: WmSpace.xl),
            WmPrimaryButton(label: 'Try again', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
