/// How many gold stars an answer is worth.
///
/// David's rules: a right answer on the first try pays the planet level's
/// stars (Lätt 1, Medel 2, Svår 3); a first answer that was wrong pays 0, even
/// when the child gets it right afterwards. Speed never matters.
class StarRules {
  const StarRules();

  int starsForAnswer({
    required bool rightFirstTry,
    required int starsPerRight,
  }) {
    if (starsPerRight < 0) {
      throw ArgumentError.value(starsPerRight, 'starsPerRight');
    }
    return rightFirstTry ? starsPerRight : 0;
  }
}
