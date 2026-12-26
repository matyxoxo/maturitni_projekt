import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../rank/rank_standards.dart';

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.exerciseType,
    required this.equipment,
    required this.gifUrl,
    required this.muscleGroup,
    required this.subMuscleGroup,
  });

  final String id;
  final String name;
  final String exerciseType;
  final String? equipment;
  final String? gifUrl;
  final String muscleGroup;
  final String subMuscleGroup;

  /// Cvik ma standard ve Strength Level tabulce, takze se z nej pocita rank.
  bool get isRanked => _indexOf(this).isRanked;

  factory Exercise.fromRow(Map<String, dynamic> row) {
    final sub = row['sub_muscle_groups'] as Map<String, dynamic>?;
    final group = sub?['muscle_groups'] as Map<String, dynamic>?;
    return Exercise(
      id: row['exercise_id'] as String,
      name: row['exercise_name'] as String,
      exerciseType: row['exercise_type'] as String,
      equipment: row['equipment'] as String?,
      gifUrl: row['exercise_icon_url'] as String?,
      muscleGroup: group?['muscle_group_name'] as String? ?? '',
      subMuscleGroup: sub?['sub_muscle_name'] as String? ?? '',
    );
  }
}

final exercisesProvider = FutureProvider<List<Exercise>>((ref) async {
  final userId = Supabase.instance.client.auth.currentUser?.id;
  const pageSize = 1000;
  final rows = <Map<String, dynamic>>[];
  var from = 0;
  while (true) {
    final batch = await Supabase.instance.client
        .from('exercises')
        .select('''
          exercise_id, exercise_name, exercise_type, equipment,
          exercise_icon_url,
          sub_muscle_groups (sub_muscle_name, muscle_groups (muscle_group_name))
        ''')
        .or('user_id.is.null,user_id.eq.$userId')
        .order('exercise_name')
        .range(from, from + pageSize - 1);
    rows.addAll(batch);
    if (batch.length < pageSize) break;
    from += pageSize;
  }
  final exercises = rows.map(Exercise.fromRow).toList();
  // Index pro hledání a rank standardy se připraví hned po načtení,
  // aby první hledání nebylo pomalé.
  for (final e in exercises) {
    _indexOf(e);
  }
  return exercises;
});

final muscleGroupsProvider = Provider<List<String>>((ref) {
  final exercises = ref.watch(exercisesProvider).value ?? [];
  final groups = exercises.map((e) => e.muscleGroup).toSet().toList()..sort();
  return groups;
});

const _freeWeightEquipment = {
  'barbell', 'dumbbell', 'ez bar', 'ez-bar', 'olympic bar',
  'kettlebell', 'trap bar',
};

/// Zkratky a hovorové názvy, které se při hledání rozbalí na pojmy z názvů.
const _synonyms = <String, List<String>>{
  'db': ['dumbbell'],
  'bb': ['barbell'],
  'kb': ['kettlebell'],
  'ohp': ['overhead', 'press'],
  'rdl': ['romanian', 'deadlift'],
  'bp': ['bench', 'press'],
  'dl': ['deadlift'],
  'pullup': ['pull', 'up'],
  'pullups': ['pull', 'up'],
  'chinup': ['chin', 'up'],
  'pushup': ['push', 'up'],
  'pushups': ['push', 'up'],
  'situp': ['sit', 'up'],
  'tricep': ['triceps'],
  'bicep': ['biceps'],
  'delts': ['shoulders'],
  'delt': ['shoulders'],
  'quads': ['quadriceps'],
  'quad': ['quadriceps'],
  'hams': ['hamstrings'],
  'glute': ['glutes'],
  'lat': ['lats'],
  'pecs': ['chest'],
  'pec': ['chest'],
  'abs': ['abs', 'core'],
};

/// Předpočítané údaje cviku pro rychlé hledání (počítají se jednou).
class _SearchIndex {
  _SearchIndex(Exercise e)
    : isRanked = rankStandardFor(e.name) != null,
      name = _normalize(e.name),
      sub = _normalize(e.subMuscleGroup),
      group = _normalize(e.muscleGroup),
      equipment = _normalize(e.equipment ?? '') {
    nameWords = name.split(' ').where((w) => w.isNotEmpty).toList();
    compactName = nameWords.join();
    isFreeWeight = _freeWeightEquipment.any(
      (w) => (e.equipment?.toLowerCase() ?? '').contains(w),
    );
  }

  final bool isRanked;
  final String name;
  final String sub;
  final String group;
  final String equipment;
  late final List<String> nameWords;
  late final String compactName;
  late final bool isFreeWeight;
}

final Expando<_SearchIndex> _indexes = Expando<_SearchIndex>('exerciseIndex');

_SearchIndex _indexOf(Exercise e) => _indexes[e] ??= _SearchIndex(e);

final RegExp _nonAlnum = RegExp('[^a-z0-9]+');

/// Malá písmena, bez interpunkce ("Close-Grip" == "close grip").
String _normalize(String text) =>
    text.toLowerCase().replaceAll(_nonAlnum, ' ').trim();

/// Jednotné číslo ("curls" -> "curl"), ale ne "press", "abs" apod.
String _singular(String word) {
  if (word.length > 3 &&
      word.endsWith('s') &&
      !word.endsWith('ss') &&
      !_synonyms.containsKey(word)) {
    return word.substring(0, word.length - 1);
  }
  return word;
}

List<String> _tokens(String normalized) {
  final result = <String>[];
  for (final raw in normalized.split(' ')) {
    if (raw.isEmpty) continue;
    final synonym = _synonyms[raw];
    if (synonym != null) {
      result.addAll(synonym);
    } else {
      result.add(_singular(raw));
    }
  }
  return result;
}

/// Počet úprav (vložení, smazání, záměna) mezi [a] a [b], nejvýš [limit]+1.
int _editDistance(String a, String b, int limit) {
  if ((a.length - b.length).abs() > limit) return limit + 1;
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0);
    current[0] = i;
    var rowMin = current[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final value = [
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
      current[j] = value;
      if (value < rowMin) rowMin = value;
    }
    if (rowMin > limit) return limit + 1;
    previous = current;
  }
  return previous.last;
}

/// Překlep prohozením dvou sousedních písmen ("benhc" -> "bench").
bool _isSwap(String a, String b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length - 1; i++) {
    if (a[i] != b[i]) {
      return a[i] == b[i + 1] &&
          a[i + 1] == b[i] &&
          a.substring(i + 2) == b.substring(i + 2);
    }
  }
  return false;
}

/// Skóre jednoho slova dotazu vůči cviku, nebo -1.
int _tokenScore(_SearchIndex x, String t) {
  var best = -1;
  for (final word in x.nameWords) {
    final singular = _singular(word);
    if (word == t || singular == t) return 55;
    if (word.startsWith(t)) best = best < 50 ? 50 : best;
  }
  if (best >= 0) return best;

  if (x.sub.split(' ').any((w) => w.startsWith(t))) return 30;
  if (x.group.split(' ').any((w) => w.startsWith(t))) return 30;
  if (x.equipment.split(' ').any((w) => w.startsWith(t))) return 20;

  // Překlep: u delších slov povol jednu (u dlouhých dvě) chyby.
  if (t.length >= 4) {
    final limit = t.length >= 8 ? 2 : 1;
    for (final word in x.nameWords) {
      if (word.length < 3) continue;
      // Porovnává se začátek slova o délce dotazu (±1 písmeno), takže
      // "dumbel" najde i "dumbbell".
      for (final len in [t.length, t.length + 1]) {
        final head = word.length > len ? word.substring(0, len) : word;
        if (_editDistance(t, head, limit) <= limit || _isSwap(t, head)) {
          return 36;
        }
      }
    }
  }
  return -1;
}

int _matchScore(Exercise e, String query) {
  final x = _indexOf(e);
  final q = _normalize(query);
  if (q.isEmpty) return -1;

  if (x.name == q) return 100;
  if (x.name.startsWith(q)) return 70;
  if (' ${x.name}'.contains(' $q')) return 60;
  if (x.name.contains(q)) return 40;
  // "pushup" najde "push up".
  if (!q.contains(' ') && q.length >= 4 && x.compactName.contains(q)) {
    return 38;
  }

  final tokens = _tokens(q);
  if (tokens.isEmpty) return -1;

  // Každé slovo dotazu musí něco najít (pořadí nehraje roli).
  var lowest = 1000;
  for (final token in tokens) {
    final score = _tokenScore(x, token);
    if (score < 0) return -1;
    if (score < lowest) lowest = score;
  }
  // Slova v názvu jsou lepší než shoda jen ve svalu či vybavení.
  return lowest >= 50 ? 58 : lowest;
}

int _freeWeightBonus(Exercise e) => _indexOf(e).isFreeWeight ? 15 : 0;

/// Rankovane cviky maji pri hledani prednost.
///
/// Bonus je zamerne vyssi nez rozdil mezi shodou v podsvalu (30)
/// a shodou slova v nazvu (60), aby se pri hledani "biceps" ukazaly
/// rankovane cviky nahore. Presna shoda nazvu zustava vzdy prvni.
const int _rankedBonus = 30;

class _ScoredExercise {
  const _ScoredExercise(this.exercise, this.match, this.weight);

  final Exercise exercise;
  final int match;
  final int weight;
}

List<Exercise> filterExercises(
  List<Exercise> exercises, {
  required String query,
  String? muscleGroup,
}) {
  var result = exercises;
  if (muscleGroup != null) {
    result = result.where((e) => e.muscleGroup == muscleGroup).toList();
  }
  if (query.trim().isEmpty) {
    // Bez hledání drž ranked cviky nahoře, jinak zachovej původní pořadí.
    return [
      ...result.where((e) => e.isRanked),
      ...result.where((e) => !e.isRanked),
    ];
  }

  final scored = <_ScoredExercise>[];
  for (final e in result) {
    final match = _matchScore(e, query);
    if (match < 0) continue;
    final weight =
        match + _freeWeightBonus(e) + (e.isRanked ? _rankedBonus : 0);
    scored.add(_ScoredExercise(e, match, weight));
  }
  scored.sort((a, b) {
    // Presna shoda nazvu je vzdy prvni, i kdyz je cvik nerankovany.
    final aExact = a.match == 100;
    final bExact = b.match == 100;
    if (aExact != bExact) return aExact ? -1 : 1;

    if (a.weight != b.weight) return b.weight.compareTo(a.weight);

    // Pri stejnem skore drz ranked cviky nahore.
    if (a.exercise.isRanked != b.exercise.isRanked) {
      return a.exercise.isRanked ? -1 : 1;
    }

    final byLength =
        a.exercise.name.length.compareTo(b.exercise.name.length);
    if (byLength != 0) return byLength;
    return a.exercise.name.compareTo(b.exercise.name);
  });
  return scored.map((entry) => entry.exercise).toList();
}
