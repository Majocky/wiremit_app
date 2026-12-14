import 'dart:math';

import '../domain/models.dart';

const _names = [
  'Tariro M.',
  'Farai C.',
  'Nyasha K.',
  'Tendai B.',
  'Chipo N.',
  'Kuda Z.',
  'Rumbi D.',
  'Tatenda S.',
  'Vimbai P.',
  'Tapiwa G.',
  'Shamiso H.',
  'Simba R.',
  'ZESA Prepaid',
  'Econet Airtime',
  'OK Zimbabwe',
  'Harare City Council',
];

/// Builds [count] activity items from a fixed seed, so every launch and every
/// test sees the same list. The first item matches the wireframe
/// (Tariro M., USD 100.00, Pending, today 08:12).
List<Activity> generateActivities(int count, {required DateTime now, int seed = 42}) {
  final random = Random(seed);
  final newest = DateTime(now.year, now.month, now.day, 8, 12);
  return List<Activity>.generate(count, (i) {
    if (i == 0) {
      return Activity(
        id: 'act_0',
        name: 'Tariro M.',
        amountCents: 10000,
        currency: 'USD',
        date: newest,
        status: ActivityStatus.pending,
      );
    }
    // Most transfers succeed; a few are pending, failed or cancelled.
    final roll = random.nextInt(20);
    final status =
        roll < 14
            ? ActivityStatus.paid
            : roll < 17
            ? ActivityStatus.pending
            : roll < 19
            ? ActivityStatus.failed
            : ActivityStatus.cancelled;
    final minutesBack = i * 397 + random.nextInt(300);
    return Activity(
      id: 'act_$i',
      name: _names[random.nextInt(_names.length)],
      amountCents: (5 + random.nextInt(60)) * 500 + random.nextInt(100),
      currency: 'USD',
      date: newest.subtract(Duration(minutes: minutesBack)),
      status: status,
    );
  }, growable: false);
}
