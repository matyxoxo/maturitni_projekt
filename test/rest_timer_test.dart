import 'package:alphalift/core/theme.dart';
import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:alphalift/features/workout/exercise_card.dart';
import 'package:alphalift/features/workout/exercise_history.dart';
import 'package:alphalift/features/workout/records_repository.dart';
import 'package:alphalift/features/workout/rest_timer_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Controller bez dotazu do DB – staci prazdny workout a pridane cviky.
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

const _squat = Exercise(
  id: 'exercise-2',
  name: 'Squat',
  exerciseType: 'weight_reps',
  equipment: 'barbell',
  gifUrl: null,
  muscleGroup: 'Legs',
  subMuscleGroup: 'Quads',
);

void main() {
  testWidgets('each exercise starts its own rest timer', (tester) async {
    var now = DateTime(2026, 1, 1, 12);
    final container = ProviderContainer(
      overrides: [
        activeWorkoutProvider.overrideWith(_FakeWorkoutController.new),
        restTimerNowProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);

    final workout = container.read(activeWorkoutProvider.notifier);
    workout.addExercise(_bench);
    workout.addExercise(_squat);
    workout.setExerciseRestSeconds(0, 60);
    workout.setExerciseRestSeconds(1, 45);

    // Serie u bench pressu spusti 60s odpocinek vazany na cvik 0.
    workout.toggleSetComplete(0, 0);
    var timer = container.read(restTimerProvider);
    expect(timer.isRunning, isTrue);
    expect(timer.exerciseIndex, 0);
    expect(timer.remainingSeconds, 60);

    // Po dvou sekundach odecty ukazuji 58 s.
    now = now.add(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    timer = container.read(restTimerProvider);
    expect(timer.remainingSeconds, 58);

    // Odskrtnuti serie zpet odpocinek nezastavi ani znovu nespusti.
    workout.toggleSetComplete(0, 0);
    expect(container.read(restTimerProvider).isRunning, isTrue);
    expect(container.read(restTimerProvider).remainingSeconds, 58);

    // Serie u drepu prepne casovac na cvik 1 s jeho vlastni delkou.
    workout.toggleSetComplete(1, 0);
    timer = container.read(restTimerProvider);
    expect(timer.exerciseIndex, 1);
    expect(timer.remainingSeconds, 45);

    // Smazani cviku pred bezicim odpocinkem posune vazbu na novy index.
    workout.removeExercise(0);
    timer = container.read(restTimerProvider);
    expect(timer.isRunning, isTrue);
    expect(timer.exerciseIndex, 0);
    expect(
      container.read(activeWorkoutProvider).exercises.single.exercise.id,
      'exercise-2',
    );

    container.read(restTimerProvider.notifier).skip();
    expect(container.read(restTimerProvider).isRunning, isFalse);
  });

  testWidgets('rest timer stops at zero', (tester) async {
    var now = DateTime(2026, 1, 1, 12);
    final container = ProviderContainer(
      overrides: [restTimerNowProvider.overrideWithValue(() => now)],
    );
    addTearDown(container.dispose);

    final timer = container.read(restTimerProvider.notifier);
    timer.start(exerciseIndex: 0, seconds: 30);
    expect(container.read(restTimerProvider).remainingSeconds, 30);

    now = now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));

    final state = container.read(restTimerProvider);
    expect(state.isRunning, isFalse);
    expect(state.remainingSeconds, 0);
  });

  testWidgets('exercise with rest timer off does not start countdown', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        activeWorkoutProvider.overrideWith(_FakeWorkoutController.new),
      ],
    );
    addTearDown(container.dispose);

    final workout = container.read(activeWorkoutProvider.notifier);
    workout.addExercise(_bench);
    workout.setExerciseRestSeconds(0, 0);

    workout.toggleSetComplete(0, 0);
    expect(container.read(restTimerProvider).isRunning, isFalse);
  });

  testWidgets('exercise card shows rest timer setting and running countdown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var now = DateTime(2026, 1, 1, 12);
    final container = ProviderContainer(
      overrides: [
        activeWorkoutProvider.overrideWith(_FakeWorkoutController.new),
        restTimerNowProvider.overrideWithValue(() => now),
        previousSetsProvider.overrideWith(
          (ref) async => <String, Map<int, PreviousSet>>{},
        ),
        exerciseBestsProvider.overrideWith(
          (ref) async => <String, ExerciseBests>{},
        ),
      ],
    );
    addTearDown(container.dispose);

    final workout = container.read(activeWorkoutProvider.notifier);
    workout.addExercise(_bench);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: ListView(
              children: const [ExerciseCard(exerciseIndex: 0)],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // Novy cvik nema zadny odpocinek – casovac je vypnuty.
    expect(find.text('Rest timer'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('1:30'), findsNothing);

    // Zmena na 2 minuty pres picker.
    await tester.tap(find.text('Rest timer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('2:00'), findsOneWidget);
    expect(container.read(activeWorkoutProvider).exercises.first.restSeconds, 120);

    // Dokonceni serie spusti odecty primo v karte cviku.
    workout.updateSet(0, 0, weightKg: 60, reps: 8);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.check_circle_outline));
    await tester.pump();
    expect(find.text('2:00'), findsOneWidget);
    expect(find.text('-15'), findsOneWidget);
    expect(find.text('+15'), findsOneWidget);
    expect(find.byTooltip('Skip rest'), findsOneWidget);

    await tester.tap(find.text('+15'));
    await tester.pump();
    expect(find.text('2:15'), findsOneWidget);

    await tester.tap(find.byTooltip('Skip rest'));
    await tester.pump();
    expect(find.text('Rest timer'), findsOneWidget);
    expect(find.text('2:00'), findsOneWidget);
  });
}
