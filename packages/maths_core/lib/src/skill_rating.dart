import 'dart:math';

/// Elo-style rating of one child on one skill.
///
/// Problems also carry a rating (by level). The child's rating goes up after a
/// correct, fast answer and down after a wrong one. The adaptive engine picks
/// the level where the child is expected to be right about [targetSuccess] of
/// the time.
class SkillRating {
  const SkillRating({this.rating = 1000, this.attempts = 0});

  final double rating;
  final int attempts;

  static const double targetSuccess = 0.8;

  /// Rating of a problem at each level. Level 1 is easiest.
  static double levelRating(int level) => 760 + (level - 1) * 80;

  /// Probability that a child with this rating answers a [level] problem right.
  double expectedSuccess(int level) =>
      1 / (1 + pow(10, (levelRating(level) - rating) / 400));

  /// Returns the updated rating after one answer.
  ///
  /// A correct answer faster than [fastMs] counts a little more, so a child who
  /// answers instantly moves up sooner.
  SkillRating update({
    required int level,
    required bool correct,
    required int ms,
    int fastMs = 5000,
  }) {
    // Larger steps while the rating is still uncertain.
    final k = attempts < 20 ? 64.0 : 32.0;
    final double score = correct ? (ms <= fastMs ? 1.0 : 0.85) : 0.0;
    final next = rating + k * (score - expectedSuccess(level));
    return SkillRating(rating: next, attempts: attempts + 1);
  }

  /// The hardest level in [minLevel]..[maxLevel] the child should still get
  /// right about [targetSuccess] of the time.
  int pickLevel({required int minLevel, required int maxLevel}) {
    var best = minLevel;
    for (var level = minLevel; level <= maxLevel; level++) {
      if (expectedSuccess(level) >= targetSuccess) best = level;
    }
    return best;
  }
}
