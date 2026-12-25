import 'package:alphalift/features/rank/rank_engine.dart';
import 'package:alphalift/features/rank/rank_model.dart';
import 'package:alphalift/features/rank/rank_promotion.dart';
import 'package:alphalift/features/rank/rank_promotion_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

RankedExercise _exercise(
  String name,
  double points, {
  String group = 'Chest',
}) => RankedExercise(
  name: name,
  group: group,
  muscle: group,
  rank: RankValue(points),
  score: 0,
  e1rmKg: 0,
  bestWeightKg: 0,
  bestReps: 0,
  sets12w: 1,
  lastPerformedAt: DateTime(2026),
  perHand: false,
  latestScore: 0,
  allTimeE1rmKg: 0,
);

RankGroup _group(String name, double? points, List<RankedExercise> exercises) =>
    RankGroup(
      name: name,
      rank: points == null ? null : RankValue(points),
      muscles: [RankMuscle(name: name, rank: null, exercises: exercises)],
    );

RankReport _report({
  double? global,
  int ranked = 3,
  List<RankGroup> groups = const [],
}) => RankReport(
  sex: RankSex.male,
  global: global == null ? null : RankValue(global),
  groups: groups,
  rankedExerciseCount: ranked,
  rankedSets12w: 0,
  notRankedExerciseNames: const [],
);

RankReport _chest(double exercise, {double? group}) => _report(
  groups: [
    _group('Chest', group ?? exercise, [_exercise('Bench Press', exercise)]),
  ],
);

void main() {
  group('diffRankReports', () {
    test('bez ranku pred treninkem se nic nehlasi', () {
      expect(diffRankReports(null, _chest(7)), isEmpty);
    });

    test('beze zmeny nebo jen plynuly posun v divizi nehlasi nic', () {
      expect(diffRankReports(_chest(7.1), _chest(7.8)), isEmpty);
    });

    test('pokles se nehlasi', () {
      expect(diffRankReports(_chest(10), _chest(4)), isEmpty);
    });

    test('zmena divize (Silver II -> III)', () {
      final result = diffRankReports(_chest(7.5), _chest(8.2));
      final exercise = result.singleWhere(
        (p) => p.kind == RankPromotionKind.exercise,
      );
      expect(exercise.level, RankPromotionLevel.division);
      expect(exercise.transitionLabel, 'Silver II → Silver III');
      expect(exercise.isSubtle, isTrue);
    });

    test('novy stupen (Silver III -> Gold I)', () {
      final result = diffRankReports(_chest(8.5), _chest(9.1));
      final exercise = result.singleWhere(
        (p) => p.kind == RankPromotionKind.exercise,
      );
      expect(exercise.level, RankPromotionLevel.tier);
      expect(exercise.transitionLabel, 'Silver III → Gold I');
      expect(exercise.isSubtle, isFalse);
      expect(exercise.isEpic, isFalse);
    });

    test('prvni rank cviku', () {
      final before = _report(
        groups: [
          _group('Chest', 7, [_exercise('A', 7)]),
        ],
      );
      final after = _report(
        groups: [
          _group('Chest', 7, [
            _exercise('A', 7),
            _exercise('Bench Press', 6.5),
          ]),
        ],
      );
      final result = diffRankReports(before, after);
      expect(result, hasLength(1));
      expect(result.single.level, RankPromotionLevel.firstRank);
      expect(result.single.transitionLabel, 'Unranked → Silver I');
    });

    test('povyseni skupiny se nehlasi, jen cviky', () {
      final result = diffRankReports(_chest(7.5, group: 7.5), _chest(9.2));
      expect(result.map((p) => p.kind), [RankPromotionKind.exercise]);
      expect(result.single.name, 'Bench Press');
    });

    test('odemceni celkoveho ranku je prvni rank a je epicke', () {
      final before = _chest(7);
      final after = _report(
        global: 7,
        ranked: kRankGlobalUnlockCount,
        groups: [
          _group('Chest', 7, [_exercise('Bench Press', 7)]),
        ],
      );
      final result = diffRankReports(before, after);
      expect(result.single.kind, RankPromotionKind.global);
      expect(result.single.level, RankPromotionLevel.firstRank);
      expect(result.single.isEpic, isTrue);
    });

    test('radi od nejmensiho po nejvetsi, nejvetsi je posledni', () {
      final before = _report(
        global: 8,
        ranked: 12,
        groups: [
          _group('Chest', 8, [
            _exercise('Bench Press', 8),
            _exercise('Fly', 3.5),
          ]),
        ],
      );
      final after = _report(
        global: 9.5,
        ranked: 12,
        groups: [
          _group('Chest', 9.5, [
            _exercise('Bench Press', 9.5),
            _exercise('Fly', 4.5),
          ]),
        ],
      );
      final result = diffRankReports(before, after);
      expect(result.map((p) => p.name), ['Fly', 'Bench Press', 'Overall rank']);
      // Fly: Bronze I -> Bronze II je jen divize, Bench: nový stupeň.
      expect(result.first.level, RankPromotionLevel.division);
    });

    test('skok o vic divizi vyhrava nad mensim skokem', () {
      final before = _report(
        groups: [
          _group('Chest', 3, [_exercise('A', 3), _exercise('B', 3)]),
        ],
      );
      final after = _report(
        groups: [
          _group('Chest', 3, [_exercise('A', 7), _exercise('B', 4)]),
        ],
      );
      final names = diffRankReports(before, after).map((p) => p.name).toList();
      expect(names.last, 'A');
    });
  });

  group('RankPromotionScreen', () {
    RankPromotion promotion(String name, double before, double after) =>
        RankPromotion(
          kind: RankPromotionKind.exercise,
          name: name,
          before: RankValue(before),
          after: RankValue(after),
          level: RankPromotionLevel.tier,
        );

    Future<void> open(WidgetTester tester, List<RankPromotion> list) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RankPromotionScreen(promotions: list),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
    }

    testWidgets('jedno povyseni: ukaze rank a Continue okno zavre', (
      tester,
    ) async {
      await open(tester, [promotion('Bench Press', 7.5, 9.2)]);

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Gold I'), findsOneWidget);
      expect(find.text('Silver II → Gold I'), findsOneWidget);
      // Obrázek ranku (starý i nový) a zástupný obrázek cviku.
      expect(find.byKey(const ValueKey('rank-emblem-gold')), findsOneWidget);
      expect(find.byIcon(Icons.fitness_center_rounded), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);

      await tester.tap(find.text('Continue'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Bench Press'), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('vic povyseni: Next prepina stranky, posledni ma Continue', (
      tester,
    ) async {
      await open(tester, [
        promotion('Fly', 3.5, 6.1),
        promotion('Bench Press', 7.5, 9.2),
      ]);

      expect(find.text('Fly'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Continue'), findsNothing);

      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Fly'), findsNothing);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('klepnuti na obrazovku prejde na dalsi stranku', (
      tester,
    ) async {
      await open(tester, [
        promotion('Fly', 3.5, 6.1),
        promotion('Bench Press', 7.5, 9.2),
      ]);

      await tester.tapAt(const Offset(200, 300));
      await tester.pump();
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Bench Press'), findsOneWidget);
    });

    testWidgets('prvni rank ukaze Unranked a bez animaci rovnou vysledek', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await open(tester, [
        const RankPromotion(
          kind: RankPromotionKind.exercise,
          name: 'Squat',
          before: null,
          after: RankValue(6.5),
          level: RankPromotionLevel.firstRank,
        ),
      ]);

      expect(find.text('FIRST RANK'), findsOneWidget);
      expect(find.text('Unranked → Silver I'), findsOneWidget);
    });
  });
}
