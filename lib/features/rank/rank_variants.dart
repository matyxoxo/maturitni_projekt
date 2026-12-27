// Varianty hlavních cviků, které nemají vlastní tabulku Strength Level.
//
// Varianta se hodnotí podle tabulky hlavního cviku ([base]) a její prahy
// se vynásobí [coefficient]:
//   * 1,0 – stejný pohyb a stejné nářadí (sedě/stoje, alternující, na míči,
//     jednoruč s jednoručkou, Smith machine místo velké činky),
//   * 0,9 – EZ tyč místo rovné činky,
//   * 0,5 – jednoruční cvik na kladce podle obouručního (váha se dělí dvěma).
//
// Seznam vznikl automatickým hledáním podle názvu, vybavení a variace.
// Koeficienty u cviků bez vlastní tabulky jsou odhad. Cviky bez nakládání
// (gumy, protahování, vlastní váha) rank nemají.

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
    name: 'Dumbbell Incline One Arm Fly',
    base: 'Dumbbell Incline Fly',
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
  // ---- Další cviky (automaticky navržené podle názvu, vybavení a variace) ----
  RankVariant(
    name: 'Barbell Guillotine Bench Press',
    base: 'Barbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell One Arm Floor Press',
    base: 'Barbell Bench Press',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Barbell Pin Presses',
    base: 'Barbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Seated Behind Head Military Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Seated Bradford Rocky Press',
    base: 'Barbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Bradford Press',
    base: 'Barbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Bar Lying Bent Arms Pullover',
    base: 'Barbell Bent Arm Pullover',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Barbell Incline Row',
    base: 'Barbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell One Arm Bent Over Row',
    base: 'Barbell Bent Over Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Barbell Rear Delt Raise',
    base: 'Barbell Bent Over Row',
    coefficient: 0.4,
  ),
  RankVariant(
    name: 'Barbell Rear Delt Row',
    base: 'Barbell Bent Over Row',
    coefficient: 0.4,
  ),
  RankVariant(
    name: 'Cambered Bar Lying Row',
    base: 'Barbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Narrow Row',
    base: 'Barbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith One Arm Row',
    base: 'Barbell Bent Over Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Smith Rear Delt Row',
    base: 'Barbell Bent Over Row',
    coefficient: 0.4,
  ),
  RankVariant(
    name: 'Barbell Lying Close-grip Press',
    base: 'Barbell Close-grip Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Reverse Close-grip Bench Press',
    base: 'Barbell Close-grip Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Close Grip Military Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Ez Barbell Decline Close Grip Face Press',
    base: 'Barbell Close-grip Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Alternate Biceps Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Biceps Curl (with Arm Blaster)',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Drag Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Prone Incline Curl',
    base: 'Barbell Curl',
    coefficient: 0.85,
  ),
  RankVariant(
    name: 'Barbell Seated Close-grip Concentration Curl',
    base: 'Barbell Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Barbell Standing Close Grip Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Concentration Curl',
    base: 'Barbell Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Barbell Standing Wide Grip Biceps Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Wide-grip Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Olympic Barbell Hammer Curl',
    base: 'Barbell Curl',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Smith Machine Bicep Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Standing Back Wrist Curl',
    base: 'Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell One Arm Side Deadlift',
    base: 'Barbell Deadlift',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Deadlift',
    base: 'Barbell Deadlift',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Lever Deadlift',
    base: 'Barbell Deadlift',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Decline Wide-grip Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Reverse Grip Decline Bench Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Decline Reverse-grip Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Machine Decline Close Grip Bench Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Machine Reverse Decline Close Grip Bench Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Wide Grip Decline Bench Press',
    base: 'Barbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Front Raise Over Head',
    base: 'Barbell Front Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Forward Raise',
    base: 'Barbell Front Raise',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Front Raise',
    base: 'Barbell Front Raise',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Front Shoulder Raise',
    base: 'Barbell Front Raise',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Barbell Bench Front Squat',
    base: 'Barbell Front Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Clean-grip Front Squat',
    base: 'Barbell Front Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Front Chest Squat',
    base: 'Barbell Front Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Front Squat (clean Grip)',
    base: 'Barbell Front Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Bench Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell High Bar Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Low Bar Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Narrow Stance Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Speed Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Squat (on Knees)',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Wide Squat',
    base: 'Barbell Full Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Frankenstein Squat',
    base: 'Barbell Full Squat',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Barbell Lying Lifting (on Hip)',
    base: 'Barbell Glute Bridge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Hip Raise',
    base: 'Barbell Glute Bridge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Seated Good Morning',
    base: 'Barbell Good Morning',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Stiff Leg Good Morning',
    base: 'Barbell Good Morning',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Seated Good Morning',
    base: 'Barbell Good Morning',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Smith Bent Knee Good Morning',
    base: 'Barbell Good Morning',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Barbell Incline Reverse-grip Press',
    base: 'Barbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Reverse Grip Incline Bench Press',
    base: 'Barbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Incline Reverse-grip Press',
    base: 'Barbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Barbell Step-up', base: 'Barbell Lunge', coefficient: 1.0),
  RankVariant(
    name: 'Smith Sprint Lunge',
    base: 'Barbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Decline Close Grip to Skull Press',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Lying Back of the Head Tricep Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Lying Close-grip Triceps Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Lying Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Lying Triceps Extension Skull Crusher',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Reverse Grip Skullcrusher',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Bar Lying Close Grip Triceps Extension Behind Head',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Decline Triceps Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Incline Triceps Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Machine Incline Tricep Extension',
    base: 'Barbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Lying Preacher Curl',
    base: 'Barbell Preacher Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Close Grip Preacher Curl',
    base: 'Barbell Preacher Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Decline Bent Arm Pullover',
    base: 'Barbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Decline Pullover',
    base: 'Barbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Decline Wide-grip Pullover',
    base: 'Barbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Front Raise and Pullover',
    base: 'Barbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Pullover to Press',
    base: 'Barbell Pullover',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Lever Pullover',
    base: 'Barbell Pullover',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Reverse Preacher Curl',
    base: 'Barbell Reverse Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Barbell Standing Reverse Grip Curl',
    base: 'Barbell Reverse Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Barbell Reverse Grip Curl',
    base: 'Barbell Reverse Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Ez Barbell Reverse Grip Preacher Curl',
    base: 'Barbell Reverse Curl',
    coefficient: 0.85,
  ),
  RankVariant(
    name: 'Barbell Reverse Grip Incline Bench Row',
    base: 'Barbell Reverse Grip Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Revers Wrist Curl V. 2',
    base: 'Barbell Reverse Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Reverse Wrist Curl',
    base: 'Barbell Reverse Wrist Curl',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Ez Barbell Anti Gravity Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Incline Shoulder Raise',
    base: 'Barbell Shrug',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Barbell Lateral Lunge',
    base: 'Barbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell One Leg Squat',
    base: 'Barbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Side Split Squat',
    base: 'Barbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Floor Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Seated Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Barbell Standing Leg Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Rocking Leg Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Cable Standing One Leg Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Smith One Leg Floor Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Smith Reverse Calf Raises',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Seated One Leg Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Smith Standing Leg Calf Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Toe Raise',
    base: 'Barbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Seated Close Grip Behind Neck Triceps Extension',
    base: 'Barbell Standing Overhead Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Bar Standing French Press',
    base: 'Barbell Standing Overhead Triceps Extension',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Ez Barbell Seated Triceps Extension',
    base: 'Barbell Standing Overhead Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Olympic Barbell Triceps Extension',
    base: 'Barbell Standing Overhead Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Wide-grip Upright Row',
    base: 'Barbell Upright Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Wide Military Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Barbell Wide Reverse Grip Bench Press',
    base: 'Barbell Wide Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Wide Grip Bench Press',
    base: 'Barbell Wide Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Palms Down Wrist Curl Over A Bench',
    base: 'Barbell Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Palms Up Wrist Curl Over A Bench',
    base: 'Barbell Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Barbell Standing Back Wrist Curl',
    base: 'Barbell Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Back Wrist Curl',
    base: 'Barbell Wrist Curl',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Wrist Curl',
    base: 'Barbell Wrist Curl',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Finger Curls',
    base: 'Barbell Wrist Curl',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Barbell Full Zercher Squat',
    base: 'Barbell Zercher Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Front Pulldown',
    base: 'Cable Bar Lateral Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever One Arm Lateral Wide Pulldown',
    base: 'Cable Bar Lateral Pulldown',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever Reverse Grip Lateral Pulldown',
    base: 'Cable Bar Lateral Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Kneeling Rear Delt Row (with Rope) (male)',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable One Arm Lateral Bent-over',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Rear Delt Row (stirrups)',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rear Delt Row (with Rope)',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated Rear Lateral Raise',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Cross-over High Reverse Fly',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Rear Delt Row (with Rope)',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Supine Reverse Fly',
    base: 'Cable Cross-over Revers Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Close Grip Curl',
    base: 'Cable Curl',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Cable Drag Curl', base: 'Cable Curl', coefficient: 1.0),
  RankVariant(
    name: 'Cable Lying Close-grip Curl',
    base: 'Cable Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable One Arm Preacher Curl',
    base: 'Cable Curl',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable One Arm Reverse Preacher Curl',
    base: 'Cable Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Preacher Curl',
    base: 'Cable Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Pulldown Bicep Curl',
    base: 'Cable Curl',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Cable Reverse Curl', base: 'Cable Curl', coefficient: 0.8),
  RankVariant(
    name: 'Cable Reverse One Arm Curl',
    base: 'Cable Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Reverse Preacher Curl',
    base: 'Cable Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Squatting Curl',
    base: 'Cable Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Cable Standing Inner Curl',
    base: 'Cable Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Hammer Preacher Curl',
    base: 'Cable Hammer Curl (with Rope)',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Cable Rope One Arm Hammer Preacher Curl',
    base: 'Cable Hammer Curl (with Rope)',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Cable Standing Hip Extension',
    base: 'Cable Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Two Arm Tricep Kickback',
    base: 'Cable Pushdown',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Alternate Lateral Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Cross-over Lateral Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Lat Pulldown Full Range of Motion',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Lateral Pulldown (with Rope Attachment)',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Pulldown (pro Lat Bar)',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rear Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Pulldown (with Rope)',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Twisting Pull',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Wide Grip Rear Pulldown Behind Neck',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Reverse Grip Machine Lat Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Twin Handle Parallel Grip Lat Pulldown',
    base: 'Cable Lateral Pulldown with V-bar',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Concentration Curl',
    base: 'Cable One Arm Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Concentration Extension (on Knee)',
    base: 'Cable One Arm Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated One Arm Concentration Curl',
    base: 'Cable One Arm Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Alternate Triceps Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable High Pulley Overhead Tricep Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Incline Triceps Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Kneeling Triceps Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope High Pulley Overhead Tricep Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Incline Tricep Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Lying on Floor Tricep Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing One Arm Triceps Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Standing Reverse Grip One Arm Overhead Tricep Extension',
    base: 'Cable Overhead Triceps Extension (rope Attachment)',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable One Arm Tricep Pushdown',
    base: 'Cable Pushdown',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Rear Drive',
    base: 'Cable Pushdown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Reverse Grip Triceps Pushdown (sz-bar) (with Arm Blaster)',
    base: 'Cable Pushdown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Triceps Pushdown (v-bar)',
    base: 'Cable Pushdown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Triceps Pushdown (v-bar) (with Arm Blaster)',
    base: 'Cable Pushdown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Decline Seated Wide-grip Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Floor Seated Wide-grip Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable High Row (kneeling)',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Incline Bench Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Low Seated Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable One Arm Bent Over Row',
    base: 'Cable Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable One Arm Straight Back High Row (kneeling)',
    base: 'Cable Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Palm Rotational Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Reverse-grip Straight Back Seated High Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Crossover Seated Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Elevated Seated Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Extension Incline Bench Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Rope Seated Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated High Row (v-bar)',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated Wide-grip Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Squat Row (with Rope Attachment)',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Row (v-bar)',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Twist Row (v-bar)',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Straight Back Seated Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Thibaudeau Kayak Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Upper Row',
    base: 'Cable Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Judo Flip',
    base: 'Cable Standing Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Reverse Crunch',
    base: 'Cable Standing Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Seated Twist',
    base: 'Cable Standing Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Side Crunch',
    base: 'Cable Standing Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Crunch (with Rope Attachment)',
    base: 'Cable Standing Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Standing Lift',
    base: 'Cable Standing Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Tuck Reverse Crunch',
    base: 'Cable Standing Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Twist',
    base: 'Cable Standing Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Twist (up-down)',
    base: 'Cable Standing Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Cable Cross-over Variation',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Decline Fly',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Decline One Arm Press',
    base: 'Lever Chest Press',
    coefficient: 0.45,
  ),
  RankVariant(
    name: 'Cable Decline Press',
    base: 'Lever Chest Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Cable Incline Fly',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Low Fly',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Lying Fly',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Middle Fly',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable One Arm Decline Chest Fly',
    base: 'Cable Standing Fly',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Cable Standing Up Straight Crossovers',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Upper Chest Crossovers',
    base: 'Cable Standing Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Incline Pushdown',
    base: 'Cable Straight Arm Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Lying Extension Pullover (with Rope Attachment)',
    base: 'Cable Straight Arm Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Pushdown (straight Arm) V. 2',
    base: 'Cable Straight Arm Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Straight Arm Pulldown (with Rope)',
    base: 'Cable Straight Arm Pulldown',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Side Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Cuban Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying One Arm Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Neutral Grip Bench Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Reverse Grip Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Reverse Bench Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Scott Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Alternate Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Shoulder Press (parallel Grip)',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing One Arm Palm in Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Palms in Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Twisting Bench Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell W-press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Alternating Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Alternating Press on Floor',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Arnold Press',
    base: 'Dumbbell Arnold Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Bent Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Kettlebell Extended Range One Arm Press on Floor',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell One Arm Floor Press',
    base: 'Dumbbell Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell One Arm Military Press to the Side',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Kettlebell Seated Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Seated Two Arm Military Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Seesaw Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Two Arm Military Press',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Palm Rotational Bent Over Row',
    base: 'Dumbbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Reverse Grip Incline Bench One Arm Row',
    base: 'Dumbbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Reverse Grip Incline Bench Two Arm Row',
    base: 'Dumbbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Two Arm Row',
    base: 'Dumbbell Bent Over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Biceps Curl (with Arm Blaster)',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Biceps Curl (with Arm Blaster)',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Biceps Curl Reverse',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell High Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Supine Biceps Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Supine Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Wide Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Prone Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Standing Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Biceps Curl to Shoulder Press',
    base: 'Dumbbell Biceps Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Dumbbell Seated Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Inner Biceps Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Waiter Biceps Curl',
    base: 'Dumbbell Biceps Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Decline Chest Press',
    base: 'Dumbbell Decline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Decline Twist Fly',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Breeding',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Twisted Flyes',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Bench Fly',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Hyght Dumbbell Fly',
    base: 'Dumbbell Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Front Raise Above Head',
    base: 'Dumbbell Front Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Front Squat',
    base: 'Dumbbell Goblet Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Goblet Squat',
    base: 'Dumbbell Goblet Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Alternate Hammer Preacher Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Dumbbell Cross Body Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Hammer Preacher Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Prone Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Prone Incline Hammer Curl',
    base: 'Dumbbell Hammer Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Alternate Hammer Curl and Press',
    base: 'Dumbbell Hammer Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Dumbbell Incline Alternate Press',
    base: 'Dumbbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline One Arm Press',
    base: 'Dumbbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Palm-in Press',
    base: 'Dumbbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Incline Chest Press',
    base: 'Dumbbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Palms in Incline Bench Press',
    base: 'Dumbbell Incline Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Biceps Curl',
    base: 'Dumbbell Incline Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Inner Biceps Curl',
    base: 'Dumbbell Incline Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Prone Incline Curl',
    base: 'Dumbbell Incline Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing One Arm Curl (over Incline Bench)',
    base: 'Dumbbell Incline Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Bent Over Alternate Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Alternating Tricep Kickback',
    base: 'Dumbbell Kickback',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Full Can Lateral Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline One Arm Lateral Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline T-raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lateral to Front Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Lateral Raise with Support',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Bent Arm Lateral Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Side Lying One Hand Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Alternate Raise',
    base: 'Dumbbell Lateral Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Around World',
    base: 'Dumbbell Lateral Raise',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Dumbbell Contralateral Forward Lunge',
    base: 'Dumbbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Lunge',
    base: 'Dumbbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Step-up',
    base: 'Dumbbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Step-up Lunge',
    base: 'Dumbbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Lunge Pass Through',
    base: 'Dumbbell Lunge',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Decline Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Two Arm Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Alternate Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Elbow Press',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Extension (across Face)',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying One Arm Pronated Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying One Arm Supinated Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Single Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Pronate-grip Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Bench Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Bent Over Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Bent Over One Arm Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Bent Over Two Arm Triceps Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing One Arm Extension',
    base: 'Dumbbell Lying Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Alternating Renegade Row',
    base: 'Dumbbell One Arm Bent-over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Alternating Row',
    base: 'Dumbbell One Arm Bent-over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell One Arm Row',
    base: 'Dumbbell One Arm Bent-over Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Finger Curls',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Seated Neutral Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Over Bench Neutral Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Over Bench One Arm Neutral Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Neutral Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Palms Up Wrist Curl',
    base: 'Dumbbell Over Bench Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Around Pullover',
    base: 'Dumbbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Straight Arm Pullover',
    base: 'Dumbbell Pullover',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Double Push Press',
    base: 'Dumbbell Push Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Kettlebell One Arm Push Press',
    base: 'Dumbbell Push Press',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Dumbbell Incline Rear Lateral Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying One Arm Deltoid Rear',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying One Arm Rear Lateral Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Rear Delt Row',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Rear Lateral Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying on Floor Rear Delt Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Reverse Fly (with Support)',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Delt Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Delt Row_shoulder',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Fly',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Lateral Raise',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rear Lateral Raise (support Head)',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Rotation Reverse Fly',
    base: 'Dumbbell Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Over Bench One Arm Reverse Wrist Curl',
    base: 'Dumbbell Reverse Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Over Bench Revers Wrist Curl',
    base: 'Dumbbell Reverse Wrist Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Stiff Leg Deadlift',
    base: 'Dumbbell Romanian Deadlift',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Straight Leg Deadlift',
    base: 'Dumbbell Romanian Deadlift',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Alternate Shoulder',
    base: 'Dumbbell Seated Shoulder Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Reverse Grip One Arm Overhead Tricep Extension',
    base: 'Dumbbell Seated Triceps Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Decline Shrug',
    base: 'Dumbbell Shrug',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Shoulder Raise',
    base: 'Dumbbell Shrug',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Dumbbell Incline Shrug',
    base: 'Dumbbell Shrug',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Side Bend',
    base: 'Dumbbell Side Bend',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Advanced Windmill',
    base: 'Dumbbell Side Bend',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Kettlebell Double Windmill',
    base: 'Dumbbell Side Bend',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Kettlebell Windmill',
    base: 'Dumbbell Side Bend',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Dumbbell Single Leg Deadlift with Stepbox Support',
    base: 'Dumbbell Single Leg Deadlift',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Single Leg Squat',
    base: 'Dumbbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Step-up Split Squat',
    base: 'Dumbbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Kettlebell Pistol Squat',
    base: 'Dumbbell Single Leg Split Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Bench Squat',
    base: 'Dumbbell Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Plyo Squat',
    base: 'Dumbbell Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Supported Squat',
    base: 'Dumbbell Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated Calf Raise',
    base: 'Dumbbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated One Leg Calf Raise',
    base: 'Dumbbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated One Leg Calf Raise - Hammer Grip',
    base: 'Dumbbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Seated One Leg Calf Raise - Palm Up',
    base: 'Dumbbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Single Leg Calf Raise',
    base: 'Dumbbell Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Reverse Preacher Curl',
    base: 'Dumbbell Standing Reverse Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Reverse Spider Curl',
    base: 'Dumbbell Standing Reverse Curl',
    coefficient: 0.85,
  ),
  RankVariant(
    name: 'Dumbbell Reverse Preacher Curl',
    base: 'Dumbbell Standing Reverse Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Dumbbell Reverse Spider Curl',
    base: 'Dumbbell Standing Reverse Curl',
    coefficient: 0.85,
  ),
  RankVariant(
    name: 'Dumbbell Decline Hammer Press',
    base: 'Dumbbell Tate Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Decline One Arm Hammer Press',
    base: 'Dumbbell Tate Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline Hammer Press',
    base: 'Dumbbell Tate Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Incline One Arm Hammer Press',
    base: 'Dumbbell Tate Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Lying Hammer Press',
    base: 'Dumbbell Tate Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell One Arm Zottman Preacher Curl',
    base: 'Dumbbell Zottman Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Standing Zottman Preacher Curl',
    base: 'Dumbbell Zottman Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Dumbbell Zottman Preacher Curl',
    base: 'Dumbbell Zottman Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez Bar Seated Close Grip Concentration Curl',
    base: 'Ez Barbell Curl',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Ez Barbell Close-grip Curl',
    base: 'Ez Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Ez-barbell Standing Wide Grip Biceps Curl',
    base: 'Ez Barbell Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Reverse Hyperextension',
    base: 'Lever Back Extension',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Hammer Grip Preacher Curl',
    base: 'Lever Bicep Curl',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Lever Preacher Curl',
    base: 'Lever Bicep Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Reverse Grip Preacher Curl',
    base: 'Lever Bicep Curl',
    coefficient: 0.9,
  ),
  RankVariant(
    name: 'Cable Alternate Shoulder Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Bench Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Incline Bench Press',
    base: 'Lever Chest Press',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Cable One Arm Incline Press',
    base: 'Lever Chest Press',
    coefficient: 0.95,
  ),
  RankVariant(
    name: 'Cable Seated Chest Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Shoulder Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Decline Chest Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Incline Chest Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Military Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever One Arm Shoulder Press',
    base: 'Lever Chest Press',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Machine Inner Chest Press',
    base: 'Lever Chest Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Alternate Leg Press',
    base: 'Lever Horizontal One Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Kneeling Leg Curl',
    base: 'Lever Lying Leg Curl',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Lying Two-one Leg Curl',
    base: 'Lever Lying Leg Curl',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever Seated Calf Press',
    base: 'Lever Seated Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Seated Squat Calf Raise on Leg Press Machine',
    base: 'Lever Seated Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Kneeling Twist',
    base: 'Lever Seated Crunch',
    coefficient: 0.7,
  ),
  RankVariant(
    name: 'Lever Seated Crunch (chest Pad)',
    base: 'Lever Seated Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Seated Leg Raise Crunch',
    base: 'Lever Seated Crunch',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Overhand Triceps Dip',
    base: 'Lever Seated Dip',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Cable Hip Adduction',
    base: 'Lever Seated Hip Adduction',
    coefficient: 0.8,
  ),
  RankVariant(
    name: 'Lever Seated Reverse Fly (parallel Grip)',
    base: 'Lever Seated Reverse Fly',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Alternating Narrow Grip Seated Row',
    base: 'Lever Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever Bent Over Row',
    base: 'Lever Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Bent-over Row with V-bar',
    base: 'Lever Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever High Row',
    base: 'Lever Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Narrow Grip Seated Row',
    base: 'Lever Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever One Arm Bent Over Row',
    base: 'Lever Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever One Arm Lateral High Row',
    base: 'Lever Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever Reverse Grip Vertical Row',
    base: 'Lever Seated Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Unilateral Row',
    base: 'Lever Seated Row',
    coefficient: 0.5,
  ),
  RankVariant(
    name: 'Lever Gripless Shrug',
    base: 'Lever Shrug',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Hack Calf Raise',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Hack One Leg Calf Raise',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Calf Press',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Donkey Calf Raise',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Rotary Calf',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Single Leg Calf Raise (on A Dumbbell)',
    base: 'Lever Standing Calf Raise',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever Reverse T-bar Row',
    base: 'Lever T Bar Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Lever T-bar Reverse Grip Row',
    base: 'Lever T Bar Row',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled 45 Degrees One Leg Press',
    base: 'Sled 45° Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled 45в° Leg Wide Press',
    base: 'Sled 45° Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Leg Press',
    base: 'Sled 45° Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled 45в° Calf Press',
    base: 'Sled Calf Press on Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled Forward Angled Calf Raise',
    base: 'Sled Calf Press on Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled Lying Calf Press',
    base: 'Sled Calf Press on Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled One Leg Calf Press on Leg Press',
    base: 'Sled Calf Press on Leg Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled Closer Hack Squat',
    base: 'Sled Hack Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Sled Lying Squat',
    base: 'Sled Hack Squat',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Behind Neck Press',
    base: 'Smith Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Reverse-grip Press',
    base: 'Smith Bench Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Seated Shoulder Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Shoulder Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Standing Behind Head Military Press',
    base: 'Standing Behind Neck Press',
    coefficient: 1.0,
  ),
  RankVariant(
    name: 'Smith Standing Military Press',
    base: 'Barbell Seated Overhead Press',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Smith Back Shrug', base: 'Smith Shrug', coefficient: 1.0),
  RankVariant(
    name: 'Smith Incline Shoulder Raises',
    base: 'Smith Shrug',
    coefficient: 0.7,
  ),
  RankVariant(name: 'Smith Chair Squat', base: 'Smith Squat', coefficient: 1.0),
  RankVariant(
    name: 'Smith Low Bar Squat',
    base: 'Smith Squat',
    coefficient: 1.0,
  ),
  RankVariant(name: 'Smith Sumo Squat', base: 'Smith Squat', coefficient: 1.0),
];
