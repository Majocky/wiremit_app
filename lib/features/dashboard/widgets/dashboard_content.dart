import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../../core/formatters.dart';
import '../../../core/presentation.dart';
import '../../../domain/models.dart';
import '../../activity/activity_row.dart';
import '../../card/card_details_screen.dart';
import '../../identity/identity_flow.dart';
import '../../settings/settings_controller.dart';
import '../dashboard_controller.dart';

/// Loaded dashboard: greeting, balance, identity status, card and recent
/// activity. Pull down to refresh.
class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key, required this.onSeeAllActivity});

  final VoidCallback onSeeAllActivity;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final data = controller.data!;
    final c = WmColors.of(context);
    final now = DateTime.now();
    final wallet = walletPlatformOf(context);

    return RefreshIndicator(
      color: c.primary,
      backgroundColor: c.surface,
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.md, WmSpace.screen, WmSpace.xl),
        children: [
          _Header(firstName: data.firstName, fullName: data.fullName, now: now),
          const SizedBox(height: WmSpace.xl),
          _BalanceCard(data: data, updatedAt: controller.updatedAt),
          if (controller.refreshFailed) ...[
            const SizedBox(height: WmSpace.md),
            _RefreshFailedBanner(onRetry: controller.load, onDismiss: controller.dismissRefreshError),
          ],
          const SizedBox(height: WmSpace.lg),
          _IdentityBanner(status: data.identityStatus),
          const SizedBox(height: WmSpace.xl),
          WmSectionHeader(
            title: 'Your card',
            action: WmTextButton(
              label: 'Manage',
              semanticLabel: 'Manage your card',
              onPressed: () => openCardDetails(context),
            ),
          ),
          const SizedBox(height: WmSpace.sm),
          WmCardTile(
            title: data.card.product,
            subtitle: maskCard(data.card.last4),
            semanticLabel:
                '${data.card.product} ending ${data.card.last4}. '
                '${data.card.inWallet ? 'In ${wallet.walletName}' : 'Not in wallet'}. Opens card details.',
            onTap: () => openCardDetails(context),
            trailing:
                data.card.inWallet
                    ? WmStatusChip(label: 'In ${wallet.walletName}', tone: ChipTone.success, icon: Icons.check)
                    : const WmStatusChip(label: 'Not in wallet', tone: ChipTone.neutral),
          ),
          const SizedBox(height: WmSpace.xl),
          WmSectionHeader(
            title: 'Recent activity',
            action: WmTextButton(label: 'See all', semanticLabel: 'See all activity', onPressed: onSeeAllActivity),
          ),
          if (data.activities.isEmpty)
            const _EmptyActivity()
          else
            for (final a in data.activities.take(3)) ActivityRow(activity: a, now: now),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.firstName, required this.fullName, required this.now});

  final String firstName;
  final String fullName;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Row(
      children: [
        WmAvatar(initials: initialsOf(fullName)),
        const SizedBox(width: WmSpace.md),
        Expanded(
          child: Semantics(
            header: true,
            label: '${greetingFor(now)}, $firstName',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(greetingFor(now), style: WmText.caption.copyWith(color: c.textSecondary)),
                Text(firstName, style: WmText.heading.copyWith(color: c.textPrimary)),
              ],
            ),
          ),
        ),
        WmIconButton(
          icon: Icons.notifications_none_outlined,
          label: 'Notifications',
          onPressed:
              () =>
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(const SnackBar(content: Text("You're all caught up."))),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.data, required this.updatedAt});

  final Dashboard data;
  final DateTime? updatedAt;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final settings = context.watch<SettingsController>();
    final hidden = settings.hideBalance;
    final updated =
        updatedAt == null || DateTime.now().difference(updatedAt!).inMinutes < 1
            ? 'Updated just now'
            : 'Updated at ${formatActivityDate(updatedAt!, now: DateTime.now()).split(', ').last}';

    return WmPanel(
      color: c.surfaceMuted,
      padding: const EdgeInsets.fromLTRB(WmSpace.lg, WmSpace.sm, WmSpace.xs, WmSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Available balance', style: WmText.caption.copyWith(color: c.textSecondary))),
              WmIconButton(
                icon: hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                label: hidden ? 'Show balance' : 'Hide balance',
                onPressed: settings.toggleHideBalance,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: WmSpace.md),
            child: WmAmountDisplay(
              currency: data.currency,
              amount: formatAmount(data.balanceCents),
              hidden: hidden,
              label: 'Available balance',
            ),
          ),
          const SizedBox(height: WmSpace.xs),
          Text(updated, style: WmText.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

class _RefreshFailedBanner extends StatelessWidget {
  const _RefreshFailedBanner({required this.onRetry, required this.onDismiss});

  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Semantics(
      liveRegion: true,
      child: WmPanel(
        padding: const EdgeInsets.fromLTRB(WmSpace.md, WmSpace.xs, WmSpace.xs, WmSpace.xs),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: c.error, size: 20),
            const SizedBox(width: WmSpace.sm),
            Expanded(
              child: Text(
                "Couldn't refresh. Showing your last update.",
                style: WmText.caption.copyWith(color: c.textPrimary),
              ),
            ),
            WmTextButton(label: 'Retry', onPressed: onRetry),
            WmIconButton(icon: Icons.close, label: 'Dismiss', onPressed: onDismiss),
          ],
        ),
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.status});

  final IdentityStatus status;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return switch (status) {
      IdentityStatus.notStarted => WmPanel(
        onTap: () => startIdentityFlow(context),
        padding: const EdgeInsets.fromLTRB(WmSpace.md, WmSpace.xs, WmSpace.xs, WmSpace.xs),
        child: Semantics(
          button: true,
          label: 'Verify your identity to unlock your card. Start.',
          onTap: () => startIdentityFlow(context),
          excludeSemantics: true,
          child: Row(
            children: [
              Icon(Icons.verified_user_outlined, color: c.textPrimary),
              const SizedBox(width: WmSpace.md),
              Expanded(
                child: Text(
                  'Verify your identity to unlock your card',
                  style: WmText.caption.copyWith(color: c.textPrimary),
                ),
              ),
              WmTextButton(label: 'Start', onPressed: () => startIdentityFlow(context)),
            ],
          ),
        ),
      ),
      IdentityStatus.inReview => WmPanel(
        padding: const EdgeInsets.all(WmSpace.md),
        child: Row(
          children: [
            Icon(Icons.hourglass_empty_outlined, color: c.warning),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Checking your identity',
                    style: WmText.caption.copyWith(color: c.textPrimary, fontWeight: FontWeight.w500),
                  ),
                  Text("We'll let you know within 24 hours.", style: WmText.caption.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: WmSpace.sm),
            const WmStatusChip(label: 'In review', tone: ChipTone.warning),
          ],
        ),
      ),
      IdentityStatus.verified => WmPanel(
        padding: const EdgeInsets.all(WmSpace.md),
        child: Row(
          children: [
            Icon(Icons.verified_outlined, color: c.success),
            const SizedBox(width: WmSpace.md),
            Expanded(child: Text('Your identity is verified', style: WmText.caption.copyWith(color: c.textPrimary))),
            const WmStatusChip(label: 'Verified', tone: ChipTone.success),
          ],
        ),
      ),
    };
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: WmSpace.xl),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: c.textSecondary),
          const SizedBox(height: WmSpace.sm),
          Text(
            'No activity yet. Money you send will show up here.',
            textAlign: TextAlign.center,
            style: WmText.caption.copyWith(color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
