enum ExerciseGoal {
  core,
  endurance,
  hypertrophy,
  mobility,
  power,
  rehabilitation,
  strength;

  String get label => switch (this) {
    ExerciseGoal.core => 'میان‌تنه',
    ExerciseGoal.endurance => 'استقامت',
    ExerciseGoal.hypertrophy => 'هایپرتروفی',
    ExerciseGoal.mobility => 'تحرک‌پذیری',
    ExerciseGoal.power => 'توان',
    ExerciseGoal.rehabilitation => 'توان‌بخشی',
    ExerciseGoal.strength => 'قدرت',
  };
}
