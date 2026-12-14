import 'package:flutter/foundation.dart';

/// Switches for showing unhappy paths. Toggled from Profile → Developer
/// options. The mock services read them on every call, so a change takes
/// effect on the next action.
class DebugFlags extends ChangeNotifier {
  bool _dashboardFails = false;
  bool _livenessCheckFails = false;
  bool _livenessTimesOut = false;
  bool _cardNotEligible = false;
  bool _bypassBiometrics = false;

  /// The dashboard repository throws instead of loading.
  bool get dashboardFails => _dashboardFails;
  set dashboardFails(bool v) => _set(() => _dashboardFails = v);

  /// The third liveness check fails.
  bool get livenessCheckFails => _livenessCheckFails;
  set livenessCheckFails(bool v) => _set(() => _livenessCheckFails = v);

  /// The second liveness check never completes, so it times out.
  bool get livenessTimesOut => _livenessTimesOut;
  set livenessTimesOut(bool v) => _set(() => _livenessTimesOut = v);

  /// Adding the card to a wallet fails with "not eligible".
  bool get cardNotEligible => _cardNotEligible;
  set cardNotEligible(bool v) => _set(() => _cardNotEligible = v);

  /// For emulators with no screen lock: "Show details" skips biometrics.
  bool get bypassBiometrics => _bypassBiometrics;
  set bypassBiometrics(bool v) => _set(() => _bypassBiometrics = v);

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }
}
