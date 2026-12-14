import 'package:flutter/material.dart';

import '../tokens.dart';

enum WalletPlatform { apple, google }

extension WalletPlatformNames on WalletPlatform {
  /// The product name, written the way each brand guideline requires.
  String get walletName => switch (this) {
    WalletPlatform.apple => 'Apple Wallet',
    WalletPlatform.google => 'Google Wallet',
  };

  String get addLabel => 'Add to $walletName';
}

/// The platform's own "Add to … Wallet" button.
///
/// Follows the shape and wording rules of Apple's "Add to Apple Wallet"
/// guidelines (black badge, rounded rectangle, fixed wording, never
/// recoloured) and Google's "Add to Google Wallet" button guidelines
/// (black pill, fixed wording). In dark mode both get a thin light outline,
/// as each guideline asks for on dark backgrounds.
///
/// The glyph is a placeholder: the official badge artwork from each
/// vendor should be dropped in before release (see README).
class WmWalletButton extends StatelessWidget {
  const WmWalletButton({super.key, required this.platform, required this.onPressed});

  final WalletPlatform platform;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = platform == WalletPlatform.apple ? BorderRadius.circular(10) : BorderRadius.circular(WmRadius.pill);
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: platform.addLabel,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: black,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: isDark ? const BorderSide(color: Color(0xFFA6A6A6)) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: WmSize.button),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: WmSpace.xl, vertical: WmSpace.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wallet_outlined, color: white, size: WmSize.icon),
                  const SizedBox(width: WmSpace.sm),
                  Flexible(
                    child: Text(
                      platform.addLabel,
                      textAlign: TextAlign.center,
                      style: WmText.button.copyWith(color: white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
