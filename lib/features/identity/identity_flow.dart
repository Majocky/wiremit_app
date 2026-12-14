import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../app/services.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import 'document_screen.dart';
import 'identity_flow_controller.dart';

/// Starts flow B. The flow controller lives as long as the first route
/// (the document step): closing the flow disposes it, which deletes any
/// captures from the phone.
void startIdentityFlow(BuildContext context) {
  final services = context.read<AppServices>();
  final dashboard = context.read<DashboardController>();
  Navigator.of(context).push(
    wmRoute<void>(
      context,
      ChangeNotifierProvider(
        create:
            (_) => IdentityFlowController(
              store: services.imageStore,
              onSubmitted: () => dashboard.setIdentityStatus(IdentityStatus.inReview),
            ),
        child: const DocumentScreen(),
      ),
      name: Routes.identityDocument,
    ),
  );
}

/// Pushes the next step, handing it the same flow controller.
Future<void> pushFlowStep(BuildContext context, Widget page, {bool replace = false}) {
  final flow = context.read<IdentityFlowController>();
  final route = wmRoute<void>(context, ChangeNotifierProvider.value(value: flow, child: page));
  final nav = Navigator.of(context);
  return replace ? nav.pushReplacement(route) : nav.push(route);
}

/// Leaves flow B. Asks first if photos would be lost.
Future<void> leaveIdentityFlow(BuildContext context, {bool ask = true}) async {
  final nav = Navigator.of(context);
  if (ask) {
    final leave = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) {
        final c = WmColors.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Stop verifying for now?', style: WmText.title.copyWith(color: c.textPrimary)),
                const SizedBox(height: WmSpace.sm),
                Text(
                  "We'll delete the photos you've taken from this phone. You can start again any time from Home.",
                  style: WmText.body.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: WmSpace.xl),
                WmPrimaryButton(label: 'Keep going', onPressed: () => Navigator.of(context).pop(false)),
                const SizedBox(height: WmSpace.sm),
                WmSecondaryButton(label: 'Stop and delete photos', onPressed: () => Navigator.of(context).pop(true)),
              ],
            ),
          ),
        );
      },
    );
    if (leave != true) return;
  }
  nav.popUntil((r) => r.isFirst);
}
