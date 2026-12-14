import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../core/debug_flags.dart';
import '../domain/models.dart';

enum AuthResult { success, cancelled, unavailable }

/// Confirms the customer is present: biometrics, or the device passcode.
abstract class Authenticator {
  Future<AuthResult> authenticate(String reason);
}

class LocalAuthenticator implements Authenticator {
  LocalAuthenticator({required DebugFlags flags, LocalAuthentication? auth})
    : _flags = flags,
      _auth = auth ?? LocalAuthentication();

  final DebugFlags _flags;
  final LocalAuthentication _auth;

  @override
  Future<AuthResult> authenticate(String reason) async {
    if (_flags.bypassBiometrics) return AuthResult.success;
    try {
      if (!await _auth.isDeviceSupported()) return AuthResult.unavailable;
      final ok = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      return ok ? AuthResult.success : AuthResult.cancelled;
    } on PlatformException {
      return AuthResult.unavailable;
    }
  }
}

/// Fetches full card details. Only called after [Authenticator] succeeds.
abstract class CardSecretsService {
  Future<CardSecrets> fetch();
}

class MockCardSecretsService implements CardSecretsService {
  @override
  Future<CardSecrets> fetch() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Fictional test number (not a real card). Ends in 4417 to match the sample.
    return const CardSecrets(number: '4000123456784417', cvv: '123');
  }
}

/// Asks the platform to keep a screen out of screenshots and the app
/// switcher (FLAG_SECURE on Android). iOS has no equivalent flag, so there
/// the app covers the screen itself when it becomes inactive.
class PrivacyGuard {
  static const _channel = MethodChannel('wiremit/privacy');

  Future<void> setSecure(bool secure) async {
    try {
      await _channel.invokeMethod<void>('setSecure', secure);
    } on MissingPluginException {
      // iOS, tests: nothing to do.
    } on PlatformException {
      // Never let a privacy hint crash the screen.
    }
  }
}
