import 'package:alphalift/core/theme.dart';
import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/home/feed_repository.dart';
import 'package:alphalift/features/home/home_repository.dart';
import 'package:alphalift/features/home/home_screen.dart';
import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:alphalift/features/workout/exercise_card.dart';
import 'package:alphalift/features/workout/records_repository.dart';
import 'package:alphalift/features/workout/workout_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeWorkoutController extends ActiveWorkoutController {
  @override
  ActiveWorkout build() {
    return ActiveWorkout(startedAt: DateTime.now(), exercises: []);
  }
}

const _bench = Exercise(
  id: 'exercise-1',
  name: 'Bench Press',
  exerciseType: 'weight_reps',
  equipment: 'barbell',
  gifUrl: null,
  muscleGroup: 'Chest',
  subMuscleGroup: 'Mid Chest',
);

HistoricalSet _historySet({
  required DateTime date,
  required double weight,
  required int reps,
  String workoutId = 'workout-past',
  int setNumber = 1,
  String setType = 'normal',
  bool isCompleted = true,
}) {
  return HistoricalSet(
    workoutId: workoutId,
    workoutDate: date,
    exerciseKey: exerciseRecordKey('Bench Press'),
    setNumber: setNumber,
    weightKg: weight,
    reps: reps,
    setType: setType,
    isCompleted: isCompleted,
  );
}

WorkoutDetail _detail({required List<WorkoutSetDetail> sets}) {
  return WorkoutDetail(
    workoutId: 'workout-current',
    title: 'Push day',
    createdAt: DateTime(2026, 1, 10, 18),
    durationSeconds: 45 * 60,
    username: 'tester',
    profilePhotoUrl: null,
    userId: 'user-1',
    exercises: [
      WorkoutDetailExercise(
        orderIndex: 0,
        exerciseId: 'exercise-1',
        name: 'Bench Press',
        exerciseType: 'weight_reps',
        muscleGroup: 'Chest',
        subMuscleGroup: 'Mid Chest',
        equipment: 'barbell',
        gifUrl: null,
        sets: sets,
      ),
    ],
  );
}

WorkoutSetDetail _set({
  required int number,
  required double weight,
  required int reps,
  String type = 'normal',
  bool completed = true,
}) {
  return WorkoutSetDetail(
    setNumber: number,
    weightKg: weight,
    repsCount: reps,
    durationSeconds: null,
    distanceMeters: null,
    setType: type,
    isCompleted: completed,
  );
}

void main() {
  group('recordsForSet', () {
    test('first time doing an exercise shows no record', () {
      expect(
        recordsForSet(
          weightKg: 100,
          reps: 5,
          setType: 'normal',
          isCompleted: true,
          bests: null,
        ),
        isEmpty,
      );
    });

    test('only non-warmup sets with weight and reps count', () {
      final bests = buildExerciseBests([
        _historySet(
          date: DateTime(2026, 1, 1),
          weight: 200,
          reps: 10,
          setType: 'warmup',
        ),
        _historySet(date: DateTime(2026, 1, 1), weight: 0, reps: 10),
        _historySet(date: DateTime(2026, 1, 1), weight: 100, reps: 0),
      ]);

      expect(bests, isEmpty);
    });

    test('saved set without completion flag still counts as history', () {
      final bests = buildExerciseBests([
        _historySet(
          date: DateTime(2026, 1, 1),
          weight: 150,
          reps: 10,
          isCompleted: false,
        ),
      ]);

      expect(bests[exerciseRecordKey('Bench Press')]!.weightKg, 150);
    });

    test('a set can break weight, volume and 1RM independently', () {
      final bests = buildExerciseBests([
        _historySet(date: DateTime(2026, 1, 1), weight: 100, reps: 5),
      ])[exerciseRecordKey('Bench Press')]!;

      // 110 x 2 = 220 kg volume (pod 500), ale tezsi vaha a lepsi 1RM.
      expect(
        recordsForSet(
          weightKg: 110,
          reps: 2,
          setType: 'normal',
          isCompleted: true,
          bests: bests,
        ),
        [RecordType.weight, RecordType.oneRm],
      );

      // 90 x 10 = 900 kg volume a 1RM 120, ale lehci vaha.
      expect(
        recordsForSet(
          weightKg: 90,
          reps: 10,
          setType: 'normal',
          isCompleted: true,
          bests: bests,
        ),
        [RecordType.volume, RecordType.oneRm],
      );

      // Stejny vykon jako historicke maximum neni novy rekord.
      expect(
        recordsForSet(
          weightKg: 100,
          reps: 5,
          setType: 'normal',
          isCompleted: true,
          bests: bests,
        ),
        isEmpty,
      );
    });
  });

  group('computeWorkoutRecords', () {
    test('compares only with workouts before the displayed one', () {
      final detail = _detail(
        sets: [
          _set(number: 1, weight: 110, reps: 2),
          _set(number: 2, weight: 90, reps: 10),
          _set(number: 3, weight: 150, reps: 10, type: 'warmup'),
          _set(number: 4, weight: 300, reps: 1, completed: false),
        ],
      );

      final records = computeWorkoutRecords(
        detail: detail,
        history: [
          // Skutecna historie pred workoutem.
          _historySet(date: DateTime(2026, 1, 1), weight: 100, reps: 5),
          // Stejny workout se do zakladu nepocita.
          _historySet(
            date: DateTime(2026, 1, 10, 18),
            weight: 500,
            reps: 1,
            workoutId: 'workout-current',
          ),
          // Pozdejsi workout se take ignoruje.
          _historySet(
            date: DateTime(2026, 1, 20),
            weight: 1000,
            reps: 1,
            workoutId: 'workout-future',
          ),
        ],
      );

      expect(records.totalCount, 6);
      expect(records.forSet(0, 1), [RecordType.weight, RecordType.oneRm]);
      expect(records.forSet(0, 2), [RecordType.volume, RecordType.oneRm]);
      expect(records.forSet(0, 3), isEmpty);
      // Ulozena serie bez zaskrtnuti se pocita taky – hodnoty v DB znamenaji,
      // ze ji uzivatel odcvicil.
      expect(records.forSet(0, 4), [RecordType.weight, RecordType.oneRm]);
    });
  });

  group('computeRecordCounts', () {
    test('counts records per workout against earlier workouts only', () {
      final counts = computeRecordCounts([
        // Prvni workout cviku – zadny rekord.
        _historySet(
          date: DateTime(2026, 1, 1),
          weight: 100,
          reps: 5,
          workoutId: 'w1',
        ),
        // Druhy workout: 110 x 2 = weight + 1RM.
        _historySet(
          date: DateTime(2026, 1, 2),
          weight: 110,
          reps: 2,
          workoutId: 'w2',
        ),
        // Treti workout: 90 x 10 = volume + 1RM (vaha je nizsi).
        _historySet(
          date: DateTime(2026, 1, 3),
          weight: 90,
          reps: 10,
          workoutId: 'w3',
        ),
        // Ctvrty workout: stejny vykon jako maximum -> nic.
        _historySet(
          date: DateTime(2026, 1, 4),
          weight: 110,
          reps: 2,
          workoutId: 'w4',
        ),
        // Zahrati se nikdy nepocita.
        _historySet(
          date: DateTime(2026, 1, 5),
          weight: 200,
          reps: 10,
          workoutId: 'w5',
          setType: 'warmup',
        ),
      ]);

      expect(counts, {'w1': 0, 'w2': 2, 'w3': 2, 'w4': 0, 'w5': 0});
    });

    test('sets in the same workout do not count against each other', () {
      final counts = computeRecordCounts([
        _historySet(
          date: DateTime(2026, 1, 1),
          weight: 100,
          reps: 5,
          workoutId: 'w1',
          setNumber: 1,
        ),
        // Ve stejnem workoutu postupne 110 a 120 – druha serie se porovnava
        // porad jen s w1, takze obe dostanou weight + 1RM.
        _historySet(
          date: DateTime(2026, 1, 2),
          weight: 110,
          reps: 5,
          workoutId: 'w2',
          setNumber: 1,
        ),
        _historySet(
          date: DateTime(2026, 1, 2),
          weight: 120,
          reps: 5,
          workoutId: 'w2',
          setNumber: 2,
        ),
      ]);

      // Kazda serie dostane weight + volume + 1RM = 3, celkem 6.
      expect(counts['w2'], 6);
    });
  });

  testWidgets('completed sets show record badges in the live workout', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(
      overrides: [
        activeWorkoutProvider.overrideWith(_FakeWorkoutController.new),
        previousWorkoutSetsProvider.overrideWith(
          (ref) async => <String, Map<int, String>>{},
        ),
        exerciseBestsProvider.overrideWith(
          (ref) async => <String, ExerciseBests>{
            exerciseRecordKey('Bench Press'): const ExerciseBests(
              weightKg: 100,
              volumeKg: 500,
              oneRmKg: 100 * (1 + 5 / 30),
            ),
          },
        ),
      ],
    );
    addTearDown(container.dispose);

    final workout = container.read(activeWorkoutProvider.notifier);
    workout.addExercise(_bench);
    workout.updateSet(0, 0, weightKg: 110, reps: 2);
    workout.addSet(0);
    workout.updateSet(0, 1, weightKg: 90, reps: 10);
    workout.addSet(0);
    workout.setSetType(0, 2, 'warmup');
    workout.updateSet(0, 2, weightKg: 200, reps: 10);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: ListView(children: const [ExerciseCard(exerciseIndex: 0)]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Pred dokoncenim serie zadny rekord.
    expect(find.text('Weight'), findsNothing);
    expect(find.text('Volume'), findsNothing);
    expect(find.text('1RM'), findsNothing);

    final checks = find.byIcon(Icons.check_circle_outline);
    expect(checks, findsNWidgets(3));

    // 110 x 2 -> weight + 1RM.
    await tester.tap(checks.at(0));
    await tester.pump();
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('1RM'), findsOneWidget);
    expect(find.text('Volume'), findsNothing);

    // 90 x 10 -> volume + 1RM (1RM je ted u dvou serii).
    await tester.tap(checks.at(1));
    await tester.pump();
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('1RM'), findsNWidgets(2));

    // Zahrati 200 x 10 zadny rekord neprida.
    await tester.tap(checks.at(2));
    await tester.pump();
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('1RM'), findsNWidgets(2));
  });

  testWidgets('workout detail shows record count and medals at sets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final detail = _detail(
      sets: [
        _set(number: 1, weight: 110, reps: 2),
        _set(number: 2, weight: 90, reps: 10),
        _set(number: 3, weight: 150, reps: 10, type: 'warmup'),
      ],
    );

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('user-1'),
        workoutDetailProvider.overrideWith((ref, id) async => detail),
        workoutEngagementProvider.overrideWith(
          (ref, id) async => const WorkoutEngagement(
            likeCount: 0,
            likedByMe: false,
            commentCount: 0,
          ),
        ),
        userRecordSetsProvider.overrideWith(
          (ref, userId) async => [
            _historySet(date: DateTime(2026, 1, 1), weight: 100, reps: 5),
          ],
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const WorkoutDetailScreen(workoutId: 'workout-current'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 110 x 2 -> weight + 1RM, 90 x 10 -> volume + 1RM. Zahrati se nepocita.
    expect(find.text('4 records'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('1RM'), findsNWidgets(2));
  });

  testWidgets('feed card shows record count next to time and volume', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final workout = FeedWorkout(
      workoutId: 'w1',
      userId: 'user-1',
      title: 'Push day',
      createdAt: DateTime(2026, 1, 10, 18),
      durationSeconds: 45 * 60,
      totalVolumeKg: 1200,
      username: 'tester',
      profilePhotoUrl: null,
      exercises: const <WorkoutExerciseBrief>[],
      likeCount: 0,
      commentCount: 0,
      likedByMe: false,
    );

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue('user-1'),
        myWorkoutRecordCountsProvider.overrideWith(
          (ref) async => <String, int>{'w1': 3},
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(body: FeedWorkoutCard(workout: workout)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('45:00'), findsOneWidget);
    expect(find.text('3 records'), findsOneWidget);
  });
}
