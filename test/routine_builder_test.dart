import 'package:alphalift/core/theme.dart';
import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:alphalift/features/routines/routine_builder_screen.dart';
import 'package:alphalift/features/routines/routines_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RoutineExerciseDraft draft() => RoutineExerciseDraft(
        exercise: const Exercise(
          id: 'e1',
          name: 'Barbell Bench Press',
          exerciseType: 'weight_reps',
          equipment: 'barbell',
          gifUrl: null,
          muscleGroup: 'Chest',
          subMuscleGroup: 'Chest',
        ),
        targets: [RoutineSetTarget()],
      );

  Future<void> pumpBuilder(
    WidgetTester tester,
    RoutineExerciseDraft draft,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routineDetailProvider.overrideWith((ref, id) async => [draft]),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const RoutineBuilderScreen(
            routineId: 'routine-1',
            initialName: 'Push day',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('reps start empty and stay empty when a set is copied', (
    tester,
  ) async {
    final data = draft();
    await pumpBuilder(tester, data);

    // Prazdne pole ukazuje jen hint, zadne predvyplnene "10".
    expect(find.text('reps'), findsOneWidget);
    expect(find.text('10'), findsNothing);

    await tester.tap(find.text('Add set'));
    await tester.pumpAndSettle();

    expect(data.targets, hasLength(2));
    expect(data.targets.every((target) => target.reps == 0), isTrue);
    expect(find.text('reps'), findsNWidgets(2));
  });

  testWidgets('weight field keeps typed digits without auto ".0"', (
    tester,
  ) async {
    final data = draft();
    await pumpBuilder(tester, data);

    final kgField = find.ancestor(
      of: find.text('kg'),
      matching: find.byType(TextField),
    );
    expect(kgField, findsOneWidget);

    // Psani po jednom znaku – driv se hned doplnilo ".0" a skocil kurzor.
    await tester.enterText(kgField, '8');
    await tester.pump();
    expect(find.text('8'), findsOneWidget);
    expect(find.text('8.0'), findsNothing);

    await tester.enterText(kgField, '80');
    await tester.pump();
    expect(find.text('80'), findsOneWidget);
    expect(find.text('8.0'), findsNothing);

    expect(data.targets.single.weightKg, 80);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rest timer can be pre-set in the routine', (tester) async {
    final data = draft();
    await pumpBuilder(tester, data);

    // Novy cvik v rutine zacina bez odpocinku; jde zapnout uz tady.
    expect(find.text('Rest timer'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);

    await tester.tap(find.text('Rest timer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(data.restTimeSeconds, 120);
    expect(find.text('2:00'), findsOneWidget);
  });
}
