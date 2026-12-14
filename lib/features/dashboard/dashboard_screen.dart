import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import 'dashboard_controller.dart';
import 'widgets/dashboard_content.dart';
import 'widgets/dashboard_skeleton.dart';
import 'widgets/load_error_view.dart';

/// Screen 1. Draws one of three states: loading skeleton, error, content.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSeeAllActivity});

  final VoidCallback onSeeAllActivity;

  @override
  Widget build(BuildContext context) {
    final status = context.select<DashboardController, LoadStatus>((c) => c.status);
    return SafeArea(
      bottom: false,
      child: AnimatedSwitcher(
        duration: WmMotion.of(context),
        switchInCurve: WmMotion.curve,
        child: switch (status) {
          LoadStatus.loading => const DashboardSkeleton(key: ValueKey('loading')),
          LoadStatus.error => LoadErrorView(
            key: const ValueKey('error'),
            title: "We couldn't load your dashboard",
            onRetry: context.read<DashboardController>().load,
          ),
          LoadStatus.loaded => DashboardContent(key: const ValueKey('loaded'), onSeeAllActivity: onSeeAllActivity),
        },
      ),
    );
  }
}
