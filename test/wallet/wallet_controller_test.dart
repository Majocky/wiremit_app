import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/debug_flags.dart';
import 'package:wiremit_app/data/wallet_service.dart';
import 'package:wiremit_app/features/wallet/wallet_controller.dart';

void main() {
  late DebugFlags flags;
  late bool added;

  WalletController build() => WalletController(
    service: MockWalletService(flags: flags, verifyDelay: Duration.zero, provisionDelay: Duration.zero),
    onAdded: () async => added = true,
  );

  setUp(() {
    flags = DebugFlags();
    added = false;
  });

  test('cannot submit until the code is complete and the terms are accepted', () {
    final c = build();
    expect(c.canSubmit, isFalse);
    c.setCode('123456');
    expect(c.canSubmit, isFalse);
    c.setTermsAccepted(true);
    expect(c.canSubmit, isTrue);
    c.setCode('123');
    expect(c.canSubmit, isFalse);
    c.dispose();
  });

  test('any 6-digit code except 000000 adds the card', () async {
    final c =
        build()
          ..setCode('482913')
          ..setTermsAccepted(true);
    await c.submit();
    expect(c.step, WalletStep.added);
    expect(added, isTrue);
    c.dispose();
  });

  test('000000 fails with tries left, then locks after three attempts', () async {
    final c = build()..setTermsAccepted(true);
    for (var i = 1; i <= 2; i++) {
      c.setCode('000000');
      await c.submit();
      expect(c.step, WalletStep.confirm);
      expect(c.codeError, contains('${3 - i}'));
      expect(c.code, isEmpty, reason: 'the boxes are cleared after a wrong code');
    }
    c.setCode('000000');
    await c.submit();
    expect(c.step, WalletStep.failed);
    expect(c.failure, WalletFailure.tooManyAttempts);
    expect(added, isFalse);
    c.dispose();
  });

  test('a wrong code then the right one still works', () async {
    final c = build()..setTermsAccepted(true);
    c.setCode('000000');
    await c.submit();
    c.setCode('111111');
    await c.submit();
    expect(c.step, WalletStep.added);
    c.dispose();
  });

  test('card not eligible ends in a failure and nothing is added', () async {
    flags.cardNotEligible = true;
    final c =
        build()
          ..setCode('123456')
          ..setTermsAccepted(true);
    await c.submit();
    expect(c.step, WalletStep.failed);
    expect(c.failure, WalletFailure.notEligible);
    expect(added, isFalse);
    c.dispose();
  });
}
