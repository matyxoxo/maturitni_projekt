// Varianty hlavních cviků, které nemají vlastní tabulku Strength Level.
//
// Varianta se hodnotí podle tabulky hlavního cviku ([base]) a její prahy
// se vynásobí [coefficient]:
//   * 1,0 – stejný pohyb a stejné nářadí (sedě/stoje, alternující, na míči,
//     jednoruč s jednoručkou, Smith machine místo velké činky),
//   * 0,9 – EZ tyč místo rovné činky,
//   * 0,5 – jednoruční cvik na kladce podle obouručního (váha se dělí dvěma).
//
// Seznam vznikl automatickým hledáním a ručně se zkontroloval. Ostatní
// cviky zatím rank nemají.

/// Jedna varianta hlavního cviku.
class RankVariant {
  const RankVariant({
    required this.name,
    required this.base,
    required this.coefficient,
  });

  /// Přesný název cviku v `exercises.exercise_name`.
  final String name;

  /// Název rankovaného cviku, jehož tabulka se použije.
  final String base;

  /// Násobek prahů hlavního cviku.
  final double coefficient;
}

const List<RankVariant> rankVariants = [
  RankVariant(
    name: 'Smith Bent Over Row',
    base: 'Barbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez-bar Close-grip Bench Press',
    base: 'Barbell Close-grip Bench Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Smith Close-grip Bench Press',
    base: 'Barbell Close-grip Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Seated Curls',
    base: 'Barbell Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Smith Deadlift',
    base: 'Barbell Deadlift',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Decline Bench Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Full Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Hack Squat',
    base: 'Barbell Hack Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Incline Bench Press',
    base: 'Barbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Jm Bench Press',
    base: 'Barbell Jm Bench Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Rear Lunge V. 2',
    base: 'Barbell Rear Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Bar Reverse Grip Bent Over Row',
    base: 'Barbell Reverse Grip Bent Over Row',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Smith Reverse Grip Bent Over Row',
    base: 'Barbell Reverse Grip Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Single Leg Split Squat',
    base: 'Barbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Seated Overhead Triceps Extension',
    base: 'Barbell Standing Overhead Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Upright Row V. 2',
    base: 'Barbell Upright Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Upright Row',
    base: 'Barbell Upright Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Wrist Curl V. 2',
    base: 'Barbell Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Seated Wrist Curl',
    base: 'Barbell Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Cable Seated Curl', base: 'Cable Curl', coefficient: 1.0),
  RankVariant(
    name: 'Cable Seated Crunch',
    base: 'Cable Kneeling Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable One Arm Lateral Raise',
    base: 'Cable Lateral Raise',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Overhead Curl on Exercise Ball',
    base: 'Cable Overhead Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated Overhead Curl',
    base: 'Cable Overhead Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated One Arm Alternate Row',
    base: 'Cable Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable One Arm Fly on Exercise Ball',
    base: 'Cable Standing Fly',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Dumbbell Arnold Press V. 2',
    base: 'Dumbbell Arnold Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Bench Seated Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Biceps Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternating Seated Bicep Curl on Exercise Ball',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Kneeling Bicep Curl Exercise Ball',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Seated Bicep Curl on Exercise Ball',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Biceps Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Concentration Curl',
    base: 'Dumbbell Concentration Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing One Arm Concentration Curl',
    base: 'Dumbbell Concentration Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Decline One Arm Fly',
    base: 'Dumbbell Decline Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Fly on Exercise Ball',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Fly on Exercise Ball',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Front Raise V. 2',
    base: 'Dumbbell Front Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Alternate Front Raise',
    base: 'Dumbbell Front Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Front Raise',
    base: 'Dumbbell Front Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Seated Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Hammer Curl V. 2',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Hammer Curl on Exercise Ball',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Seated Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Standing Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Alternate Hammer Curl on Exercise Ball',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Curl V. 2',
    base: 'Dumbbell Incline Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Fly on Exercise Ball',
    base: 'Dumbbell Incline Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline One Arm Fly',
    base: 'Dumbbell Incline Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline One Arm Fly on Exercise Ball',
    base: 'Dumbbell Incline Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Kickbacks on Exercise Ball',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated One Arm Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Lateral Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Lateral Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Lateral Raise V. 2',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Over Bench One Arm Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Preacher Curl',
    base: 'Dumbbell Preacher Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Preacher Curl',
    base: 'Dumbbell Preacher Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Preacher Curl',
    base: 'Dumbbell Preacher Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Pullover on Exercise Ball',
    base: 'Dumbbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Pullover on Exercise Ball',
    base: 'Dumbbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Reverse Wrist Curl',
    base: 'Dumbbell Reverse Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Shoulder Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Shoulder Press V. 2',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Triceps Extension',
    base: 'Dumbbell Seated Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbells Seated Triceps Extension',
    base: 'Dumbbell Seated Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Alternate Overhead Press',
    base: 'Dumbbell Standing Overhead Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing One Arm Reverse Curl',
    base: 'Dumbbell Standing Reverse Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Upright Row',
    base: 'Dumbbell Upright Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Standing Chest Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Seated Crunch V. 2',
    base: 'Lever Seated Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Shoulder Press V. 2',
    base: 'Lever Shoulder Press',
    coefficient: 1.0,
  ),
];
