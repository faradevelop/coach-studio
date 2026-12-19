enum Mechanic {
  compound,
  isolation;

  String get label => switch (this) {
    Mechanic.compound => 'ترکیبی',
    Mechanic.isolation => 'ایزوله',
  };
}
