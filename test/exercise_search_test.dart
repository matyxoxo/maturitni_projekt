import 'package:alphalift/features/exercises/exercise_repository.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _exercise(
  String name, {
  String group = 'Biceps',
  String sub = 'Biceps',
  String? equipment = 'Cable',
}) =>
    Exercise(
      id: name,
      name: name,
      exerciseType: 'weight_reps',
      equipment: equipment,
      gifUrl: null,
      muscleGroup: group,
      subMuscleGroup: sub,
    );

void main() {
  test('isRanked vraci true jen pro cviky se standardem', () {
    expect(_exercise('Barbell Bench Press').isRanked, isTrue);
    expect(_exercise('Cable Curl').isRanked, isTrue);
    expect(_exercise('Vymysleny cvik 123').isRanked, isFalse);
  });

  test('pri hledani "biceps" jsou rankovane cviky nahore', () {
    final ranked = _exercise('Cable Curl');
    final unranked = _exercise('Cable Biceps Thing');

    final result = filterExercises([unranked, ranked], query: 'biceps');

    expect(result.first.name, 'Cable Curl');
    expect(result.first.isRanked, isTrue);
  });

  test('ranked bonus neprebije presnou shodu nazvu', () {
    final exact = _exercise('Curl', group: 'Biceps', sub: 'Biceps');
    final rankedPartial = _exercise('Cable Curl');

    final result = filterExercises([rankedPartial, exact], query: 'curl');

    expect(result.first.name, 'Curl');
    expect(result.first.isRanked, isFalse);
  });

  group('hledani', () {
    final bench = _exercise(
      'Barbell Bench Press',
      group: 'Chest',
      sub: 'Chest',
      equipment: 'Barbell',
    );
    final inclineDb = _exercise(
      'Dumbbell Incline Bench Press',
      group: 'Chest',
      sub: 'Chest',
      equipment: 'Dumbbell',
    );
    final pushUp = _exercise(
      'Push Up',
      group: 'Chest',
      sub: 'Chest',
      equipment: 'Body weight',
    );
    final all = [bench, inclineDb, pushUp];

    List<String> names(String q) =>
        filterExercises(all, query: q).map((e) => e.name).toList();

    test('slova v libovolnem poradi', () {
      expect(names('press bench'), contains('Barbell Bench Press'));
    });

    test('zacatky slov', () {
      expect(names('bar ben'), ['Barbell Bench Press']);
    });

    test('zkratky', () {
      expect(names('db incline'), ['Dumbbell Incline Bench Press']);
    });

    test('preklep', () {
      expect(names('benhc press'), isNotEmpty);
      expect(names('dumbell'), ['Dumbbell Incline Bench Press']);
    });

    test('spojene a oddelene slovo', () {
      expect(names('pushup'), ['Push Up']);
    });

    test('mnozne cislo', () {
      expect(names('bench presses'), isNotEmpty);
    });

    test('nesmysl nic nenajde', () {
      expect(names('xyzqq'), isEmpty);
    });
  });
}
