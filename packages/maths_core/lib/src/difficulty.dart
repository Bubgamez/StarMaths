/// The level a child picks when landing on a planet.
///
/// The level moves the adaptive dial and decides how many stars each right
/// first answer pays. The child can change it at any time on the planet.
enum Difficulty {
  latt('Lätt', starsPerRight: 1, dialOffset: -2),
  medel('Medel', starsPerRight: 2, dialOffset: 0),
  svar('Svår', starsPerRight: 3, dialOffset: 2);

  const Difficulty(
    this.label, {
    required this.starsPerRight,
    required this.dialOffset,
  });

  /// Swedish name shown on the button.
  final String label;
  final int starsPerRight;
  final int dialOffset;

  String get description => switch (this) {
    Difficulty.latt => 'Snälla tal. 1 stjärna för varje rätt svar.',
    Difficulty.medel => 'Lagom kluriga tal. 2 stjärnor för varje rätt svar.',
    Difficulty.svar => 'Svåra tal. 3 stjärnor för varje rätt svar.',
  };
}
