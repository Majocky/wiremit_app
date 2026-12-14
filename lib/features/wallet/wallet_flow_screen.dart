import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../app/routes.dart';
import '../../app/services.dart';
import '../../core/formatters.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_controller.dart';
import 'wallet_controller.dart';

void openWalletFlow(BuildContext context, WalletPlatform platform) {
  Navigator.of(context).push(wmRoute<void>(context, WalletFlowScreen(platform: platform)));
}

/// Screen 3 (Confirm) plus the adding, Card added and failure states.
/// One route; the body switches on [WalletController.step].
class WalletFlowScreen extends StatelessWidget {
  const WalletFlowScreen({super.key, required this.platform});

  final WalletPlatform platform;

  @override
  Widget build(BuildContext context) {
    final services = context.read<AppServices>();
    final dashboard = context.read<DashboardController>();
    return ChangeNotifierProvider(
      create: (_) => WalletController(service: services.walletService, onAdded: dashboard.markCardInWallet)..start(),
      child: _WalletFlowView(platform: platform),
    );
  }
}

class _WalletFlowView extends StatelessWidget {
  const _WalletFlowView({required this.platform});

  final WalletPlatform platform;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WalletController>();
    final card = context.select<DashboardController, CardInfo?>((d) => d.data?.card);
    final step = controller.step;

    return PopScope(
      // Don't let a back gesture interrupt provisioning half-way.
      canPop: step != WalletStep.adding,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              WmTopBar(
                title: platform.addLabel,
                action: switch (step) {
                  WalletStep.confirm => WmTopBarAction.back,
                  WalletStep.adding => WmTopBarAction.none,
                  _ => WmTopBarAction.close,
                },
                onAction: step == WalletStep.confirm ? null : () => _finish(context),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: WmMotion.of(context),
                  switchInCurve: WmMotion.curve,
                  child: switch (step) {
                    WalletStep.confirm => _ConfirmStep(key: const ValueKey('confirm'), platform: platform, card: card),
                    WalletStep.adding => _AddingStep(key: const ValueKey('adding'), platform: platform),
                    WalletStep.added => _AddedStep(key: const ValueKey('added'), platform: platform, card: card),
                    WalletStep.failed => _FailedStep(
                      key: const ValueKey('failed'),
                      platform: platform,
                      failure: controller.failure!,
                    ),
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back to the card screen (or the dashboard if we came from there).
void _finish(BuildContext context) {
  final nav = Navigator.of(context);
  nav.popUntil((r) => r.settings.name == Routes.cardDetails || r.isFirst);
}

/// Layout shared by every step: scrolling content, actions pinned below.
class _StepLayout extends StatelessWidget {
  const _StepLayout({required this.content, required this.actions});

  final List<Widget> content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
            children: content,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(WmSpace.screen, WmSpace.sm, WmSpace.screen, WmSpace.lg),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: actions),
        ),
      ],
    );
  }
}

class _CardSummary extends StatelessWidget {
  const _CardSummary({required this.card});
  final CardInfo? card;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final card = this.card;
    if (card == null) return const WmSkeleton(height: 64);
    final holder = card.holderName.split(' ').map((w) => w[0] + w.substring(1).toLowerCase()).join(' ');
    return Semantics(
      label: '${card.product} ending ${card.last4}, $holder, expires ${card.expiry}',
      excludeSemantics: true,
      child: WmPanel(
        color: c.surfaceMuted,
        padding: const EdgeInsets.all(WmSpace.md),
        child: Row(
          children: [
            const WmCardThumbnail(width: 64),
            const SizedBox(width: WmSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${card.product} ${maskCard(card.last4)}',
                    style: WmText.body.copyWith(fontWeight: FontWeight.w500, color: c.textPrimary),
                  ),
                  Text('$holder · Expires ${card.expiry}', style: WmText.caption.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmStep extends StatefulWidget {
  const _ConfirmStep({super.key, required this.platform, required this.card});

  final WalletPlatform platform;
  final CardInfo? card;

  @override
  State<_ConfirmStep> createState() => _ConfirmStepState();
}

class _ConfirmStepState extends State<_ConfirmStep> {
  final _code = TextEditingController();
  int _seenVersion = 0;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final controller = context.watch<WalletController>();

    // Clear the boxes after a wrong code or a resend.
    if (controller.codeVersion != _seenVersion) {
      _seenVersion = controller.codeVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _code.clear();
      });
    }

    return _StepLayout(
      content: [
        _CardSummary(card: widget.card),
        const SizedBox(height: WmSpace.xl),
        Semantics(header: true, child: Text("Confirm it's you", style: WmText.title.copyWith(color: c.textPrimary))),
        const SizedBox(height: WmSpace.xs),
        Text(
          controller.sentTo == null
              ? 'Sending a 6-digit code to your phone…'
              : 'We sent a 6-digit code to ${controller.sentTo}.',
          style: WmText.caption.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: WmSpace.lg),
        WmCodeInput(
          controller: _code,
          enabled: !controller.verifying,
          errorText: controller.codeError,
          onChanged: controller.setCode,
        ),
        const SizedBox(height: WmSpace.sm),
        Center(
          child:
              controller.canResend
                  ? WmTextButton(label: 'Resend code', onPressed: controller.resend)
                  : ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: WmSize.touch),
                    child: Center(
                      child: Text(
                        'Resend code in ${formatCountdown(controller.secondsLeft)}',
                        style: WmText.caption.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ),
        ),
        const SizedBox(height: WmSpace.sm),
        WmCheckboxRow(
          value: controller.termsAccepted,
          onChanged: controller.setTermsAccepted,
          child: Text.rich(
            TextSpan(
              text: 'I agree to the ',
              style: WmText.caption.copyWith(color: c.textPrimary),
              children: [
                TextSpan(
                  text: 'card terms for digital wallets',
                  style: WmText.caption.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: WmTextButton(
            label: 'Read the terms',
            semanticLabel: 'Read the card terms for digital wallets',
            onPressed: () => _showTerms(context, widget.platform),
          ),
        ),
      ],
      actions: [
        WmPrimaryButton(
          label: 'Verify and add card',
          busy: controller.verifying,
          onPressed: controller.canSubmit ? controller.submit : null,
        ),
        const SizedBox(height: WmSpace.xs),
        Center(
          child: WmTextButton(label: 'Cancel', color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
        ),
      ],
    );
  }

  void _showTerms(BuildContext context, WalletPlatform platform) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final c = WmColors.of(context);
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Card terms for digital wallets', style: WmText.title.copyWith(color: c.textPrimary)),
                const SizedBox(height: WmSpace.md),
                for (final line in [
                  'Adding your card lets you pay with ${platform.walletName}. Your Wiremit card terms still apply.',
                  'Shops never see your card number. ${platform.walletName} uses a separate device number.',
                  'You can remove the card from ${platform.walletName} or freeze it in Wiremit at any time.',
                  'Report a lost or stolen phone to us straight away so we can suspend the card on that device.',
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: WmSpace.md),
                    child: Text(line, style: WmText.body.copyWith(color: c.textPrimary)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddingStep extends StatelessWidget {
  const _AddingStep({super.key, required this.platform});
  final WalletPlatform platform;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    final reduced = WmMotion.reduced(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(WmSpace.screen),
        child: Semantics(
          liveRegion: true,
          label: 'Adding your card to ${platform.walletName}. This takes a few seconds.',
          excludeSemantics: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const WmCardThumbnail(width: 160),
              const SizedBox(height: WmSpace.xl),
              Text(
                'Adding your card to ${platform.walletName}',
                textAlign: TextAlign.center,
                style: WmText.title.copyWith(color: c.textPrimary),
              ),
              const SizedBox(height: WmSpace.sm),
              Text(
                'This takes a few seconds. Please keep the app open.',
                textAlign: TextAlign.center,
                style: WmText.body.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: WmSpace.xl),
              if (!reduced)
                ClipRRect(
                  borderRadius: BorderRadius.circular(WmRadius.pill),
                  child: const SizedBox(width: 200, child: LinearProgressIndicator(minHeight: 4)),
                )
              else
                Text('Working…', style: WmText.caption.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Undrawn screen: "Card added".
class _AddedStep extends StatelessWidget {
  const _AddedStep({super.key, required this.platform, required this.card});
  final WalletPlatform platform;
  final CardInfo? card;

  @override
  Widget build(BuildContext context) {
    final last4 = card?.last4 ?? '';
    return _StepLayout(
      content: [
        const SizedBox(height: WmSpace.xl),
        WmResultView(
          icon: Icons.check,
          tone: ChipTone.success,
          title: 'Card added',
          message: 'Your Wiremit Visa ${maskCard(last4)} is ready to use in ${platform.walletName}.',
          children: [
            _CardSummary(card: card),
            const SizedBox(height: WmSpace.lg),
            const WmInfoRow(
              icon: Icons.contactless_outlined,
              text: 'Hold your phone near the card reader to pay, wherever you see the contactless symbol.',
            ),
            WmInfoRow(
              icon: Icons.lock_outline,
              text: 'Shops never see your card number. ${platform.walletName} uses a separate device number.',
            ),
          ],
        ),
      ],
      actions: [WmPrimaryButton(label: 'Done', onPressed: () => _finish(context))],
    );
  }
}

class _FailedStep extends StatelessWidget {
  const _FailedStep({super.key, required this.platform, required this.failure});
  final WalletPlatform platform;
  final WalletFailure failure;

  @override
  Widget build(BuildContext context) {
    final (icon, tone, title, message) = switch (failure) {
      WalletFailure.tooManyAttempts => (
        Icons.lock_clock_outlined,
        ChipTone.error,
        "We couldn't confirm it's you",
        'The code was wrong 3 times, so we stopped here to keep your card safe. '
            'Wait a few minutes, then try again with a new code.',
      ),
      WalletFailure.notEligible => (
        Icons.credit_card_off_outlined,
        ChipTone.warning,
        "Your card can't be added yet",
        '${platform.walletName} did not accept this card right now. This can happen while '
            'your identity is being checked. Your card still works for online and in-store payments.',
      ),
    };
    return _StepLayout(
      content: [
        const SizedBox(height: WmSpace.xl),
        WmResultView(
          icon: icon,
          tone: tone,
          title: title,
          message: message,
          children: const [WmInfoRow(icon: Icons.shield_outlined, text: 'Nothing was added and no money has moved.')],
        ),
      ],
      actions: [
        WmPrimaryButton(label: 'Back to my card', onPressed: () => _finish(context)),
        const SizedBox(height: WmSpace.xs),
        Center(
          child: WmTextButton(
            label: 'Contact support',
            onPressed:
                () =>
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(const SnackBar(content: Text('Support: call +263 242 000 000 (demo)'))),
          ),
        ),
      ],
    );
  }
}
