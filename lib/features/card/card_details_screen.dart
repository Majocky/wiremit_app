import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../app/services.dart';
import '../../core/formatters.dart';
import '../../core/presentation.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import '../wallet/wallet_flow_screen.dart';
import 'card_details_controller.dart';

void openCardDetails(BuildContext context) {
  Navigator.of(context).push(wmRoute<void>(context, const CardDetailsScreen(), name: Routes.cardDetails));
}

/// Screen 2. Masked card, Freeze / Show details / Limits, the wallet button
/// (or "In … Wallet" once added) and card settings.
class CardDetailsScreen extends StatelessWidget {
  const CardDetailsScreen({super.key, this.asTab = false});

  final bool asTab;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    return ChangeNotifierProvider(
      create:
          (_) => CardDetailsController(
            authenticator: services.authenticator,
            secrets: services.cardSecrets,
            privacy: services.privacy,
          ),
      child: _CardDetailsView(asTab: asTab),
    );
  }
}

class _CardDetailsView extends StatefulWidget {
  const _CardDetailsView({required this.asTab});
  final bool asTab;

  @override
  State<_CardDetailsView> createState() => _CardDetailsViewState();
}

class _CardDetailsViewState extends State<_CardDetailsView> {
  // Card controls that are not part of the brief's flows; kept local.
  bool _contactless = true;
  bool _online = true;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final dashboard = context.watch<DashboardController>();
    final details = context.watch<CardDetailsController>();
    final card = dashboard.data?.card;

    final Widget body;
    if (card == null) {
      body =
          dashboard.status == LoadStatus.error
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(WmSpace.screen),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("We couldn't load your card.", style: WmText.body.copyWith(color: c.textSecondary)),
                      const SizedBox(height: WmSpace.lg),
                      WmSecondaryButton(label: 'Try again', onPressed: dashboard.load),
                    ],
                  ),
                ),
              )
              : const _CardSkeleton();
    } else {
      body = _Content(
        card: card,
        details: details,
        contactless: _contactless,
        online: _online,
        onContactless: (v) => setState(() => _contactless = v),
        onOnline: (v) => setState(() => _online = v),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                WmTopBar(title: 'Your card', action: widget.asTab ? WmTopBarAction.none : WmTopBarAction.back),
                Expanded(child: body),
              ],
            ),
          ),
          // Shown while the app is in the app switcher, so card details are
          // never captured in the snapshot.
          if (details.obscured) const Positioned.fill(child: _PrivacyCover()),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.card,
    required this.details,
    required this.contactless,
    required this.online,
    required this.onContactless,
    required this.onOnline,
  });

  final CardInfo card;
  final CardDetailsController details;
  final bool contactless;
  final bool online;
  final ValueChanged<bool> onContactless;
  final ValueChanged<bool> onOnline;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final secrets = details.revealed;
    final wallet = walletPlatformOf(context);
    final frozen = card.status == CardStatus.frozen;
    final (statusLabel, statusTone) = cardStatusChip(card.status);

    return ListView(
      padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.xl),
      children: [
        Semantics(
          label:
              secrets == null
                  ? '${card.product}, card number hidden, ending ${card.last4}, expires ${card.expiry}'
                  : '${card.product}, card number ${groupCardNumber(secrets.number)}, '
                      'security code ${secrets.cvv}, expires ${card.expiry}',
          excludeSemantics: true,
          child: AnimatedSwitcher(
            duration: WmMotion.of(context),
            child: WmCardArt(
              key: ValueKey(secrets != null),
              number: secrets == null ? '••••  ••••  ••••  ${card.last4}' : groupCardNumber(secrets.number),
              holder: card.holderName,
              expiry: card.expiry,
              brand: card.brand.toUpperCase(),
              footer: secrets == null ? null : 'CVV ${secrets.cvv}',
            ),
          ),
        ),
        if (secrets != null) ...[
          const SizedBox(height: WmSpace.sm),
          Row(
            children: [
              Icon(Icons.timer_outlined, size: 18, color: c.textSecondary),
              const SizedBox(width: WmSpace.xs),
              Expanded(
                child: Text(
                  'Details hide in ${formatCountdown(details.secondsLeft)}',
                  style: WmText.caption.copyWith(color: c.textSecondary),
                ),
              ),
              WmTextButton(label: 'Hide now', onPressed: details.hide),
            ],
          ),
        ],
        if (details.message != null) ...[
          const SizedBox(height: WmSpace.sm),
          WmInfoRow(icon: Icons.info_outline, text: details.message!, color: c.warning),
        ],
        const SizedBox(height: WmSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _CardAction(
                icon: frozen ? Icons.lock_open_outlined : Icons.ac_unit,
                label: frozen ? 'Unfreeze' : 'Freeze',
                onTap: () => _toggleFreeze(context, frozen),
              ),
            ),
            Expanded(
              child: _CardAction(
                icon: secrets == null ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                label: secrets == null ? 'Show details' : 'Hide details',
                busy: details.authenticating,
                onTap: details.toggle,
              ),
            ),
            Expanded(child: _CardAction(icon: Icons.tune, label: 'Limits', onTap: () => _showLimits(context))),
          ],
        ),
        const SizedBox(height: WmSpace.xl),
        if (card.inWallet)
          WmPanel(
            padding: const EdgeInsets.all(WmSpace.md),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: c.success),
                const SizedBox(width: WmSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In ${wallet.walletName}',
                        style: WmText.body.copyWith(fontWeight: FontWeight.w500, color: c.textPrimary),
                      ),
                      Text(
                        'Pay with your phone wherever you see the contactless symbol.',
                        style: WmText.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else ...[
          WmWalletButton(platform: wallet, onPressed: frozen ? null : () => openWalletFlow(context, wallet)),
          if (frozen) ...[
            const SizedBox(height: WmSpace.sm),
            WmInfoRow(icon: Icons.info_outline, text: 'Unfreeze your card to add it to ${wallet.walletName}.'),
          ],
        ],
        const SizedBox(height: WmSpace.xl),
        Semantics(
          header: true,
          child: Text(
            'CARD',
            style: WmText.caption.copyWith(color: c.textSecondary, letterSpacing: 1.2, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: WmSpace.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: WmSize.touch),
          child: Row(
            children: [
              Expanded(child: Text('Status', style: WmText.body.copyWith(color: c.textPrimary))),
              WmStatusChip(label: statusLabel, tone: statusTone),
            ],
          ),
        ),
        WmSwitchRow(
          label: 'Contactless payments',
          value: contactless && !frozen,
          onChanged: frozen ? null : onContactless,
        ),
        WmSwitchRow(label: 'Online payments', value: online && !frozen, onChanged: frozen ? null : onOnline),
      ],
    );
  }

  Future<void> _toggleFreeze(BuildContext context, bool frozen) async {
    final dashboard = context.read<DashboardController>();
    final messenger = ScaffoldMessenger.of(context);
    await dashboard.setCardStatus(frozen ? CardStatus.active : CardStatus.frozen);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            frozen
                ? 'Card unfrozen. You can use it again.'
                : 'Card frozen. Payments are blocked until you unfreeze it.',
          ),
        ),
      );
  }

  void _showLimits(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final c = WmColors.of(context);
        Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: WmSpace.sm),
          child: Row(
            children: [
              Expanded(child: Text(label, style: WmText.body.copyWith(color: c.textPrimary))),
              Text(value, style: WmText.amount.copyWith(color: c.textPrimary)),
            ],
          ),
        );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Card limits', style: WmText.title.copyWith(color: c.textPrimary)),
                const SizedBox(height: WmSpace.md),
                row('Daily spending', 'USD 1,000.00'),
                row('Per payment', 'USD 500.00'),
                row('ATM withdrawals per day', 'USD 300.00'),
                const SizedBox(height: WmSpace.md),
                WmInfoRow(icon: Icons.info_outline, text: 'Changing limits is not part of this demo.'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({required this.icon, required this.label, required this.onTap, this.busy = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return Semantics(
      button: true,
      label: label,
      enabled: !busy,
      onTap: busy ? null : onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(WmRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: WmSpace.xs, horizontal: WmSpace.xs),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.border),
                ),
                child:
                    busy
                        ? Padding(
                          padding: const EdgeInsets.all(WmSpace.md),
                          child: CircularProgressIndicator(strokeWidth: 2, color: c.textSecondary),
                        )
                        : Icon(icon, color: c.textPrimary),
              ),
              const SizedBox(height: WmSpace.xs),
              Text(label, textAlign: TextAlign.center, style: WmText.caption.copyWith(color: c.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading your card',
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(WmSpace.screen),
        children: const [
          AspectRatio(aspectRatio: 1.586, child: WmSkeleton(height: double.infinity)),
          SizedBox(height: WmSpace.xl),
          WmSkeleton(height: 80),
          SizedBox(height: WmSpace.xl),
          WmSkeleton(height: WmSize.button, radius: WmRadius.pill),
        ],
      ),
    );
  }
}

class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover();

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return ColoredBox(
      color: c.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_outline, color: c.textSecondary, size: 32),
            const SizedBox(height: WmSpace.sm),
            Text('wiremit', style: WmText.title.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}
