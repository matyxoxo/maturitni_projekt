import 'dart:math' as math;

import 'rank_model.dart';
import 'rank_standards_data.dart';
import 'rank_variants.dart';

/// Percentily, které Strength Level publikuje u svých pěti úrovní.
///
/// Podle jejich FAQ: Beginner = 5., Novice = 20., Intermediate = 50.,
/// Advanced = 80. a Elite = 95. percentil.
const List<double> rankPublishedPercentiles = [5, 20, 50, 80, 95];

/// Hranice (stropy) našich osmi rankovaných úrovní v percentilech.
///
/// Pořadí: Iron, Bronze, Silver, Gold, Platinum, Diamond, Master,
/// Grandmaster; nad poslední hodnotou je Alpha.
///
/// Hranice jsou zvolené tak, aby měl každý rank od Bronze po Grandmaster
/// zhruba stejně široké pásmo v kilogramech (u benchpressu kolem 15 kg)
/// a běžný pravidelný cvičenec byl uprostřed (Platinum). Strength Level
/// publikuje jen percentily 5, 20, 50, 80 a 95; mezi nimi se interpoluje
/// lineárně, pod 5. a nad 95. percentilem se pokračuje stejným sklonem.
const List<double> rankBoundaryPercentiles = [0, 10, 25, 42, 60, 75, 88, 95];

/// Vzorová váha těla, pro kterou se z tabulek Strength Level berou prahy.
///
/// Rank NEZÁVISÍ na váze uživatele – všichni muži (a všechny ženy) mají
/// stejné prahy v kilogramech. Vzorová váha jen určuje, ze kterého řádku
/// zdrojové tabulky se prahy převezmou: čím vyšší, tím těžší ranky.
const double kRankReferenceWeightMaleKg = 80;
const double kRankReferenceWeightFemaleKg = 65;

/// Jeden rankovaný cvik.
///
/// Kilogramové prahy nejsou v kódu napsané – berou se z [rankTableData],
/// což je vygenerovaná mužská a ženská tabulka "By Bodyweight" ze
/// Strength Levelu. Pro vzorovou váhu těla se mezi řádky lineárně
/// interpoluje, stejně jako to dělá jejich tabulka mezi 5kg kroky.
class RankStandard {
  const RankStandard({
    required this.name,
    this.aliases = const [],
    this.perHand = false,
    this.coefficient = 1.0,
  });

  /// Přesný název cviku v `exercises.exercise_name`.
  final String name;

  /// Další názvy, které se mají mapovat na stejný standard.
  final List<String> aliases;

  /// U jednoruček se zapisuje váha jedné činky.
  final bool perHand;

  /// Násobek prahů – u variant hlavních cviků (viz [rankVariants]).
  final double coefficient;

  String get key => rankExerciseKey(name);

  RankTableData get data {
    final table = rankTableData[key];
    if (table == null) {
      throw StateError('Chybí tabulka standardů pro "$name".');
    }
    return table;
  }

  /// Prahy (e1RM v kg) pro dané pohlaví.
  ///
  /// Prahy jsou stejné pro všechny uživatele stejného pohlaví –
  /// viz [kRankReferenceWeightMaleKg].
  RankScale scaleFor({RankSex sex = RankSex.male}) {
    final rows = sex == RankSex.female ? data.female : data.male;
    final referenceKg = sex == RankSex.female
        ? kRankReferenceWeightFemaleKg
        : kRankReferenceWeightMaleKg;
    final levels = _levelsAt(rows, referenceKg);
    return RankScale(
      thresholds: _wholeKg([
        for (final kg in _thresholdsKgAt(levels)) kg * coefficient,
      ]),
    );
  }
}

/// Pět publikovaných úrovní interpolovaných na přesnou váhu těla.
List<double> _levelsAt(List<List<int>> rows, double bodyWeightKg) {
  final lowest = rows.first[0].toDouble();
  final highest = rows.last[0].toDouble();
  final bw = bodyWeightKg.clamp(lowest, highest).toDouble();

  for (var i = 0; i < rows.length - 1; i++) {
    final lo = rows[i];
    final hi = rows[i + 1];
    if (bw <= hi[0]) {
      final span = (hi[0] - lo[0]).toDouble();
      final t = span == 0 ? 0.0 : (bw - lo[0]) / span;
      return [for (var c = 1; c <= 5; c++) lo[c] + t * (hi[c] - lo[c])];
    }
  }

  return [for (var c = 1; c <= 5; c++) rows.last[c].toDouble()];
}

/// Převede pět publikovaných úrovní na osm hranic našich ranků.
///
/// Mezi publikovanými body se interpoluje lineárně v percentilech;
/// nad Elitem (95) se pokračuje stejným sklonem jako mezi 80 a 95.
List<double> _thresholdsKgAt(List<double> levels) {
  final beginner = levels[0];
  final novice = levels[1];
  final intermediate = levels[2];
  final advanced = levels[3];
  final elite = levels[4];

  double at(double percentile) {
    if (percentile <= 20) {
      return _lerp(beginner, novice, (percentile - 5) / 15);
    }
    if (percentile <= 50) {
      return _lerp(novice, intermediate, (percentile - 20) / 30);
    }
    if (percentile <= 80) {
      return _lerp(intermediate, advanced, (percentile - 50) / 30);
    }
    if (percentile <= 95) {
      return _lerp(advanced, elite, (percentile - 80) / 15);
    }
    return elite + (elite - advanced) * (percentile - 95) / 15;
  }

  // Pod 5. percentilem se extrapoluje, takže u cviků s malými čísly by
  // práh mohl vyjít nulový nebo záporný – hlídáme kladné a rostoucí prahy.
  final thresholds = <double>[];
  for (final percentile in rankBoundaryPercentiles) {
    final raw = at(percentile);
    final floor = thresholds.isEmpty ? 1.0 : thresholds.last + 0.5;
    thresholds.add(math.max(raw, floor));
  }
  return thresholds;
}

/// Zaokrouhlí prahy na celá kila a zajistí, aby každý rank byl aspoň
/// 3 kg široký (každá ze tří divizí tak má aspoň 1 kg).
List<double> _wholeKg(List<double> raw) {
  final result = <double>[];
  for (final kg in raw) {
    final floor = result.isEmpty ? 3.0 : result.last + 3;
    result.add(math.max(kg.roundToDouble(), floor));
  }
  return result;
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

String rankExerciseKey(String name) {
  final buffer = StringBuffer();
  for (final rune in name.toLowerCase().runes) {
    final char = String.fromCharCode(rune);
    if (RegExp('[a-z0-9]').hasMatch(char)) buffer.write(char);
  }
  return buffer.toString();
}

/// Všechny rankované cviky. Seznam i tabulky jsou generované
/// z `tool/rank_standards_mapping.dart`; tady se jen obalí do objektů.
final List<RankStandard> rankStandards = [
  for (final entry in rankStandardEntries)
    RankStandard(
      name: entry.name,
      aliases: entry.aliases,
      perHand: entry.perHand,
    ),
];

final Map<String, RankStandard> _standardsByKey = {
  for (final standard in rankStandards) standard.key: standard,
  for (final standard in rankStandards)
    for (final alias in standard.aliases) rankExerciseKey(alias): standard,
  // Varianty se hodnotí podle hlavního cviku s koeficientem.
  for (final variant in rankVariants)
    rankExerciseKey(variant.name): _variantStandard(variant),
};

RankStandard _variantStandard(RankVariant variant) {
  final base = rankStandards.firstWhere(
    (standard) => standard.name == variant.base,
    orElse: () => throw StateError(
      'Varianta "${variant.name}" odkazuje na neznámý cvik "${variant.base}".',
    ),
  );
  return RankStandard(
    name: base.name,
    perHand: base.perHand,
    coefficient: variant.coefficient,
  );
}

/// Najde standard podle názvu cviku. Vrací `null`, pokud cvik
/// zatím rankovaný není.
RankStandard? rankStandardFor(String exerciseName) {
  return _standardsByKey[rankExerciseKey(exerciseName)];
}

/// Cviky, u kterých se zapisuje váha jedné činky.
bool rankStandardIsPerHand(String exerciseName) {
  return rankStandardFor(exerciseName)?.perHand ?? false;
}
