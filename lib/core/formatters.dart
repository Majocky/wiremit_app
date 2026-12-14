/// Pure formatting helpers. No packages: these few functions replace `intl`.
library;

final _thousands = RegExp(r'\B(?=(\d{3})+(?!\d))');

/// 124050 → "1,240.50". Negative values get a leading minus.
String formatAmount(int cents) {
  final negative = cents < 0;
  final abs = cents.abs();
  final whole = (abs ~/ 100).toString().replaceAllMapped(_thousands, (_) => ',');
  final fraction = (abs % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}$whole.$fraction';
}

/// 124050, "USD" → "USD 1,240.50".
String formatMoney(int cents, String currency) => '$currency ${formatAmount(cents)}';

/// "4417" → "•••• 4417".
String maskCard(String last4) => '•••• $last4';

/// "4000123456784417" → "4000 1234 5678 4417".
String groupCardNumber(String digits) {
  final clean = digits.replaceAll(RegExp(r'\D'), '');
  final buffer = StringBuffer();
  for (var i = 0; i < clean.length; i++) {
    if (i > 0 && i % 4 == 0) buffer.write(' ');
    buffer.write(clean[i]);
  }
  return buffer.toString();
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String _hhmm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// "Today, 08:12", "Yesterday, 19:40" or "3 Dec, 08:12" ("3 Dec 2025, 08:12"
/// for another year).
String formatActivityDate(DateTime date, {required DateTime now}) {
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today, ${_hhmm(date)}';
  if (diff == 1) return 'Yesterday, ${_hhmm(date)}';
  final year = date.year == now.year ? '' : ' ${date.year}';
  return '${date.day} ${_months[date.month - 1]}$year, ${_hhmm(date)}';
}

/// 42 → "0:42", 75 → "1:15".
String formatCountdown(int seconds) {
  final s = seconds < 0 ? 0 : seconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// "Tariro M." → "TM", "Rudo Moyo" → "RM", "kuda" → "K".
String initialsOf(String name) {
  final parts = name.replaceAll('.', ' ').split(' ').where((p) => p.trim().isNotEmpty).toList();
  return parts.take(2).map((p) => p[0].toUpperCase()).join();
}

/// "Good morning" before 12:00, "Good afternoon" before 17:00, else evening.
String greetingFor(DateTime now) {
  if (now.hour < 12) return 'Good morning';
  if (now.hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// 5242880 → "5 MB", 1536 → "1.5 KB".
String formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${_trim(kb)} KB';
  return '${_trim(kb / 1024)} MB';
}

String _trim(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}
