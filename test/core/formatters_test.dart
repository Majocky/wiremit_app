import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/formatters.dart';

void main() {
  group('formatMoney', () {
    test('formats the sample balance', () {
      expect(formatMoney(124050, 'USD'), 'USD 1,240.50');
    });
    test('pads single-digit cents and handles zero', () {
      expect(formatMoney(105, 'USD'), 'USD 1.05');
      expect(formatMoney(0, 'USD'), 'USD 0.00');
    });
    test('groups millions and keeps the sign', () {
      expect(formatAmount(123456789), '1,234,567.89');
      expect(formatAmount(-2500), '-25.00');
    });
  });

  group('card numbers', () {
    test('masks to the last four digits', () {
      expect(maskCard('4417'), '•••• 4417');
    });
    test('groups a full number in fours', () {
      expect(groupCardNumber('4000123456784417'), '4000 1234 5678 4417');
      expect(groupCardNumber('4000-1234 5678x4417'), '4000 1234 5678 4417');
    });
  });

  group('formatActivityDate', () {
    final now = DateTime(2026, 12, 12, 15, 0);
    test('today and yesterday', () {
      expect(formatActivityDate(DateTime(2026, 12, 12, 8, 12), now: now), 'Today, 08:12');
      expect(formatActivityDate(DateTime(2026, 12, 11, 19, 5), now: now), 'Yesterday, 19:05');
    });
    test('older dates, and the year when it differs', () {
      expect(formatActivityDate(DateTime(2026, 12, 3, 9, 30), now: now), '3 Dec, 09:30');
      expect(formatActivityDate(DateTime(2025, 1, 31, 23, 59), now: now), '31 Jan 2025, 23:59');
    });
  });

  test('formatCountdown', () {
    expect(formatCountdown(42), '0:42');
    expect(formatCountdown(75), '1:15');
    expect(formatCountdown(0), '0:00');
    expect(formatCountdown(-3), '0:00');
  });

  test('initialsOf', () {
    expect(initialsOf('Tariro M.'), 'TM');
    expect(initialsOf('Rudo Moyo'), 'RM');
    expect(initialsOf('kuda'), 'K');
    expect(initialsOf('Harare City Council'), 'HC');
  });

  test('greetingFor', () {
    expect(greetingFor(DateTime(2026, 1, 1, 7)), 'Good morning');
    expect(greetingFor(DateTime(2026, 1, 1, 13)), 'Good afternoon');
    expect(greetingFor(DateTime(2026, 1, 1, 20)), 'Good evening');
  });

  test('formatFileSize', () {
    expect(formatFileSize(512), '512 B');
    expect(formatFileSize(1536), '1.5 KB');
    expect(formatFileSize(5 * 1024 * 1024), '5 MB');
  });
}
