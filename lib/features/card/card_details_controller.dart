import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/card_security.dart';
import '../../domain/models.dart';

/// "Show details" behind biometrics, auto-hidden after 30 seconds and
/// whenever the app leaves the foreground.
class CardDetailsController extends ChangeNotifier with WidgetsBindingObserver {
  CardDetailsController({
    required Authenticator authenticator,
    required CardSecretsService secrets,
    required PrivacyGuard privacy,
    this.revealFor = const Duration(seconds: 30),
  }) : _auth = authenticator,
       _secrets = secrets,
       _privacy = privacy {
    WidgetsBinding.instance.addObserver(this);
  }

  final Authenticator _auth;
  final CardSecretsService _secrets;
  final PrivacyGuard _privacy;
  final Duration revealFor;

  CardSecrets? _revealed;
  bool _authenticating = false;
  bool _obscured = false;
  int _secondsLeft = 0;
  String? _message;
  Timer? _timer;
  bool _disposed = false;

  /// Full details, or null while hidden.
  CardSecrets? get revealed => _revealed;
  bool get authenticating => _authenticating;

  /// True while the app is in the background / app switcher.
  bool get obscured => _obscured;
  int get secondsLeft => _secondsLeft;

  /// Feedback when authentication was not possible.
  String? get message => _message;

  Future<void> toggle() => _revealed == null ? reveal() : Future.sync(hide);

  Future<void> reveal() async {
    if (_authenticating) return;
    _authenticating = true;
    _message = null;
    _notify();
    final result = await _auth.authenticate("Confirm it's you to see your card details");
    if (result == AuthResult.success) {
      final secrets = await _secrets.fetch();
      if (_disposed) return;
      _revealed = secrets;
      _secondsLeft = revealFor.inSeconds;
      await _privacy.setSecure(true);
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        _secondsLeft--;
        if (_secondsLeft <= 0) {
          hide();
        } else {
          _notify();
        }
      });
    } else if (result == AuthResult.unavailable) {
      _message = 'Set up Face ID, a fingerprint or a screen lock on this phone to see your card details.';
    }
    _authenticating = false;
    _notify();
  }

  void hide() {
    _timer?.cancel();
    _timer = null;
    final wasShown = _revealed != null;
    _revealed = null;
    _secondsLeft = 0;
    if (wasShown) _privacy.setSecure(false);
    _notify();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final away = state != AppLifecycleState.resumed;
    if (away && _revealed != null) hide();
    if (away != _obscured) {
      _obscured = away;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (_revealed != null) _privacy.setSecure(false);
    _revealed = null;
    super.dispose();
  }
}
