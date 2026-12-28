import 'package:alphalift/core/theme.dart';
import 'package:alphalift/core/theme_mode.dart';
import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/workout/active_workout_provider.dart';
import 'package:alphalift/features/workout/exercise_card.dart';
import 'package:alphalift/features/workout/exercise_history.dart';
import 'package:alphalift/features/workout/exercise_progress_screen.dart';
import 'package:alphalift/features/workout/records_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeWorkoutController extends ActiveWorkoutController {
  @override
  ActiveWorkout build() =>
      ActiveWorkout(startedAt: DateTime.now(), exercises: []);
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

void main() {
  tearDown(() => AppTheme.brightness = Brightness.dark);

  test('theme mode survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    await ThemeModeStore.save(ThemeMode.light);
    await ThemeModeStore.load();
    expect(ThemeModeStore.initial, ThemeMode.light);
  });

  test('unknown stored value falls back to system', () {
    expect(ThemeModeStore.parse('banana'), ThemeMode.system);
    expect(ThemeModeStore.parse(null), ThemeMode.system);
  });

  test('system mode follows the platform brightness', () {
    expect(
      resolveBrightness(ThemeMode.system, Brightness.light),
      Brightness.light,
    );
    expect(
      resolveBrightness(ThemeMode.dark, Brightness.light),
      Brightness.dark,
    );
    expect(
      resolveBrightness(ThemeMode.light, Brightness.dark),
      Brightness.light,
    );
  });

  test('palette colours switch with the brightness', () {
    AppTheme.brightness = Brightness.dark;
    final darkSurface = AppTheme.surface;
    final darkInk = AppTheme.ink;
    AppTheme.brightness = Brightness.light;
    expect(AppTheme.surface, isNot(darkSurface));
    expect(AppTheme.ink, isNot(darkInk));
    expect(AppTheme.light.brightness, Brightness.light);
    expect(AppTheme.dark.brightness, Brightness.dark);
  });

  for (final brightness in [Brightness.light, Brightness.dark]) {
    testWidgets('exercise card and detail render in $brightness', (
      tester,
    ) async {
      AppTheme.brightness = brightness;
      tester.view.physicalSize = const Size(390, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final container = ProviderContainer(
        overrides: [
          activeWorkoutProvider.overrideWith(_FakeWorkoutController.new),
          previousSetsProvider.overrideWith(
            (ref) async => <String, Map<int, PreviousSet>>{},
          ),
          exerciseBestsProvider.overrideWith(
            (ref) async => <String, ExerciseBests>{},
          ),
          exerciseSessionsProvider.overrideWith(
            (ref) async => <String, List<ExerciseSession>>{
              exerciseRecordKey('Bench Press'): groupExerciseSessions([
                for (var i = 0; i < 6; i++)
                  HistoricalSet(
                    workoutId: 'w$i',
                    workoutDate: DateTime.utc(2026, 1, 1 + i * 7),
                    exerciseKey: exerciseRecordKey('Bench Press'),
                    setNumber: 1,
                    weightKg: 60 + i * 2.5,
                    reps: 8,
                    setType: 'normal',
                    isCompleted: true,
                  ),
              ])[exerciseRecordKey('Bench Press')]!,
            },
          ),
        ],
      );
      addTearDown(container.dispose);

      final workout = container.read(activeWorkoutProvider.notifier);
      workout.addExercise(_bench);
      workout.updateSet(0, 0, weightKg: 80, reps: 5);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: Scaffold(
              body: ListView(children: const [ExerciseCard(exerciseIndex: 0)]),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: brightness == Brightness.light
                ? ThemeMode.light
                : ThemeMode.dark,
            home: const ExerciseProgressScreen(exerciseName: 'Bench Press'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Personal records'), findsOneWidget);
    });
  }
}
