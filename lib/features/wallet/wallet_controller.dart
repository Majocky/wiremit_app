import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/validators.dart';
import '../../data/wallet_service.dart';

enum WalletStep { confirm, adding, added, failed }

enum WalletFailure { tooManyAttempts, notEligible }

/// Flow A after "Add to … Wallet": one-time code with a resend timer,
/// terms, adding progress, then Card added or a failure.
class WalletController extends ChangeNotifier {
  WalletController({
    required WalletService service,
    required Future<void> Function() onAdded,
    this.resendAfter = const Duration(seconds: 45),
    this.maxAttempts = 3,
  }) : _service = service,
       _onAdded = onAdded;

  final WalletService _service;
  final Future<void> Function() _onAdded;
  final Duration resendAfter;
  final int maxAttempts;

  WalletStep _step = WalletStep.confirm;
  WalletFailure? _failure;
  String _code = '';
  String? _codeError;
  String? _sentTo;
  bool _termsAccepted = false;
  bool _verifying = false;
  int _wrongAttempts = 0;
  int _secondsLeft = 0;
  int _codeVersion = 0;
  Timer? _timer;
  bool _disposed = false;

  WalletStep get step => _step;
  WalletFailure? get failure => _failure;
  String get code => _code;
  String? get codeError => _codeError;
  String? get sentTo => _sentTo;
  bool get termsAccepted => _termsAccepted;
  bool get verifying => _verifying;
  int get wrongAttempts => _wrongAttempts;
  int get attemptsLeft => maxAttempts - _wrongAttempts;
  int get secondsLeft => _secondsLeft;
  bool get canResend => _secondsLeft == 0 && !_verifying;

  /// Changes whenever the code field should be cleared (wrong code, resend).
  int get codeVersion => _codeVersion;

  bool get canSubmit => isValidOtp(_code) && _termsAccepted && !_verifying;

  /// Sends the first code and starts the resend countdown.
  Future<void> start() async {
    _sentTo = await _service.sendCode();
    _startCountdown();
  }

  void setCode(String value) {
    _code = value;
    _codeError = null;
    _notify();
  }

  void setTermsAccepted(bool value) {
    _termsAccepted = value;
    _notify();
  }

  Future<void> resend() async {
    if (!canResend) return;
    _code = '';
    _codeError = null;
    _codeVersion++;
    _sentTo = await _service.sendCode();
    _startCountdown();
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    _verifying = true;
    _notify();

    final ok = await _service.verifyCode(_code);
    if (_disposed) return;
    _verifying = false;

    if (!ok) {
      _wrongAttempts++;
      _code = '';
      _codeVersion++;
      if (_wrongAttempts >= maxAttempts) {
        _fail(WalletFailure.tooManyAttempts);
      } else {
        _codeError =
            "That code didn't match. You have $attemptsLeft "
            "${attemptsLeft == 1 ? 'try' : 'tries'} left.";
        _notify();
      }
      return;
    }

    _timer?.cancel();
    _step = WalletStep.adding;
    _notify();
    try {
      await _service.provision();
      await _onAdded();
      _step = WalletStep.added;
      _notify();
    } on CardNotEligibleException {
      _fail(WalletFailure.notEligible);
    }
  }

  void _fail(WalletFailure failure) {
    _timer?.cancel();
    _failure = failure;
    _step = WalletStep.failed;
    _notify();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = resendAfter.inSeconds;
    _notify();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _secondsLeft--;
      if (_secondsLeft <= 0) {
        _secondsLeft = 0;
        t.cancel();
      }
      _notify();
    });
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
