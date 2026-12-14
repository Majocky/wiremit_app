import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/debug_flags.dart';
import 'package:wiremit_app/data/dashboard_dto.dart';
import 'package:wiremit_app/data/dashboard_repository.dart';
import 'package:wiremit_app/data/seed_activities.dart';
import 'package:wiremit_app/domain/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads the bundled JSON and maps it to the domain model', () async {
    final repo = MockDashboardRepository(flags: DebugFlags(), delay: Duration.zero);
    final d = await repo.load();
    expect(d.fullName, 'Rudo Moyo');
    expect(d.balanceCents, 124050);
    expect(d.currency, 'USD');
    expect(d.card.product, 'Wiremit Visa');
    expect(d.card.last4, '4417');
    expect(d.card.expiry, '08/29');
    expect(d.card.holderName, 'RUDO MOYO');
    expect(d.card.inWallet, isFalse);
    expect(d.identityStatus, IdentityStatus.notStarted);
    expect(d.activities.length, 1000);
  });

  test('the debug switch makes loading fail', () async {
    final flags = DebugFlags()..dashboardFails = true;
    final repo = MockDashboardRepository(flags: flags, delay: Duration.zero);
    expect(repo.load(), throwsA(isA<DashboardLoadException>()));
  });

  test('wallet and identity changes survive a reload', () async {
    final repo = MockDashboardRepository(flags: DebugFlags(), delay: Duration.zero);
    await repo.setCardInWallet(true);
    await repo.setIdentityStatus(IdentityStatus.inReview);
    final d = await repo.load();
    expect(d.card.inWallet, isTrue);
    expect(d.identityStatus, IdentityStatus.inReview);
  });

  test('a malformed payload is reported as a FormatException', () {
    expect(
      () => DashboardDto.fromJson({
        'customer': {'first_name': 1},
      }),
      throwsFormatException,
    );
  });

  test('seeded activities are the same every time and start with the wireframe row', () {
    final now = DateTime(2026, 12, 12, 10);
    final a = generateActivities(1000, now: now);
    final b = generateActivities(1000, now: now);
    expect(a.length, 1000);
    expect(a.first.name, 'Tariro M.');
    expect(a.first.amountCents, 10000);
    expect(a.first.status, ActivityStatus.pending);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].name, b[i].name);
      expect(a[i].amountCents, b[i].amountCents);
      expect(a[i].status, b[i].status);
    }
    // Newest first.
    for (var i = 1; i < a.length; i++) {
      expect(a[i].date.isBefore(a[i - 1].date), isTrue);
    }
  });

  test('card data never appears in toString', () {
    const secrets = CardSecrets(number: '4000123456784417', cvv: '123');
    expect(secrets.toString(), isNot(contains('4000')));
    expect(secrets.toString(), isNot(contains('123')));
  });
}
