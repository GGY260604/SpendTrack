// lib/core/utils/date_utils.dart
//
// Date utilities for SpendTrack.
//
// Why centralize date logic?
// - Avoid duplicated date math
// - Prevent bugs when comparing DateTime with time component
// - Keep UI clean

/// Remove time part (keep only yyyy-mm-dd).
DateTime dateOnly(DateTime d) {
  return DateTime(d.year, d.month, d.day);
}

/// Check if two DateTime values are the same calendar day.
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Get the first day of the month for a given date.
DateTime startOfMonth(DateTime d) {
  return DateTime(d.year, d.month, 1);
}

/// Get the last day of the month.
DateTime endOfMonth(DateTime d) {
  final firstOfNextMonth = (d.month == 12)
      ? DateTime(d.year + 1, 1, 1)
      : DateTime(d.year, d.month + 1, 1);

  return firstOfNextMonth.subtract(const Duration(days: 1));
}

/// Build last 7 days ending at given date (inclusive).
List<DateTime> last7DaysEndingAt(DateTime endDate) {
  final end = dateOnly(endDate);
  final start = end.subtract(const Duration(days: 6));

  return List.generate(7, (i) {
    final d = start.add(Duration(days: i));
    return dateOnly(d);
  });
}

/// Format date as yyyy-mm-dd
String formatDate(DateTime d) {
  final yyyy = d.year.toString().padLeft(4, '0');
  final mm = d.month.toString().padLeft(2, '0');
  final dd = d.day.toString().padLeft(2, '0');
  return '$yyyy-$mm-$dd';
}

/// Short weekday label (Mon, Tue, etc.)
String weekdayShort(DateTime d) {
  switch (d.weekday) {
    case 1:
      return 'Mon';
    case 2:
      return 'Tue';
    case 3:
      return 'Wed';
    case 4:
      return 'Thu';
    case 5:
      return 'Fri';
    case 6:
      return 'Sat';
    case 7:
      return 'Sun';
    default:
      return '';
  }
}
