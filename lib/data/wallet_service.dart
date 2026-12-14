import '../core/debug_flags.dart';

/// Provisioning a card into Apple Pay / Google Pay. A real implementation
/// would call PassKit or the Google Pay push-provisioning API; the flow and
/// the UI only see this interface (strategy pattern).
abstract class WalletService {
  /// Sends a one-time code to the customer's phone. Returns the masked number.
  Future<String> sendCode();

  /// True if the code is correct.
  Future<bool> verifyCode(String code);

  /// Throws [CardNotEligibleException] if the issuer declines.
  Future<void> provision();
}

class CardNotEligibleException implements Exception {
  const CardNotEligibleException();
}

class MockWalletService implements WalletService {
  MockWalletService({
    required DebugFlags flags,
    this.verifyDelay = const Duration(milliseconds: 700),
    this.provisionDelay = const Duration(milliseconds: 2400),
  }) : _flags = flags;

  final DebugFlags _flags;
  final Duration verifyDelay;
  final Duration provisionDelay;

  /// The only code that fails, per the brief.
  static const failingCode = '000000';

  @override
  Future<String> sendCode() async => '+263 77 *** 4567';

  @override
  Future<bool> verifyCode(String code) async {
    await Future<void>.delayed(verifyDelay);
    return code != failingCode;
  }

  @override
  Future<void> provision() async {
    await Future<void>.delayed(provisionDelay);
    if (_flags.cardNotEligible) throw const CardNotEligibleException();
  }
}
