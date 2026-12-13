/// Pomocne funkcije za formatiranje datuma i vremena na srpskom jeziku.
class DateFormatter {
  DateFormatter._();

  static const List<String> _monthsShort = [
    'jan',
    'feb',
    'mar',
    'apr',
    'maj',
    'jun',
    'jul',
    'avg',
    'sep',
    'okt',
    'nov',
    'dec',
  ];

  static const List<String> _weekdaysShort = [
    'Pon',
    'Uto',
    'Sre',
    'Cet',
    'Pet',
    'Sub',
    'Ned',
  ];

  static String twoDigits(int value) => value.toString().padLeft(2, '0');

  /// Primer: "18. dec 2026."
  static String formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day}. ${_monthsShort[local.month - 1]} ${local.year}.';
  }

  /// Primer: "19:30"
  static String formatTime(DateTime date) {
    final local = date.toLocal();
    return '${twoDigits(local.hour)}:${twoDigits(local.minute)}';
  }

  /// Primer: "Pet, 18. dec • 19:30"
  static String formatEventDateTime(DateTime date) {
    final local = date.toLocal();
    final weekday = _weekdaysShort[local.weekday - 1];
    return '$weekday, ${local.day}. ${_monthsShort[local.month - 1]} • ${formatTime(local)}';
  }

  /// Relativno vreme za komentare (npr. "Pre 5 min").
  static String formatRelative(DateTime date) {
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.inMinutes < 1) return 'Upravo sada';
    if (diff.inMinutes < 60) return 'Pre ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Pre ${diff.inHours} h';
    if (diff.inDays < 7) return 'Pre ${diff.inDays} d';
    return formatDate(date);
  }

  /// Provera da li su dva datuma isti kalendarski dan.
  static bool isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }
}
