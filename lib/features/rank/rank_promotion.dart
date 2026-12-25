import 'rank_engine.dart';
import 'rank_model.dart';

/// Čeho se povýšení týká. Pořadí = důležitost (cvik < celkový).
enum RankPromotionKind { exercise, global }

/// Jak velké povýšení bylo. Pořadí = důležitost.
enum RankPromotionLevel {
  /// Cvik poprvé dostal rank (nebo se odemkl celkový rank).
  firstRank,

  /// Změna divize uvnitř stejného stupně (Silver II → Silver III).
  division,

  /// Nový stupeň (Silver III → Gold I).
  tier,
}

/// Jedno povýšení ranku po uložení tréninku.
class RankPromotion {
  const RankPromotion({
    required this.kind,
    required this.name,
    required this.before,
    required this.after,
    required this.level,
  });

  final RankPromotionKind kind;

  /// Název cviku, nebo "Overall rank" u celkového ranku.
  final String name;

  /// Rank před tréninkem, `null` = cvik ještě neměl rank.
  final RankValue? before;
  final RankValue after;
  final RankPromotionLevel level;

  /// Kolik divizí se přeskočilo (u prvního ranku 0).
  int get jump => before == null ? 0 : rankStep(after) - rankStep(before!);

  /// Plná oslava jen u odemčení celkového ranku.
  bool get isEpic => kind == RankPromotionKind.global;

  /// Jemná oslava: změna divize nebo první rank cviku.
  bool get isSubtle => !isEpic && level != RankPromotionLevel.tier;

  /// Text "Silver II → Gold III" (u prvního ranku "Unranked → Silver II").
  String get transitionLabel =>
      '${before?.label ?? 'Unranked'} → ${after.label}';
}

/// Rank jako celé číslo 0–24 (tier * 3 + divize). Alpha má vždy 24.
///
/// Povýšením je až zvýšení tohoto čísla – plynulý posun uvnitř divize
/// se nehlásí.
int rankStep(RankValue value) => value.points.floor().clamp(0, 24);

/// Porovná rank před a po tréninku a vrátí jen povýšení.
///
/// Řazení je od nejmenšího po největší, takže největší je poslední
/// (oslava graduje). Pokles se nehlásí. Skupiny se nehlásí vůbec,
/// hlásí se jen jednotlivé cviky a odemčení celkového ranku.
/// Když [before] chybí (načtení selhalo), vrací se prázdný seznam.
List<RankPromotion> diffRankReports(RankReport? before, RankReport after) {
  if (before == null) return const [];

  final result = <RankPromotion>[];

  // Celkový rank (odemčení po 10 cvicích = první rank).
  final globalAfter = after.globalUnlocked ? after.global : null;
  final globalBefore = before.globalUnlocked ? before.global : null;
  _add(
    result,
    kind: RankPromotionKind.global,
    name: 'Overall rank',
    before: globalBefore,
    after: globalAfter,
  );

  // Cviky.
  final beforeExercises = <String, RankValue>{
    for (final group in before.groups)
      for (final muscle in group.muscles)
        for (final exercise in muscle.exercises) exercise.name: exercise.rank,
  };
  for (final group in after.groups) {
    for (final muscle in group.muscles) {
      for (final exercise in muscle.exercises) {
        _add(
          result,
          kind: RankPromotionKind.exercise,
          name: exercise.name,
          before: beforeExercises[exercise.name],
          after: exercise.rank,
        );
      }
    }
  }

  result.sort(_compareImportance);
  return result;
}

void _add(
  List<RankPromotion> out, {
  required RankPromotionKind kind,
  required String name,
  required RankValue? before,
  required RankValue? after,
}) {
  if (after == null) return;

  final RankPromotionLevel level;
  if (before == null) {
    level = RankPromotionLevel.firstRank;
  } else if (rankStep(after) <= rankStep(before)) {
    return;
  } else if (after.tier.index > before.tier.index) {
    level = RankPromotionLevel.tier;
  } else {
    level = RankPromotionLevel.division;
  }

  out.add(
    RankPromotion(
      kind: kind,
      name: name,
      before: before,
      after: after,
      level: level,
    ),
  );
}

int _compareImportance(RankPromotion a, RankPromotion b) {
  final byKind = a.kind.index.compareTo(b.kind.index);
  if (byKind != 0) return byKind;
  final byLevel = a.level.index.compareTo(b.level.index);
  if (byLevel != 0) return byLevel;
  final byJump = a.jump.compareTo(b.jump);
  if (byJump != 0) return byJump;
  return b.name.compareTo(a.name);
}
