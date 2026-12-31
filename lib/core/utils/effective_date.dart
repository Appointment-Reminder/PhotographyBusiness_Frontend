/// Calendar days: which dated price applies on one, and what day it is for the
/// backend, which reads "today" in Paris.
library;

/// [date] without its time of day.
DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

/// `YYYY-MM-DD`, as written in [date]: no timezone shift.
String isoDay(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

/// The item in effect on [day]: the latest one whose effective day is [day] or
/// earlier, else the first one. Null only when there are none.
T? inEffectOn<T>(Iterable<T> items, DateTime day, DateTime Function(T) effectiveFrom) {
  // A List<T> even when [items] is a list of a subtype, or `orElse` throws.
  final sorted = List<T>.of(items)..sort((a, b) => effectiveFrom(a).compareTo(effectiveFrom(b)));
  if (sorted.isEmpty) return null;
  return sorted.lastWhere(
    (i) => !dayOf(effectiveFrom(i)).isAfter(dayOf(day)),
    orElse: () => sorted.first,
  );
}

/// Today's date in Paris at [now].
DateTime parisToday(DateTime now) {
  final utc = now.toUtc();
  // EU summer time: last Sunday of March to last Sunday of October, 01:00 UTC.
  DateTime switchIn(int month) {
    final last = DateTime.utc(utc.year, month, 31, 1);
    return last.subtract(Duration(days: last.weekday % 7));
  }

  final isSummer = !utc.isBefore(switchIn(3)) && utc.isBefore(switchIn(10));
  return dayOf(utc.add(Duration(hours: isSummer ? 2 : 1)));
}
