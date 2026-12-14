import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

/// Every component in each of its states, switchable between light and
/// dark independently of the app theme.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late bool _dark = Theme.of(context).brightness == Brightness.dark;
  final _code = TextEditingController(text: '481');
  String _segment = 'Passport';
  bool _switch = true;
  bool _check = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = _dark ? buildWmTheme(WmColors.dark, Brightness.dark) : buildWmTheme(WmColors.light, Brightness.light);

    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final c = WmColors.of(context);
          Widget section(String title) => Padding(
            padding: const EdgeInsets.only(top: WmSpace.xl, bottom: WmSpace.md),
            child: Semantics(header: true, child: Text(title, style: WmText.heading.copyWith(color: c.textPrimary))),
          );
          Widget caption(String text) => Padding(
            padding: const EdgeInsets.only(bottom: WmSpace.xs, top: WmSpace.sm),
            child: Text(text, style: WmText.caption.copyWith(color: c.textSecondary)),
          );

          return Scaffold(
            backgroundColor: c.background,
            body: SafeArea(
              child: Column(
                children: [
                  WmTopBar(
                    title: 'Component gallery',
                    trailing: WmIconButton(
                      icon: _dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      label: _dark ? 'Show light theme' : 'Show dark theme',
                      onPressed: () => setState(() => _dark = !_dark),
                    ),
                  ),
                  Expanded(
                    child: DefaultTextStyle(
                      style: WmText.body.copyWith(color: c.textPrimary),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(WmSpace.screen, 0, WmSpace.screen, WmSpace.xxl),
                        children: [
                          Text(
                            _dark ? 'Dark theme' : 'Light theme',
                            style: WmText.caption.copyWith(color: c.textSecondary),
                          ),
                          section('Type scale'),
                          Text('USD 1,240.50', style: WmText.display.copyWith(color: c.textPrimary)),
                          Text('Title 22/28', style: WmText.title.copyWith(color: c.textPrimary)),
                          Text('Heading 17/24', style: WmText.heading.copyWith(color: c.textPrimary)),
                          Text('Body 15/22', style: WmText.body.copyWith(color: c.textPrimary)),
                          Text('Caption 13/18', style: WmText.caption.copyWith(color: c.textSecondary)),
                          section('Colours'),
                          Wrap(
                            spacing: WmSpace.sm,
                            runSpacing: WmSpace.sm,
                            children: [
                              for (final (name, color) in [
                                ('primary', c.primary),
                                ('pressed', c.primaryPressed),
                                ('background', c.background),
                                ('surface', c.surface),
                                ('text 1', c.textPrimary),
                                ('text 2', c.textSecondary),
                                ('border', c.border),
                                ('success', c.success),
                                ('warning', c.warning),
                                ('error', c.error),
                              ])
                                _Swatch(name: name, color: color),
                            ],
                          ),
                          section('Buttons'),
                          caption('Primary: enabled, disabled, busy'),
                          WmPrimaryButton(label: 'Verify and add card', onPressed: () {}),
                          const SizedBox(height: WmSpace.sm),
                          const WmPrimaryButton(label: 'Verify and add card', onPressed: null),
                          const SizedBox(height: WmSpace.sm),
                          WmPrimaryButton(label: 'Submit', busy: true, onPressed: () {}),
                          caption('Secondary: enabled, disabled'),
                          WmSecondaryButton(label: 'Retake', onPressed: () {}),
                          const SizedBox(height: WmSpace.sm),
                          const WmSecondaryButton(label: 'Retake', onPressed: null),
                          caption('Text: enabled, disabled'),
                          Row(
                            children: [
                              WmTextButton(label: 'See all', onPressed: () {}),
                              const WmTextButton(label: 'Resend code', onPressed: null),
                            ],
                          ),
                          section('Wallet buttons'),
                          WmWalletButton(platform: WalletPlatform.apple, onPressed: () {}),
                          const SizedBox(height: WmSpace.sm),
                          WmWalletButton(platform: WalletPlatform.google, onPressed: () {}),
                          section('Amount display'),
                          const WmAmountDisplay(currency: 'USD', amount: '1,240.50'),
                          const WmAmountDisplay(currency: 'USD', amount: '1,240.50', hidden: true),
                          section('Status chips'),
                          const Wrap(
                            spacing: WmSpace.sm,
                            runSpacing: WmSpace.sm,
                            children: [
                              WmStatusChip(label: 'Pending', tone: ChipTone.warning),
                              WmStatusChip(label: 'Paid', tone: ChipTone.success),
                              WmStatusChip(label: 'Active', tone: ChipTone.success),
                              WmStatusChip(label: 'Failed', tone: ChipTone.error),
                              WmStatusChip(label: 'Cancelled', tone: ChipTone.neutral),
                              WmStatusChip(label: 'In Apple Wallet', tone: ChipTone.success, icon: Icons.check),
                            ],
                          ),
                          section('Card tile'),
                          WmCardTile(
                            title: 'Wiremit Visa',
                            subtitle: '•••• 4417',
                            onTap: () {},
                            trailing: const WmStatusChip(label: 'Not in wallet', tone: ChipTone.neutral),
                          ),
                          const SizedBox(height: WmSpace.sm),
                          const WmCardArt(number: '••••  ••••  ••••  4417', holder: 'RUDO MOYO', expiry: '08/29'),
                          section('List row'),
                          const WmListRow(
                            leading: WmAvatar(initials: 'TM'),
                            title: 'Tariro M.',
                            subtitle: 'Today, 08:12',
                            trailingText: 'USD 100.00',
                            trailingChip: WmStatusChip(label: 'Pending', tone: ChipTone.warning),
                          ),
                          const WmListRow(
                            leading: WmAvatar(initials: 'FC'),
                            title: 'Farai C.',
                            subtitle: 'Yesterday, 19:40',
                            trailingText: 'USD 45.20',
                            trailingChip: WmStatusChip(label: 'Failed', tone: ChipTone.error),
                          ),
                          WmSwitchRow(
                            label: 'Contactless payments',
                            value: _switch,
                            onChanged: (v) => setState(() => _switch = v),
                          ),
                          const WmSwitchRow(label: 'Online payments (disabled)', value: false, onChanged: null),
                          WmCheckboxRow(
                            value: _check,
                            onChanged: (v) => setState(() => _check = v),
                            child: const Text('I agree to the card terms for digital wallets'),
                          ),
                          section('Segmented control'),
                          WmSegmentedControl<String>(
                            segments: const [
                              WmSegment('Passport', 'Passport'),
                              WmSegment('National ID', 'National ID'),
                              WmSegment('Licence', 'Licence'),
                            ],
                            selected: _segment,
                            onChanged: (v) => setState(() => _segment = v),
                          ),
                          section('Code input'),
                          caption('Typing'),
                          WmCodeInput(controller: _code),
                          caption('Error'),
                          const WmCodeInput(errorText: "That code didn't match. You have 2 tries left."),
                          caption('Disabled'),
                          const WmCodeInput(enabled: false),
                          section('Camera frame'),
                          const WmDocumentFrame(child: Center(child: Text('Camera preview'))),
                          const SizedBox(height: WmSpace.sm),
                          const WmDocumentFrame(
                            highlight: true,
                            aspectRatio: 1.586,
                            child: Center(child: Text('Captured')),
                          ),
                          const SizedBox(height: WmSpace.md),
                          const Row(
                            children: [
                              Expanded(child: WmFaceOval(progress: 0, child: SizedBox.expand())),
                              SizedBox(width: WmSpace.sm),
                              Expanded(child: WmFaceOval(progress: 0.6, child: SizedBox.expand())),
                              SizedBox(width: WmSpace.sm),
                              Expanded(
                                child: WmFaceOval(progress: 0.4, tone: WmOvalTone.warning, child: SizedBox.expand()),
                              ),
                            ],
                          ),
                          const SizedBox(height: WmSpace.md),
                          const Wrap(
                            spacing: WmSpace.sm,
                            runSpacing: WmSpace.sm,
                            children: [
                              WmTipChip(label: 'Look straight', done: true),
                              WmTipChip(label: 'Blink', active: true),
                              WmTipChip(label: 'Smile'),
                            ],
                          ),
                          section('Step indicator'),
                          const WmStepIndicator(current: 1, total: 3, label: 'Identity document'),
                          const SizedBox(height: WmSpace.md),
                          const WmStepIndicator(current: 2, total: 3, label: 'Liveness'),
                          const SizedBox(height: WmSpace.md),
                          const WmStepIndicator(current: 3, total: 3, label: 'Review'),
                          section('Skeleton'),
                          const WmSkeleton(height: 56),
                          section('Result view'),
                          const WmResultView(
                            icon: Icons.check,
                            tone: ChipTone.success,
                            title: 'Card added',
                            message: 'Your Wiremit Visa •••• 4417 is ready to use.',
                          ),
                          const SizedBox(height: WmSpace.lg),
                          const WmResultView(
                            icon: Icons.face_outlined,
                            tone: ChipTone.warning,
                            title: "Let's try that again",
                            message: 'Find even light and take it slowly.',
                            children: [WmInfoRow(icon: Icons.wb_sunny_outlined, text: 'Face a window or a lamp.')],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color});
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = WmColors.of(context);
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(WmRadius.input),
              border: Border.all(color: c.border),
            ),
          ),
          const SizedBox(height: WmSpace.xs),
          Text(name, style: WmText.caption.copyWith(color: c.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
