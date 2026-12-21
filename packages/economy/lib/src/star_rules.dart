/// How many yellow stars an answer and a planet run are worth.
///
/// The numbers are constructor parameters so they can be tuned from content
/// files without code changes.
class StarRules {
  const StarRules({
    this.fastMs = 5000,
    this.okMs = 12000,
    this.fullRunBonus = 5,
  });

  /// Answers at or under this time earn 3 stars on the first try.
  final int fastMs;

  /// Answers at or under this time earn 2 stars on the first try.
  final int okMs;

  /// Extra stars for answering every problem of a planet run on the first try.
  final int fullRunBonus;

  /// 1 to 3 stars for a correct answer, 0 for a wrong one.
  ///
  /// A correct answer after a wrong try always earns 1 star, so a child who
  /// keeps going is still rewarded.
  int starsForAnswer({
    required bool correct,
    required bool firstTry,
    required int ms,
  }) {
    if (!correct) return 0;
    if (!firstTry) return 1;
    if (ms <= fastMs) return 3;
    if (ms <= okMs) return 2;
    return 1;
  }

  /// Bonus for a full planet run: [fullRunBonus] when every answer was right
  /// on the first try, otherwise 0.
  int planetBonus({required int problems, required int firstTryCorrect}) =>
      problems > 0 && firstTryCorrect == problems ? fullRunBonus : 0;
}
