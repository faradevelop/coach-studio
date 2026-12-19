enum ExerciseCategory {
  cardio,
  olympic,
  plyometrics,
  strength,
  stretching,
  strongman;

  String get label => switch (this) {
    ExerciseCategory.cardio => 'هوازی',
    ExerciseCategory.olympic => 'المپیکی',
    ExerciseCategory.plyometrics => 'پلایومتریک',
    ExerciseCategory.strength => 'قدرتی',
    ExerciseCategory.stretching => 'کششی',
    ExerciseCategory.strongman => 'استرانگ‌من',
  };
}
