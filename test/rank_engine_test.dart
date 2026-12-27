import 'dart:io';

import 'package:alphalift/features/rank/rank_engine.dart';
import 'package:alphalift/features/rank/rank_model.dart';
import 'package:alphalift/features/rank/rank_standards.dart';
import 'package:alphalift/features/rank/rank_variants.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 11, 18, 12);

RankSessionLog _session(int daysAgo, List<(double, int)> sets) =>
    RankSessionLog(
      date: _now.subtract(Duration(days: daysAgo)),
      sets: [
        for (final (weight, reps) in sets)
          RankSetLog(weightKg: weight, reps: reps),
      ],
    );

RankExerciseHistory _history(
  String name,
  List<RankSessionLog> sessions, {
  String group = 'Chest',
  String sub = 'Middle Chest',
}) => RankExerciseHistory(
  name: name,
  muscleGroup: group,
  subMuscle: sub,
  sessions: sessions,
);

RankReport _report(
  List<RankExerciseHistory> history, {
  RankSex sex = RankSex.male,
}) => buildRankReport(
  history: history,
  sex: sex,
  now: _now,
);

RankedExercise _exercise(RankReport report, String name) {
  for (final group in report.groups) {
    for (final muscle in group.muscles) {
      for (final exercise in muscle.exercises) {
        if (exercise.name == name) return exercise;
      }
    }
  }
  fail('Cvik $name v reportu neni');
}

void main() {
  group('RankValue', () {
    test('mapuje body na nazvy ranku', () {
      expect(const RankValue(0).label, 'Iron I');
      expect(const RankValue(3).label, 'Bronze I');
      expect(const RankValue(6).label, 'Silver I');
      expect(const RankValue(12).label, 'Platinum I');
      expect(const RankValue(24).label, 'Alpha');
      expect(const RankValue(25).label, 'Alpha');
    });

    test('Alpha se nedeli na divize', () {
      expect(const RankValue(24.5).division, isNull);
      expect(const RankValue(17.5).division, 3);
    });

    test('postup k dalsimu ranku', () {
      expect(const RankValue(9).nextLabel, 'Gold II');
      expect(const RankValue(11.9).nextLabel, 'Platinum I');
      expect(const RankValue(24.2).nextLabel, isNull);
    });
  });

  group('Jeden cvik', () {
    test('100 kg x 1 na benchpressu je Platinum II', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(1, [(100, 1)]),
        ]),
      ]);
      final bench = _exercise(report, 'Barbell Bench Press');

      expect(bench.rank.label, 'Platinum II');
      expect(bench.e1rmKg, closeTo(100, 0.001));
      expect(bench.sets12w, 1);
    });

    test('hranice benchpressu pro muze jsou pevne v kg', () {
      final scale = rankStandardFor('Barbell Bench Press')!.scaleFor();
      const expected = [50, 62, 79, 92, 107, 120, 138, 151];

      for (var i = 0; i < expected.length; i++) {
        expect(scale.thresholds[i], expected[i], reason: 'prah $i');
      }
    });

    test('rank je hned po prvnim treninku', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(0, [(75, 5)]),
        ]),
      ]);
      expect(
        _exercise(report, 'Barbell Bench Press').rank.tier.index,
        greaterThanOrEqualTo(1),
      );
      expect(_exercise(report, 'Barbell Bench Press').sets12w, 1);
    });

    test('rozcvicka, drop sety a neplatna opakovani se ignoruji', () {
      final session = RankSessionLog(
        date: _now,
        sets: const [
          RankSetLog(weightKg: 200, reps: 1, setType: 'warmup'),
          RankSetLog(weightKg: 200, reps: 1, setType: 'drop_set'),
          RankSetLog(weightKg: 200, reps: 1, isCompleted: false),
          RankSetLog(weightKg: 0, reps: 10),
          RankSetLog(weightKg: 60, reps: 31),
          RankSetLog(weightKg: 0, reps: 0),
          RankSetLog(weightKg: 80, reps: 5),
        ],
      );
      final report = _report([
        _history('Barbell Bench Press', [session]),
      ]);
      final bench = _exercise(report, 'Barbell Bench Press');

      expect(bench.sets12w, 1);
      expect(bench.e1rmKg, closeTo(80 * (1 + 4 / 30), 0.001));
    });

    test('tri stejne treninky daji stejny rank jako jeden', () {
      final once = _report([
        _history('Barbell Bench Press', [
          _session(20, [(100, 2)]),
        ]),
      ]);
      final thrice = _report([
        _history('Barbell Bench Press', [
          _session(20, [(100, 2)]),
          _session(13, [(100, 2)]),
          _session(6, [(100, 2)]),
        ]),
      ]);

      expect(
        _exercise(thrice, 'Barbell Bench Press').rank.points,
        closeTo(_exercise(once, 'Barbell Bench Press').rank.points, 1e-6),
      );
    });

    test('novy rekord zvedne rank hned', () {
      final old = _report([
        _history('Barbell Bench Press', [
          _session(14, [(100, 5)]),
          _session(7, [(100, 5)]),
          _session(0, [(100, 5)]),
        ]),
      ]);
      final pr = _report([
        _history('Barbell Bench Press', [
          _session(14, [(100, 5)]),
          _session(7, [(100, 5)]),
          _session(0, [(120, 1)]),
        ]),
      ]);

      expect(
        _exercise(pr, 'Barbell Bench Press').rank.points,
        greaterThan(_exercise(old, 'Barbell Bench Press').rank.points),
      );
    });

    test('rank je trvaly – slabsi trenink po silnem ho nesnizi', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(60, [(150, 1)]),
          _session(1, [(100, 1)]),
        ]),
      ]);
      final bench = _exercise(report, 'Barbell Bench Press');

      expect(bench.allTimeE1rmKg, closeTo(150, 0.001));
      expect(bench.e1rmKg, closeTo(150, 0.001));
      expect(bench.bestWeightKg, 150);
      expect(bench.latestScore, closeTo(100, 0.001));
    });

    test('po pauze rank zustane, ale sets12w je nula', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(120, [(120, 1)]),
        ]),
      ]);
      final bench = _exercise(report, 'Barbell Bench Press');

      expect(bench.sets12w, 0);
      expect(bench.e1rmKg, closeTo(120, 0.001));
      expect(bench.rank.points, greaterThan(0));
    });
  });

  group('Strom a prumerovani', () {
    test('podsval je vazeny prumer cviku podle poctu serii', () {
      final report = _report([
        _history('Barbell Bench Press', [
          for (var i = 0; i < 12; i++) _session(i, [(100, 5)]),
        ]),
        _history('Smith Bench Press', [
          _session(2, [(60, 5)]),
        ]),
      ]);

      final chest = report.groupByName('Chest')!.muscles.single;
      final bench = _exercise(report, 'Barbell Bench Press');
      final smith = _exercise(report, 'Smith Bench Press');
      final expected = (bench.rank.points * 12 + smith.rank.points) / 13;

      expect(chest.rank!.points, closeTo(expected, 1e-6));
    });

    test('skupina je equal-weight prumer podsvalu', () {
      final report = _report([
        _history(
          'Barbell Full Squat',
          [
            _session(1, [(140, 3)]),
          ],
          group: 'Legs',
          sub: 'Quadriceps',
        ),
        _history(
          'Lever Lying Leg Curl',
          [
            _session(1, [(60, 8)]),
          ],
          group: 'Legs',
          sub: 'Hamstrings',
        ),
      ]);

      final legs = report.groupByName('Legs')!;
      final quads = legs.muscles.firstWhere((m) => m.name == 'Quadriceps');
      final hams = legs.muscles.firstWhere((m) => m.name == 'Hamstrings');

      expect(
        legs.rank!.points,
        closeTo((quads.rank!.points + hams.rank!.points) / 2, 1e-6),
      );
    });

    test('Chest, Shoulders a Abs maji jediny uzel', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(1, [(100, 5)]),
        ], sub: 'Upper Chest'),
        _history(
          'Barbell Seated Overhead Press',
          [
            _session(1, [(60, 5)]),
          ],
          group: 'Shoulders',
          sub: 'Front Delts',
        ),
        _history(
          'Cable Kneeling Crunch',
          [
            _session(1, [(60, 10)]),
          ],
          group: 'Core',
          sub: 'Obliques',
        ),
      ]);

      expect(report.groupByName('Chest')!.muscles.map((m) => m.name), [
        'Chest',
      ]);
      expect(report.groupByName('Shoulders')!.muscles.map((m) => m.name), [
        'Shoulders',
      ]);
      expect(report.groupByName('Abs')!.muscles.map((m) => m.name), ['Abs']);
    });

    test('Neck a Cardio se nerankuji', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(1, [(100, 5)]),
        ]),
        _history(
          'Lever Seated Crunch',
          [
            _session(1, [(50, 10)]),
          ],
          group: 'Neck',
          sub: 'Neck',
        ),
      ]);

      expect(report.rankedExerciseCount, 1);
      expect(report.notRankedExerciseNames, contains('Lever Seated Crunch'));
    });

    test('cvik bez standardu se zobrazi jako not ranked', () {
      final report = _report([
        _history('Band One Arm Twisting Chest Press', [
          _session(1, [(20, 10)]),
        ]),
      ]);

      expect(report.rankedExerciseCount, 0);
      expect(
        report.notRankedExerciseNames,
        contains('Band One Arm Twisting Chest Press'),
      );
    });

    test('prazdna skupina ma rank null', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(1, [(100, 5)]),
        ]),
      ]);

      expect(report.groupByName('Legs')!.rank, isNull);
      expect(report.groupByName('Legs')!.isEmpty, isTrue);
    });
  });

  group('Global', () {
    List<RankExerciseHistory> tenExercises() => [
      _history('Barbell Bench Press', [
        _session(1, [(100, 5)]),
      ]),
      _history('Smith Bench Press', [
        _session(1, [(90, 5)]),
      ]),
      _history(
        'Barbell Bent Over Row',
        [
          _session(1, [(90, 5)]),
        ],
        group: 'Back',
        sub: 'Upper Back',
      ),
      _history(
        'Lever T Bar Row',
        [
          _session(1, [(70, 6)]),
        ],
        group: 'Back',
        sub: 'Upper Back',
      ),
      _history(
        'Barbell Full Squat',
        [
          _session(1, [(140, 3)]),
        ],
        group: 'Legs',
        sub: 'Quadriceps',
      ),
      _history(
        'Barbell Deadlift',
        [
          _session(1, [(180, 2)]),
        ],
        group: 'Legs',
        sub: 'Hamstrings',
      ),
      _history(
        'Barbell Seated Overhead Press',
        [
          _session(1, [(60, 5)]),
        ],
        group: 'Shoulders',
        sub: 'Front Delts',
      ),
      _history(
        'Barbell Curl',
        [
          _session(1, [(40, 8)]),
        ],
        group: 'Biceps',
        sub: 'Biceps',
      ),
      _history(
        'Dumbbell Biceps Curl',
        [
          _session(1, [(20, 8)]),
        ],
        group: 'Biceps',
        sub: 'Biceps',
      ),
      _history(
        'Cable Kneeling Crunch',
        [
          _session(1, [(60, 10)]),
        ],
        group: 'Core',
        sub: 'Abs',
      ),
    ];

    test('odemkne se az od 10 rankovanych cviku', () {
      final nine = _report(tenExercises().take(9).toList());
      final ten = _report(tenExercises());

      expect(nine.global, isNull);
      expect(nine.globalUnlockRemaining, 1);
      expect(ten.global, isNotNull);
      expect(ten.globalUnlocked, isTrue);
      expect(ten.globalUnlockRemaining, 0);
    });

    test('global je equal-weight prumer dostupnych skupin', () {
      final report = _report(tenExercises());
      final groups = report.groups.where((g) => g.rank != null).toList();

      expect(groups.length, 6);
      expect(
        report.global!.points,
        closeTo(
          groups.fold<double>(0, (sum, g) => sum + g.rank!.points) /
              groups.length,
          1e-6,
        ),
      );
    });

    test('rank se pocita bez vahy tela', () {
      final report = buildRankReport(history: tenExercises(), now: _now);

      expect(report.global, isNotNull);
      expect(report.groups, isNotEmpty);
    });
  });

  group('Standardy', () {
    test('najdou se i s jinou velikosti pismen a mezerami', () {
      expect(rankStandardFor('barbell  bench press'), isNotNull);
      expect(rankStandardFor('BARBELL BENCH PRESS'), isNotNull);
      expect(rankStandardFor('Neznamy cvik'), isNull);
    });

    test('jednorucky maji prahy na jednu cinku', () {
      expect(rankStandardIsPerHand('Dumbbell Bench Press'), isTrue);
      expect(rankStandardIsPerHand('Barbell Bench Press'), isFalse);
    });

    test('prahy rostou a jsou kladne u muzu i zen', () {
      final scale = rankStandardFor('Sled Hack Squat')!.scaleFor();
      final female = rankStandardFor('Sled Hack Squat')!
          .scaleFor(sex: RankSex.female);

      for (final t in [scale.thresholds, female.thresholds]) {
        expect(t.first, greaterThan(0));
        for (var i = 1; i < t.length; i++) {
          expect(t[i], greaterThan(t[i - 1]));
        }
      }
      expect(female.thresholds.last, lessThan(scale.thresholds.last));
    });

    test('zenska tabulka da za stejny vykon vyssi rank', () {
      final session = [
        _session(1, [(60, 5)]),
      ];
      final male = _report([_history('Barbell Bench Press', session)]);
      final female = _report([
        _history('Barbell Bench Press', session),
      ], sex: RankSex.female);

      expect(
        _exercise(female, 'Barbell Bench Press').rank.points,
        greaterThan(_exercise(male, 'Barbell Bench Press').rank.points),
      );
    });

    test('vsechny rankovane cviky maji data pro obe pohlavi', () {
      expect(rankStandards.length, greaterThanOrEqualTo(100));
      for (final standard in rankStandards) {
        expect(
          standard.data.male.length,
          greaterThanOrEqualTo(5),
          reason: standard.name,
        );
        expect(
          standard.data.female.length,
          greaterThanOrEqualTo(5),
          reason: standard.name,
        );

        for (final sex in RankSex.values) {
          final scale = standard.scaleFor(sex: sex);
          expect(scale.thresholds, hasLength(8), reason: standard.name);
          expect(
            scale.thresholds.every((t) => t > 0),
            isTrue,
            reason: '${standard.name} / $sex',
          );
          for (var i = 1; i < 8; i++) {
            expect(
              scale.thresholds[i],
              greaterThan(scale.thresholds[i - 1]),
              reason: '${standard.name} / $sex / prah $i',
            );
          }
        }
      }
    });

    test('klicove varianty se nemichaji', () {
      // Barbell hack squat a strojovy hack squat jsou dva ruzne cviky.
      expect(rankStandardFor('Barbell Hack Squat')!.name, 'Barbell Hack Squat');
      expect(rankStandardFor('Sled Hack Squat')!.name, 'Sled Hack Squat');
      expect(
        rankStandardFor('Barbell Hack Squat')!.data.male,
        isNot(rankStandardFor('Sled Hack Squat')!.data.male),
      );

      // Obecny dumbbell curl neni seated varianta.
      expect(
        rankStandardFor('Dumbbell Biceps Curl')!.name,
        'Dumbbell Biceps Curl',
      );
      expect(
        rankStandardFor('Dumbbell Seated Bicep Curl')!.name,
        'Dumbbell Seated Bicep Curl',
      );

      // Kazdy cvik ma vlastni tabulku, ne tabulku souseda.
      final keys = rankStandards.map((s) => s.key).toList();
      expect(keys.toSet().length, keys.length);
    });

    test('varianty se hodnoti podle hlavniho cviku s koeficientem', () {
      final base = rankStandardFor('Barbell Incline Bench Press')!.scaleFor();
      final smith = rankStandardFor('Smith Incline Bench Press')!.scaleFor();
      expect(smith.thresholds, base.thresholds);

      final cable = rankStandardFor('Cable Lateral Raise')!.scaleFor();
      final oneArm = rankStandardFor('Cable One Arm Lateral Raise')!.scaleFor();
      for (var i = 0; i < 8; i++) {
        // Prahy jsou v celých kilech a každý rank je aspoň 3 kg široký,
        // takže u hodně lehkých cviků je poloviční práh jen přibližný.
        expect(oneArm.thresholds[i], lessThanOrEqualTo(cable.thresholds[i]));
        expect(
          oneArm.thresholds[i],
          greaterThanOrEqualTo(cable.thresholds[i] * 0.5 - 1),
        );
      }

      final ez = rankStandardFor('Ez-bar Close-grip Bench Press')!.scaleFor();
      final bar = rankStandardFor('Barbell Close-grip Bench Press')!.scaleFor();
      expect(ez.thresholds.first, closeTo(bar.thresholds.first * 0.9, 1));
    });

    test('varianta ma rank v reportu a jednoruckova varianta je na cinku', () {
      final report = _report([
        _history('Smith Incline Bench Press', [
          _session(1, [(100, 1)]),
        ]),
        _history(
          'Dumbbell One Arm Kickback',
          [
            _session(1, [(10, 10)]),
          ],
          group: 'Triceps',
          sub: 'Triceps',
        ),
      ]);

      expect(report.rankedExerciseCount, 2);
      expect(rankStandardIsPerHand('Dumbbell One Arm Kickback'), isTrue);
    });

    test('varianty jsou platne a neprekryvaji hlavni cviky', () {
      final mainKeys = rankStandards.map((s) => s.key).toSet();
      final seen = <String>{};
      for (final variant in rankVariants) {
        final key = rankExerciseKey(variant.name);
        expect(mainKeys.contains(key), isFalse, reason: variant.name);
        expect(seen.add(key), isTrue, reason: 'duplicita ${variant.name}');
        expect(
          rankStandards.any((s) => s.name == variant.base),
          isTrue,
          reason: '${variant.name} -> ${variant.base}',
        );
        expect(variant.coefficient, inInclusiveRange(0.3, 1.2));
      }
    });

    test('kazdy mapovany cvik existuje v seedu', () {
      final lines = File('supabase/seed.sql').readAsLinesSync();
      final start = lines.indexWhere(
        (l) => l.contains('with data(muscle, sub, name, type, equipment'),
      );
      expect(start, greaterThanOrEqualTo(0), reason: 'chybi blok katalogu');
      final end = lines.indexWhere(
        (l) => l.contains('insert into public.exercises'),
        start,
      );
      expect(end, greaterThan(start));

      final rowRe = RegExp(r"^\s*\('([^']*)',\s*'([^']*)',\s*'([^']*)'");
      final names = <String>{};
      for (final line in lines.sublist(start, end)) {
        final match = rowRe.firstMatch(line);
        if (match != null) names.add(rankExerciseKey(match.group(3)!));
      }
      expect(names.length, greaterThan(1000));

      final missing = [
        for (final standard in rankStandards)
          if (!names.contains(standard.key)) standard.name,
      ];
      expect(missing, isEmpty, reason: 'Cviky mimo katalog: $missing');

      final missingVariants = [
        for (final variant in rankVariants)
          if (!names.contains(rankExerciseKey(variant.name))) variant.name,
      ];
      expect(
        missingVariants,
        isEmpty,
        reason: 'Varianty mimo katalog: $missingVariants',
      );
    });

    test('tabulky jsou monotonni a nikdo nesdili cizi data', () {
      final signatures = <String, String>{};
      for (final standard in rankStandards) {
        for (final rows in [standard.data.male, standard.data.female]) {
          for (var r = 0; r < rows.length; r++) {
            for (var c = 2; c <= 5; c++) {
              expect(
                rows[r][c],
                greaterThanOrEqualTo(rows[r][c - 1]),
                reason: '${standard.name} radek ${rows[r][0]} kg',
              );
            }
            if (r > 0) {
              expect(
                rows[r][0],
                greaterThan(rows[r - 1][0]),
                reason: standard.name,
              );
              for (var c = 1; c <= 5; c++) {
                expect(
                  rows[r][c],
                  greaterThanOrEqualTo(rows[r - 1][c]),
                  reason: '${standard.name} sloupec $c',
                );
              }
            }
          }
        }

        final signature = '${standard.data.male}|${standard.data.female}';
        final other = signatures[signature];
        expect(
          other,
          isNull,
          reason: '${standard.name} ma stejna data jako $other',
        );
        signatures[signature] = standard.name;
      }
    });

    test('drive odhadovane stroje maji realna data', () {
      final dip = rankStandardFor('Lever Seated Dip')!;
      final crunch = rankStandardFor('Lever Seated Crunch')!;

      expect(dip.data.male, isNotEmpty);
      expect(dip.data.female, isNotEmpty);
      expect(crunch.data.male, isNotEmpty);
      expect(crunch.data.female, isNotEmpty);

      // Aliasy na nazvy ze Strength Levelu miri na stejny standard.
      expect(rankStandardFor('Seated Dip Machine')?.name, 'Lever Seated Dip');
      expect(
        rankStandardFor('Machine Seated Crunch')?.name,
        'Lever Seated Crunch',
      );
    });
  });

  group('Set pro další rank', () {
    test('stejný počet opakování, váha stačí na další rank', () {
      final report = _report([
        _history('Barbell Bench Press', [
          _session(1, [(100, 8)]),
        ]),
      ]);
      final bench = _exercise(report, 'Barbell Bench Press');
      final weight = bench.nextSetWeightKg!;

      // Se stejným počtem opakování musí e1RM dosáhnout dalšího ranku.
      final e1rm = weight * (1 + (bench.bestReps - 1) / 30);
      expect(e1rm, greaterThanOrEqualTo(bench.nextE1rmKg!));
      // ...a o víc než půl kila nepřestřelí.
      expect(e1rm - bench.nextE1rmKg!, lessThan(0.5 * 1.24));
      expect(weight, greaterThan(bench.bestWeightKg));
    });
  });

  group('Pokrytí katalogu', () {
    // Cviky s váhou, které záměrně nemají rank (gumy, protahování, vlastní váha).
    const notRanked = <String>{
    'Assisted Chest Dip (kneeling)',
    'Assisted Motion Russian Twist',
    'Assisted Parallel Close Grip Pull-up',
    'Assisted Pull-up',
    'Assisted Standing Chin-up',
    'Assisted Standing Pull-up',
    'Assisted Triceps Dip (kneeling)',
    'Assisted Wide-grip Chest Dip (kneeling)',
    'Band Alternating Biceps Curl',
    'Band Alternating V-up',
    'Band Assisted Pull-up',
    'Band Assisted Wheel Rollerout',
    'Band Bench Press',
    'Band Bent-over Hip Extension',
    'Band Bicycle Crunch',
    'Band Close-grip Pulldown',
    'Band Close-grip Push-up',
    'Band Concentration Curl',
    'Band Fixed Back Close Grip Pulldown',
    'Band Fixed Back Underhand Pulldown',
    'Band Front Lateral Raise',
    'Band Front Raise',
    'Band Hip Lift',
    'Band Horizontal Pallof Press',
    'Band Jack Knife Sit-up',
    'Band Kneeling One Arm Pulldown',
    'Band Kneeling Twisting Crunch',
    'Band Lying Hip Internal Rotation',
    'Band Lying Straight Leg Raise',
    'Band One Arm Overhead Biceps Curl',
    'Band One Arm Single Leg Split Squat',
    'Band One Arm Standing Low Row',
    'Band One Arm Twisting Chest Press',
    'Band One Arm Twisting Seated Row',
    'Band Pull Through',
    'Band Push Sit-up',
    'Band Reverse Fly',
    'Band Reverse Wrist Curl',
    'Band Seated Hip Internal Rotation',
    'Band Seated Twist',
    'Band Shoulder Press',
    'Band Shrug',
    'Band Side Triceps Extension',
    'Band Single Leg Calf Raise',
    'Band Single Leg Reverse Calf Raise',
    'Band Single Leg Split Squat',
    'Band Squat',
    'Band Squat Row',
    'Band Standing Crunch',
    'Band Standing Rear Delt Row',
    'Band Standing Twisting Crunch',
    'Band Step-up',
    'Band Stiff Leg Deadlift',
    'Band Straight Back Stiff Leg Deadlift',
    'Band Straight Leg Deadlift',
    'Band Twisting Overhead Press',
    'Band Two Legs Calf Raise - (band Under Both Legs) V. 2',
    'Band Underhand Pulldown',
    'Band V-up',
    'Band Vertical Pallof Press',
    'Band Wrist Curl',
    'Band Y-raise',
    'Barbell Press Sit-up',
    'Barbell Rollerout',
    'Barbell Rollerout From Bench',
    'Barbell Sitted Alternate Leg Raise',
    'Barbell Sitted Alternate Leg Raise (female)',
    'Barbell Standing Ab Rollerout',
    'Cable Assisted Inverse Leg Curl',
    'Cable Seated Shoulder Internal Rotation',
    'Calf Stretch with Rope',
    'Deep Push Up',
    'Dumbbell Lying External Shoulder Rotation',
    'Dumbbell Seated One Arm Rotate',
    'Dumbbell Single Arm Overhead Carry',
    'Farmers Walk',
    'Intermediate Hip Flexor and Quad Stretch',
    'Kettlebell Turkish Get Up (squat Style)',
    'Landmine Lateral Raise',
    'Lever Assisted Chin-up',
    'Peroneals Stretch',
    'Posterior Tibialis Stretch',
    'Push-up Close-grip Off Dumbbell',
    'Reclining Big Toe Pose with Rope',
    'Resistance Band Hip Thrusts on Knees (female)',
    'Resistance Band Leg Extension',
    'Resistance Band Seated Biceps Curl',
    'Resistance Band Seated Chest Press',
    'Resistance Band Seated Hip Abduction',
    'Resistance Band Seated Shoulder Press',
    'Resistance Band Seated Straight Back Row',
    'Roller Back Stretch',
    'Roller Hip Lat Stretch',
    'Roller Hip Stretch',
    'Roller Reverse Crunch',
    'Roller Seated Shoulder Flexor Depresor Retractor',
    'Roller Seated Single Leg Shoulder Flexor Depresor Retractor',
    'Roller Side Lat Stretch',
    'Standing Hamstring and Calf Stretch with Strap',
    'Standing Wheel Rollerout',
    'Wheel Rollerout',
    };

    test('každý cvik s váhou je rankovaný, nebo je výslovně vyřazený', () {
      final lines = File('supabase/seed.sql').readAsLinesSync();
      final rowRe = RegExp(
        r"^\s*\('([^']*)',\s*'([^']*)',\s*'((?:[^']|'')*)',\s*'([a-z_]+)'",
      );
      final skip = notRanked.map(rankExerciseKey).toSet();
      final missing = <String>[];
      for (final line in lines) {
        final match = rowRe.firstMatch(line);
        if (match == null || match.group(4) != 'weight_reps') continue;
        final name = match.group(3)!.replaceAll("''", "'");
        if (rankStandardFor(name) == null && !skip.contains(rankExerciseKey(name))) {
          missing.add(name);
        }
      }
      expect(missing, isEmpty, reason: 'Cviky bez ranku: $missing');
    });
  });
}
