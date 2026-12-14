import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';

import '../domain/models.dart';

/// Maps domain values to display labels and chip tones, so every screen
/// shows the same words and colours for the same state.

(String, ChipTone) activityChip(ActivityStatus s) => switch (s) {
  ActivityStatus.pending => ('Pending', ChipTone.warning),
  ActivityStatus.paid => ('Paid', ChipTone.success),
  ActivityStatus.failed => ('Failed', ChipTone.error),
  ActivityStatus.cancelled => ('Cancelled', ChipTone.neutral),
};

(String, ChipTone) cardStatusChip(CardStatus s) => switch (s) {
  CardStatus.active => ('Active', ChipTone.success),
  CardStatus.frozen => ('Frozen', ChipTone.neutral),
};

String documentLabel(DocumentType t) => switch (t) {
  DocumentType.passport => 'Passport',
  DocumentType.nationalId => 'National ID',
  DocumentType.licence => 'Licence',
};

String documentPageName(DocumentType t) => switch (t) {
  DocumentType.passport => 'Passport photo page',
  DocumentType.nationalId => 'National ID, front',
  DocumentType.licence => 'Driving licence, front',
};

String documentFramingHint(DocumentType t) => switch (t) {
  DocumentType.passport => 'Fit the photo page inside the frame',
  DocumentType.nationalId => 'Fit the front of your ID inside the frame',
  DocumentType.licence => 'Fit the front of your licence inside the frame',
};

/// Passport data pages are wider-short; ID-1 cards are 85.6 × 54 mm.
double documentAspectRatio(DocumentType t) => t == DocumentType.passport ? 1.42 : 1.586;

/// The wallet that belongs to the platform the app runs on.
WalletPlatform walletPlatformOf(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS
      ? WalletPlatform.apple
      : WalletPlatform.google;
}
