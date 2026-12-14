import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../core/debug_flags.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../gallery/gallery_screen.dart';
import '../settings/settings_controller.dart';

/// Profile tab: appearance (theme override), the component gallery and the
/// developer options that drive the unhappy paths.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final settings = context.watch<SettingsController>();
    final flags = context.watch<DebugFlags>();
    final dashboard = context.watch<DashboardController>();
    final name = dashboard.data?.fullName ?? 'Rudo Moyo';

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: WmSpace.xl, bottom: WmSpace.sm),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: WmText.caption.copyWith(color: c.textSecondary, letterSpacing: 1.2, fontWeight: FontWeight.w600),
        ),
      ),
    );

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          const WmTopBar(title: 'Profile', action: WmTopBarAction.none),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.xl),
              children: [
                Row(
                  children: [
                    WmAvatar(initials: initialsOf(name), size: 56),
                    const SizedBox(width: WmSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: WmText.heading.copyWith(color: c.textPrimary)),
                          Text('Sample customer', style: WmText.caption.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                section('Appearance'),
                WmSegmentedControl<ThemeMode>(
                  segments: const [
                    WmSegment(ThemeMode.system, 'System'),
                    WmSegment(ThemeMode.light, 'Light'),
                    WmSegment(ThemeMode.dark, 'Dark'),
                  ],
                  selected: settings.themeMode,
                  onChanged: settings.setThemeMode,
                ),
                const SizedBox(height: WmSpace.xs),
                Text(
                  'System follows your phone. Your choice is remembered.',
                  style: WmText.caption.copyWith(color: c.textSecondary),
                ),
                section('Design system'),
                WmPanel(
                  onTap: () => Navigator.of(context).push(wmRoute<void>(context, const GalleryScreen())),
                  padding: const EdgeInsets.all(WmSpace.md),
                  child: Row(
                    children: [
                      Icon(Icons.widgets_outlined, color: c.textPrimary),
                      const SizedBox(width: WmSpace.md),
                      Expanded(child: Text('Component gallery', style: WmText.body.copyWith(color: c.textPrimary))),
                      Icon(Icons.chevron_right, color: c.textSecondary),
                    ],
                  ),
                ),
                section('Developer options'),
                Text(
                  'Use these to see loading, error and failure states.',
                  style: WmText.caption.copyWith(color: c.textSecondary),
                ),
                const SizedBox(height: WmSpace.sm),
                WmSwitchRow(
                  label: 'Dashboard fails to load',
                  description: 'Pull to refresh on Home to see it',
                  value: flags.dashboardFails,
                  onChanged: (v) => flags.dashboardFails = v,
                ),
                WmSwitchRow(
                  label: 'Liveness: a check fails',
                  description: 'The third check fails',
                  value: flags.livenessCheckFails,
                  onChanged: (v) => flags.livenessCheckFails = v,
                ),
                WmSwitchRow(
                  label: 'Liveness: a check times out',
                  description: 'The second check never completes (8 s)',
                  value: flags.livenessTimesOut,
                  onChanged: (v) => flags.livenessTimesOut = v,
                ),
                WmSwitchRow(
                  label: 'Wallet: card not eligible',
                  description: 'Adding the card fails after the code',
                  value: flags.cardNotEligible,
                  onChanged: (v) => flags.cardNotEligible = v,
                ),
                WmSwitchRow(
                  label: 'Skip biometrics',
                  description: 'For emulators with no screen lock',
                  value: flags.bypassBiometrics,
                  onChanged: (v) => flags.bypassBiometrics = v,
                ),
                const SizedBox(height: WmSpace.md),
                WmSecondaryButton(label: 'Reload dashboard', onPressed: dashboard.load),
                const SizedBox(height: WmSpace.sm),
                WmSecondaryButton(
                  label: 'Approve identity review',
                  onPressed:
                      dashboard.data?.identityStatus == IdentityStatus.inReview
                          ? () => dashboard.setIdentityStatus(IdentityStatus.verified)
                          : null,
                ),
                const SizedBox(height: WmSpace.sm),
                WmSecondaryButton(
                  label: 'Reset identity and wallet',
                  onPressed:
                      dashboard.data == null
                          ? null
                          : () async {
                            await dashboard.setIdentityStatus(IdentityStatus.notStarted);
                            await dashboard.markCardInWallet(inWallet: false);
                          },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
