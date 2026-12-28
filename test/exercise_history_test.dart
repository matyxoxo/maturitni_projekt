import 'package:alphalift/features/workout/exercise_history.dart';
import 'package:alphalift/features/workout/exercise_progress_screen.dart';
import 'package:alphalift/features/workout/records_repository.dart';
import 'package:flutter_test/flutter_test.dart';

HistoricalSet _set(
  String workout,
  int day,
  int number,
  double kg,
  int reps, {
  String key = 'benchpress',
  String type = 'normal',
  int card = 0,
}) => HistoricalSet(
  workoutId: workout,
  workoutDate: DateTime.utc(2026, 1, day),
  exerciseKey: key,
  setNumber: number,
  weightKg: kg,
  reps: reps,
  setType: type,
  isCompleted: true,
  cardIndex: card,
);

void main() {
  group('groupExerciseSessions', () {
    test('groups by exercise and workout, oldest first', () {
      final sessions = groupExerciseSessions([
        _set('w2', 5, 1, 80, 5),
        _set('w1', 1, 2, 60, 8),
        _set('w1', 1, 1, 60, 10),
        _set('w1', 1, 1, 20, 12, key: 'squat'),
      ]);

      expect(sessions['benchpress']!.map((s) => s.workoutId), ['w1', 'w2']);
      expect(sessions['benchpress']!.first.sets.map((s) => s.setNumber), [
        1,
        2,
      ]);
      expect(sessions['squat'], hasLength(1));
    });

    test('skips sets without any value', () {
      final sessions = groupExerciseSessions([_set('w1', 1, 1, 0, 0)]);
      expect(sessions, isEmpty);
    });
  });

  group('ExerciseSession metrics', () {
    final session = groupExerciseSessions([
      _set('w1', 1, 1, 20, 15, type: 'warmup'),
      _set('w1', 1, 2, 100, 5),
      _set('w1', 1, 3, 90, 8),
    ])['benchpress']!.single;

    test('ignore warmup sets', () {
      expect(session.maxWeightKg, 100);
      expect(session.volumeKg, 100 * 5 + 90 * 8);
      expect(session.bestReps, 8);
    });

    test('1RM uses Epley formula', () {
      expect(session.bestOneRmKg, closeTo(100 * (1 + 5 / 30), 1e-9));
    });

    test('bodyweight session has no 1RM', () {
      final bodyweight = groupExerciseSessions([
        _set('w1', 1, 1, 0, 20, key: 'pushup'),
      ])['pushup']!;
      expect(bodyweight.single.valueFor(ProgressMetric.oneRm), isNull);
      expect(availableMetrics(bodyweight), [ProgressMetric.reps]);
    });
  });

  test('progressPoints returns one point per session', () {
    final sessions = groupExerciseSessions([
      _set('w1', 1, 1, 60, 10),
      _set('w2', 8, 1, 65, 10),
    ])['benchpress']!;

    final points = progressPoints(sessions, ProgressMetric.weight);
    expect(points.map((p) => p.value), [60, 65]);
  });

  group('lastSessionSets', () {
    test('uses the latest workout containing the exercise', () {
      final previous = lastSessionSets(
        groupExerciseSessions([
          _set('w1', 1, 1, 60, 10),
          _set('w2', 8, 1, 65, 8),
          _set('w2', 8, 2, 65, 7),
          _set('w3', 10, 1, 50, 10, key: 'squat'),
        ]),
      );

      expect(previous['benchpress']!.keys, [1, 2]);
      expect(previous['benchpress']![1]!.label, '65kg x8');
      expect(previous['squat']![1]!.label, '50kg x10');
    });

    test('keeps the entered weight for assisted exercises', () {
      final assisted = HistoricalSet(
        workoutId: 'w1',
        workoutDate: DateTime.utc(2026, 1, 1),
        exerciseKey: 'assistedpullup',
        setNumber: 1,
        weightKg: 0,
        rawWeightKg: 25,
        reps: 8,
        setType: 'normal',
        isCompleted: true,
      );
      final previous = lastSessionSets(groupExerciseSessions([assisted]));
      expect(previous['assistedpullup']![1]!.label, '25kg x8');
    });
  });

  test('PreviousSet label for duration and decimals', () {
    expect(const PreviousSet(weightKg: 22.5, reps: 6).label, '22.5kg x6');
    expect(const PreviousSet(durationSeconds: 45).label, '45s');
  });

  test('chart axis range pads flat and varying data', () {
    final flat = ProgressChartPainter.axisRange([
      ProgressPoint(date: DateTime(2026), value: 50),
    ]);
    expect(flat.$1, lessThan(50));
    expect(flat.$2, greaterThan(50));

    final varying = ProgressChartPainter.axisRange([
      ProgressPoint(date: DateTime(2026), value: 50),
      ProgressPoint(date: DateTime(2026, 2), value: 70),
    ]);
    expect(varying.$1, lessThan(50));
    expect(varying.$2, greaterThan(70));
  });

  test('personal records pick the best value and the day it happened', () {
    final sessions = groupExerciseSessions([
      _set('w1', 1, 1, 100, 5),
      _set('w2', 8, 1, 100, 5),
      _set('w2', 8, 2, 60, 12),
      _set('w3', 15, 1, 90, 3),
    ])['benchpress']!;

    final records = PersonalRecords.from(sessions);
    expect(records.heaviestWeight!.value, 100);
    // Stejna hodnota ve dvou treninccich: pocita se ten prvni.
    expect(records.heaviestWeight!.date, DateTime.utc(2026, 1, 1));
    expect(records.bestSetVolume!.value, 720);
    expect(records.bestSetVolume!.date, DateTime.utc(2026, 1, 8));
    expect(records.bestSessionVolume!.value, 100 * 5 + 60 * 12);
    expect(records.bestOneRm!.value, closeTo(100 * (1 + 5 / 30), 1e-9));
  });
}
