/// Helpers for weekdays (1 = Monday ... 7 = Sunday, like DateTime.weekday).
library;

const weekdayAbbreviations = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

String weekdayAbbreviation(int weekday) => weekdayAbbreviations[weekday - 1];
String weekdayLetter(int weekday) => weekdayLetters[weekday - 1];

/// {1, 4} -> "Mon, Thu"
String formatWeekdays(Set<int> weekdays) {
  if (weekdays.isEmpty) return 'Not scheduled';
  if (weekdays.length == 7) return 'Every day';
  final sorted = weekdays.toList()..sort();
  return sorted.map(weekdayAbbreviation).join(', ');
}
