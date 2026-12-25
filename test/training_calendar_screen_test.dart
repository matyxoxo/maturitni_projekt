import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/profile/calendar_logic.dart';
import 'package:alphalift/features/profile/profile_repository.dart';
import 'package:alphalift/features/profile/training_calendar_screen.dart';

WorkoutHistoryEntry _entry(DateTime date, {int minutes = 60}) =>
    WorkoutHistoryEntry(
      createdAt: date,
      durationSeconds: minutes * 60,
      volumeKg: 1000,
    );

void main() {
  group('calendar logic', () {
    test('month layout starts on Monday', () {
      // 1. cerven 2026 je pondeli, 1. cervenec 2026 je streda.
      expect(leadingBlanks(2026, 6), 0);
      expect(leadingBlanks(2026, 7), 2);
      expect(daysInMonth(2026, 2), 28);
      expect(daysInMonth(2024, 2), 29);
    });

    test('months go from newest to the oldest workout', () {
      final months = calendarMonths([
        DateTime(2026, 1, 10),
        DateTime(2026, 4, 2),
      ], DateTime(2026, 6, 15));
      expect(months.first, DateTime(2026, 6));
      expect(months.last, DateTime(2026, 1));
      expect(months, hasLength(6));
    });

    test('empty history still shows a few months', () {
      final months = calendarMonths([], DateTime(2026, 6, 15));
      expect(months, [DateTime(2026, 6), DateTime(2026, 5), DateTime(2026, 4)]);
    });

    test('months wrap over the new year', () {
      final months = calendarMonths([], DateTime(2026, 2, 10));
      expect(months.last, DateTime(2025, 12));
    });

    test('years go from newest to oldest', () {
      expect(calendarYears([DateTime(2023, 5, 1)], DateTime(2026, 6, 1)), [
        2026,
        2025,
        2024,
        2023,
      ]);
      expect(calendarYears([], DateTime(2026, 6, 1)), [2026]);
    });

    test('counts workouts per month and year', () {
      final counts = {
        DateTime(2026, 6, 1): 1,
        DateTime(2026, 6, 5): 2,
        DateTime(2026, 7, 1): 1,
        DateTime(2025, 6, 1): 4,
      };
      expect(workoutsInMonth(counts, 2026, 6), 3);
      expect(workoutsInYear(counts, 2026), 4);
      expect(workoutsInYear(counts, 2025), 4);
    });

    test('year heatmap has whole weeks and every day exactly once', () {
      for (final year in [2024, 2025, 2026]) {
        final weeks = yearWeeks(year);
        final days = weeks.expand((w) => w).whereType<DateTime>().toList();
        expect(weeks.every((w) => w.length == 7), isTrue);
        expect(
          days.length,
          DateTime(year, 12, 31).difference(DateTime(year)).inDays + 1,
        );
        expect(days.toSet().length, days.length);
        expect(days.first, DateTime(year));
        expect(days.last, DateTime(year, 12, 31));
      }
    });

    test('month start columns are increasing and cover all 12 months', () {
      for (final year in [2024, 2025, 2026]) {
        final starts = monthStartColumns(year);
        expect(starts, hasLength(12));
        expect(starts.first, 0);
        expect(starts.every((c) => c >= 0), isTrue);
        for (var i = 1; i < starts.length; i++) {
          expect(starts[i], greaterThan(starts[i - 1]));
        }
        expect(starts.last, lessThan(yearWeeks(year).length));
      }
    });

    test('entries of a day are newest first', () {
      final entries = [
        _entry(DateTime(2026, 6, 1, 8)),
        _entry(DateTime(2026, 6, 1, 18)),
        _entry(DateTime(2026, 6, 2, 9)),
      ];
      final day = entriesOnDay(entries, DateTime(2026, 6, 1));
      expect(day.map((e) => e.createdAt.hour), [18, 8]);
    });
  });

  group('calendar screen', () {
    Future<void> pump(
      WidgetTester tester,
      List<WorkoutHistoryEntry> data,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workoutHistoryProvider.overrideWith((ref, userId) async => data),
          ],
          child: const MaterialApp(
            home: TrainingCalendarScreen(userId: 'someone'),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('trained days are highlighted in the month view', (
      tester,
    ) async {
      // Dnesek a vcerejsek mohou byt v ruznych mesicich – vezmeme dny
      // v aktualnim mesici, ktere urcite existuji.
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, 1, 10);
      await pump(tester, [_entry(day)]);

      expect(find.text('Month'), findsOneWidget);
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('Multi-year'), findsOneWidget);
      expect(
        find.byKey(
          ValueKey(
            'trained-${day.year}-'
            '${day.month.toString().padLeft(2, '0')}-01',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('1 workout'), findsWidgets);
    });

    testWidgets('tapping a trained day shows its workouts', (tester) async {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, 1, 10, 30);
      await pump(tester, [_entry(day, minutes: 45)]);

      await tester.tap(
        find.byKey(
          ValueKey(
            'trained-${day.year}-'
            '${day.month.toString().padLeft(2, '0')}-01',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('10:30'), findsOneWidget);
      expect(find.textContaining('45min'), findsOneWidget);
    });

    testWidgets('month view shows one month and can go back', (tester) async {
      final now = DateTime.now();
      final previous = DateTime(now.year, now.month - 1);
      await pump(tester, [
        _entry(DateTime(now.year, now.month, 1, 10)),
        _entry(DateTime(previous.year, previous.month, 1, 10)),
      ]);

      final current = '${kMonthNames[now.month - 1]} ${now.year}';
      final older = '${kMonthNames[previous.month - 1]} ${previous.year}';
      expect(find.text(current), findsOneWidget);
      expect(find.text(older), findsNothing);

      // Dopredu se z aktualniho mesice jit neda.
      final next = tester.widget<IconButton>(
        find.byKey(const ValueKey('next-month')),
      );
      expect(next.onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('prev-month')));
      await tester.pumpAndSettle();
      expect(find.text(older), findsOneWidget);
      expect(find.text(current), findsNothing);

      await tester.tap(find.byKey(const ValueKey('next-month')));
      await tester.pumpAndSettle();
      expect(find.text(current), findsOneWidget);
    });

    testWidgets('swiping changes the month', (tester) async {
      final now = DateTime.now();
      final previous = DateTime(now.year, now.month - 1);
      await pump(tester, [_entry(DateTime(now.year, now.month, 1, 10))]);

      await tester.fling(
        find.text('${kMonthNames[now.month - 1]} ${now.year}'),
        const Offset(300, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('${kMonthNames[previous.month - 1]} ${previous.year}'),
        findsOneWidget,
      );
    });

    testWidgets('year view stacks all months', (tester) async {
      final now = DateTime.now();
      await pump(tester, [_entry(DateTime(now.year, now.month, 1, 10))]);

      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();

      // Minimalne aktualni a predchozi mesic pod sebou, bez sipek.
      expect(
        find.text('${kMonthNames[now.month - 1]} ${now.year}'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('prev-month')), findsNothing);
    });

    testWidgets('multi-year shows years with month abbreviations', (
      tester,
    ) async {
      final now = DateTime.now();
      await pump(tester, [
        _entry(DateTime(now.year, now.month, 1, 10)),
        _entry(DateTime(now.year - 1, 3, 5, 10)),
      ]);

      await tester.tap(find.text('Multi-year'));
      await tester.pumpAndSettle();

      expect(find.text('${now.year}'), findsOneWidget);
      expect(find.text('${now.year - 1}'), findsOneWidget);
      // Dva roky, u kazdeho 12 zkratek.
      expect(find.text('Jan'), findsNWidgets(2));
      expect(find.text('Dec'), findsNWidgets(2));
      // Zadne souhrnne texty.
      expect(find.textContaining('in total'), findsNothing);
      expect(find.textContaining('Since'), findsNothing);
    });
  });
}
