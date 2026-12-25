import 'profile_repository.dart';

/// Čistá logika kalendáře tréninků (bez UI), aby šla snadno testovat.

const List<String> kMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> kMonthShortNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Kolik prázdných buněk je před 1. dnem měsíce (týden začíná v pondělí).
int leadingBlanks(int year, int month) => DateTime(year, month).weekday - 1;

/// Měsíce od nejnovějšího (aktuálního) po nejstarší s tréninkem.
///
/// Vždy aspoň [minMonths] měsíců, aby kalendář nebyl při prázdné historii
/// úplně prázdný.
List<DateTime> calendarMonths(
  Iterable<DateTime> workoutDates,
  DateTime now, {
  int minMonths = 3,
}) {
  var earliest = DateTime(now.year, now.month - (minMonths - 1));
  for (final date in workoutDates) {
    final month = DateTime(date.year, date.month);
    if (month.isBefore(earliest)) earliest = month;
  }
  final months = <DateTime>[];
  var cursor = DateTime(now.year, now.month);
  while (!cursor.isBefore(earliest)) {
    months.add(cursor);
    cursor = DateTime(cursor.year, cursor.month - 1);
  }
  return months;
}

/// Roky od nejnovějšího (aktuálního) po nejstarší s tréninkem.
List<int> calendarYears(Iterable<DateTime> workoutDates, DateTime now) {
  var earliest = now.year;
  for (final date in workoutDates) {
    if (date.year < earliest) earliest = date.year;
  }
  return [for (var y = now.year; y >= earliest; y--) y];
}

int workoutsInMonth(Map<DateTime, int> counts, int year, int month) {
  var total = 0;
  counts.forEach((day, count) {
    if (day.year == year && day.month == month) total += count;
  });
  return total;
}

int workoutsInYear(Map<DateTime, int> counts, int year) {
  var total = 0;
  counts.forEach((day, count) {
    if (day.year == year) total += count;
  });
  return total;
}

/// Týdny roku jako sloupce po 7 dnech (pondělí až neděle) pro heatmapu.
/// Dny mimo daný rok jsou `null`.
List<List<DateTime?>> yearWeeks(int year) {
  final first = DateTime(year);
  final last = DateTime(year, 12, 31);
  // Pondělí týdne, ve kterém je 1. leden.
  var weekStart = DateTime(year, 1, 1 - (first.weekday - 1));
  final weeks = <List<DateTime?>>[];
  while (!weekStart.isAfter(last)) {
    weeks.add([
      for (var i = 0; i < 7; i++)
        () {
          final day = DateTime(
            weekStart.year,
            weekStart.month,
            weekStart.day + i,
          );
          return day.year == year ? day : null;
        }(),
    ]);
    weekStart = DateTime(weekStart.year, weekStart.month, weekStart.day + 7);
  }
  return weeks;
}

/// Workouty, které proběhly v daný den (nejnovější první).
List<WorkoutHistoryEntry> entriesOnDay(
  List<WorkoutHistoryEntry> entries,
  DateTime day,
) {
  final target = dayOf(day);
  return entries.where((e) => dayOf(e.createdAt) == target).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

/// Index sloupce (týdne) v [yearWeeks], kde začíná každý měsíc roku
/// (pro popisky Jan, Feb… nad heatmapou). Má vždy 12 položek.
List<int> monthStartColumns(int year) {
  final weeks = yearWeeks(year);
  return [
    for (var month = 1; month <= 12; month++)
      weeks.indexWhere(
        (week) => week.any((d) => d != null && d.month == month && d.day == 1),
      ),
  ];
}
