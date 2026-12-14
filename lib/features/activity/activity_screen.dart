import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../dashboard/widgets/load_error_view.dart';
import 'activity_row.dart';

/// All 1,000 seeded activity items. `ListView.builder` only builds the rows
/// on screen, so scrolling stays smooth.
class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key, this.asTab = false});

  final bool asTab;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final c = WmColors.of(context);
    final now = DateTime.now();

    final Widget body = switch (controller.status) {
      LoadStatus.loading => ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: WmSpace.screen),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 8,
        itemBuilder:
            (_, __) =>
                const Padding(padding: EdgeInsets.symmetric(vertical: WmSpace.md), child: WmSkeleton(height: 40)),
      ),
      LoadStatus.error => LoadErrorView(title: "We couldn't load your activity", onRetry: controller.load),
      LoadStatus.loaded => _List(
        items: controller.data?.activities ?? const <Activity>[],
        now: now,
        onRefresh: controller.load,
      ),
    };

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          WmTopBar(title: 'Activity', action: asTab ? WmTopBarAction.none : WmTopBarAction.back),
          if (controller.status == LoadStatus.loaded && (controller.data?.activities.isNotEmpty ?? false))
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: WmSpace.screen),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${controller.data!.activities.length} transactions',
                  style: WmText.caption.copyWith(color: c.textSecondary),
                ),
              ),
            ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.items, required this.now, required this.onRefresh});

  final List<Activity> items;
  final DateTime now;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(WmSpace.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.receipt_long_outlined, color: c.textSecondary, size: 32),
              const SizedBox(height: WmSpace.md),
              Text('No activity yet', style: WmText.heading.copyWith(color: c.textPrimary)),
              const SizedBox(height: WmSpace.xs),
              Text(
                'Money you send and bills you pay will show up here.',
                textAlign: TextAlign.center,
                style: WmText.body.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      color: c.primary,
      onRefresh: onRefresh,
      child: Scrollbar(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.xl),
          itemCount: items.length,
          itemBuilder: (context, i) => ActivityRow(activity: items[i], now: now),
        ),
      ),
    );
  }
}
