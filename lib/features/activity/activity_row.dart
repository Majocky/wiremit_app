import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/presentation.dart';
import '../../domain/models.dart';

/// One activity item. Kept cheap (no shadows, images or opacity) so the
/// 1,000-item list scrolls at 60 fps.
class ActivityRow extends StatelessWidget {
  const ActivityRow({super.key, required this.activity, required this.now});

  final Activity activity;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = activityChip(activity.status);
    final date = formatActivityDate(activity.date, now: now);
    final amount = formatMoney(activity.amountCents, activity.currency);
    return WmListRow(
      leading: WmAvatar(initials: initialsOf(activity.name)),
      title: activity.name,
      subtitle: date,
      trailingText: amount,
      trailingChip: WmStatusChip(label: label, tone: tone),
      semanticLabel: '${activity.name}, $amount, $label, $date',
    );
  }
}
