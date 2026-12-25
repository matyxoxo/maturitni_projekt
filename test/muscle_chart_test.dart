import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alphalift/features/profile/muscle_chart_data.dart';
import 'package:alphalift/features/profile/muscle_chart_screen.dart';

final _now = DateTime(2026, 6, 30, 12);

ChartWorkout _workout(int daysAgo, List<ChartSet> sets, {int minutes = 60}) =>
    ChartWorkout(
      date: _now.subtract(Duration(days: daysAgo)),
      durationSeconds: minutes * 60,
      sets: sets,
    );

ChartSet _set(String? group, {double volume = 100}) =>
    ChartSet(group: group, volumeKg: volume);

void main() {
  group('buildMuscleChart', () {
    test('splits workouts into current and previous period', () {
      final data = buildMuscleChart(
        workouts: [
          _workout(5, [_set('Chest'), _set('Chest'), _set('Arms')]),
          _workout(40, [_set('Back')]), // predchozi obdobi (30-60 dni)
          _workout(100, [_set('Legs')]), // mimo obe obdobi
        ],
        period: MuscleChartPeriod.month,
        now: _now,
      );

      expect(data.current.workouts, 1);
      expect(data.current.sets, 3);
      expect(data.current.setsFor('Chest'), 2);
      expect(data.current.setsFor('Arms'), 1);
      expect(data.previous.workouts, 1);
      expect(data.previous.setsFor('Back'), 1);
      expect(data.previous.setsFor('Legs'), 0);
    });

    test('sums duration and volume', () {
      final data = buildMuscleChart(
        workouts: [
          _workout(1, [_set('Chest', volume: 300)], minutes: 45),
          _workout(2, [_set('Back', volume: 200)], minutes: 30),
        ],
        period: MuscleChartPeriod.month,
        now: _now,
      );
      expect(data.current.durationSeconds, 75 * 60);
      expect(data.current.volumeKg, 500);
    });

    test('sets without a chart group count only in the totals', () {
      final data = buildMuscleChart(
        workouts: [
          _workout(1, [_set(null), _set('Neck'), _set('Chest')]),
        ],
        period: MuscleChartPeriod.month,
        now: _now,
      );
      expect(data.current.sets, 3);
      expect(data.current.setsByGroup, {'Chest': 1});
    });

    test('longer period reaches further back', () {
      final workouts = [
        _workout(45, [_set('Legs')]),
      ];
      final month = buildMuscleChart(
        workouts: workouts,
        period: MuscleChartPeriod.month,
        now: _now,
      );
      final three = buildMuscleChart(
        workouts: workouts,
        period: MuscleChartPeriod.threeMonths,
        now: _now,
      );
      expect(month.current.workouts, 0);
      expect(month.previous.workouts, 1);
      expect(three.current.workouts, 1);
    });

    test('empty history is empty', () {
      final data = buildMuscleChart(
        workouts: const [],
        period: MuscleChartPeriod.threeMonths,
        now: _now,
      );
      expect(data.isEmpty, isTrue);
    });
  });

  group('parseChartWorkout', () {
    test('maps DB groups to chart groups and skips warmups', () {
      final workout = parseChartWorkout({
        'created_at': '2026-06-29T10:00:00Z',
        'duration_seconds': 3600,
        'workout_exercises': [
          {
            'exercises': {
              'sub_muscle_groups': {
                'muscle_groups': {'muscle_group_name': 'Biceps'},
              },
            },
            'workout_sets': [
              {'weight_kg': 20, 'reps_count': 10, 'set_type': 'normal'},
              {'weight_kg': 5, 'reps_count': 10, 'set_type': 'warmup'},
            ],
          },
          {
            'exercises': {
              'sub_muscle_groups': {
                'muscle_groups': {'muscle_group_name': 'Core'},
              },
            },
            'workout_sets': [
              {'weight_kg': null, 'reps_count': 15, 'set_type': 'normal'},
            ],
          },
        ],
      });

      expect(workout.sets, hasLength(2));
      expect(workout.sets[0].group, 'Arms');
      expect(workout.sets[0].volumeKg, 200);
      expect(workout.sets[1].group, 'Abs');
      expect(workout.sets[1].volumeKg, 0);
    });
  });

  group('formatting', () {
    test('duration', () {
      expect(formatChartDuration(59 * 3600 + 11 * 60), '59h 11min');
      expect(formatChartDuration(45 * 60), '45min');
      expect(formatChartDuration(0), '0min');
    });

    test('volume', () {
      expect(formatChartVolume(316000), '316k kg');
      expect(formatChartVolume(24000), '24k kg');
      expect(formatChartVolume(4200), '4.2k kg');
      expect(formatChartVolume(850), '850 kg');
    });

    test('axis maximum is a nice number that fits all values', () {
      expect(niceAxisMax(0), 4);
      expect(niceAxisMax(3), 4);
      expect(niceAxisMax(37), 50);
      expect(niceAxisMax(120), 200);
      for (final v in [5.0, 13.0, 99.0, 250.0, 1234.0]) {
        expect(niceAxisMax(v), greaterThanOrEqualTo(v));
      }
    });
  });

  testWidgets('screen shows chart, period picker and stat cards', (
    tester,
  ) async {
    const data = MuscleChartData(
      current: PeriodStats(
        workouts: 49,
        durationSeconds: 59 * 3600 + 11 * 60,
        volumeKg: 316000,
        sets: 669,
        setsByGroup: {'Chest': 120, 'Back': 90},
      ),
      previous: PeriodStats(
        workouts: 51,
        durationSeconds: 58 * 3600 + 2 * 60,
        volumeKg: 292000,
        sets: 610,
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          muscleChartProvider.overrideWith((ref, period) async => data),
        ],
        child: const MaterialApp(home: MuscleChartScreen()),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Last 3 months'), findsOneWidget);
    expect(find.text('49'), findsOneWidget);
    expect(find.text('59h 11min'), findsOneWidget);
    expect(find.text('316k kg'), findsOneWidget);
    expect(find.text('669'), findsOneWidget);
    // Rozdily oproti predchozimu obdobi.
    expect(find.text('2'), findsOneWidget); // workouts: 51 -> 49
    expect(find.text('24k kg'), findsOneWidget);
    expect(find.text('Current'), findsOneWidget);
    expect(find.text('Previous'), findsOneWidget);

    await tester.tap(find.text('Last 3 months'));
    await tester.pumpAndSettle();
    expect(find.text('Last month'), findsOneWidget);
    expect(find.text('Last year'), findsOneWidget);
  });
}
