import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// "Submitted": the end of flow B. Back always returns to Home.
class SubmittedScreen extends StatelessWidget {
  const SubmittedScreen({super.key});

  void _home(BuildContext context) => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(context);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              WmTopBar(title: 'Verify identity', action: WmTopBarAction.close, onAction: () => _home(context)),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.xl, WmSpace.screen, WmSpace.lg),
                  children: const [
                    WmResultView(
                      icon: Icons.mark_email_read_outlined,
                      tone: ChipTone.success,
                      title: "Thanks, we're checking your details",
                      message:
                          "This usually takes a few minutes and never more than 24 hours. "
                          "We'll send you a notification when it's done.",
                      children: [
                        WmInfoRow(
                          icon: Icons.delete_outline,
                          text: 'Your photos have been sent securely and deleted from this phone.',
                        ),
                        WmInfoRow(icon: Icons.credit_card_outlined, text: 'You can keep using Wiremit while we check.'),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: WmPrimaryButton(label: 'Back to Home', onPressed: () => _home(context)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
