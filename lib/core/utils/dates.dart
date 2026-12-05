/// Small date helpers, so the app does not need an extra package.
library;

import 'package:fithubz/core/utils/weekdays.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// "Today", "Yesterday" or "Mon 30 Nov" (with the year if not this year).
String formatDay(DateTime date, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final day = dateOnly(date);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Today';
  if (difference == 1) return 'Yesterday';
  final text = '${weekdayAbbreviation(date.weekday)} ${date.day} ${_months[date.month - 1]}';
  return date.year == today.year ? text : '$text ${date.year}';
}

/// "14:05"
String formatTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

/// "1 h 30 min" or "45 min"
String formatDuration(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

/// Monday 00:00 of the week [date] is in.
DateTime startOfWeek(DateTime date) =>
    dateOnly(date).subtract(Duration(days: date.weekday - DateTime.monday));
