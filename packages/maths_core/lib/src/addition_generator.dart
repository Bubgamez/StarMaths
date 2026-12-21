import 'dart:math';

import 'problem.dart';

/// Generates addition problems for the Addition planet.
///
/// Levels follow the web prototype:
/// 1. sums up to 10
/// 2. sums up to 20
/// 3. two-digit numbers, no carrying
/// 4. two-digit numbers with carrying
/// 5. three-digit numbers
class AdditionGenerator {
  static const int minLevel = 1;
  static const int maxLevel = 5;

  /// Skill ids per level, used for ratings and analytics.
  static const Map<int, String> skillIds = {
    1: 'add.within10',
    2: 'add.within20',
    3: 'add.2digit.nocarry',
    4: 'add.2digit.carry',
    5: 'add.3digit',
  };

  /// Returns the same problem every time for the same [level] and [seed].
  Problem generate({required int level, required int seed}) {
    if (level < minLevel || level > maxLevel) {
      throw RangeError.range(level, minLevel, maxLevel, 'level');
    }
    final rng = Random(seed);
    final (a, b) = switch (level) {
      1 => _withinSum(rng, 10),
      2 => _withinSum(rng, 20, minSum: 11),
      3 => _twoDigitNoCarry(rng),
      4 => _twoDigitCarry(rng),
      _ => (_between(rng, 100, 899), _between(rng, 100, 899)),
    };
    return Problem(
      skillId: skillIds[level]!,
      level: level,
      seed: seed,
      a: a,
      b: b,
      operation: Operation.add,
    );
  }

  /// Draws a session of [count] problems at [level], derived from [sessionSeed].
  List<Problem> session({
    required int level,
    required int sessionSeed,
    int count = 10,
  }) {
    final seeds = Random(sessionSeed);
    return List.generate(
      count,
      (_) => generate(level: level, seed: seeds.nextInt(1 << 31)),
    );
  }

  (int, int) _withinSum(Random rng, int maxSum, {int minSum = 2}) {
    final sum = _between(rng, minSum, maxSum);
    final a = _between(rng, 1, sum - 1);
    return (a, sum - a);
  }

  (int, int) _twoDigitNoCarry(Random rng) {
    final tensA = _between(rng, 1, 8);
    final tensB = _between(rng, 1, 9 - tensA);
    final onesA = _between(rng, 0, 9);
    final onesB = _between(rng, 0, 9 - onesA);
    return (tensA * 10 + onesA, tensB * 10 + onesB);
  }

  (int, int) _twoDigitCarry(Random rng) {
    final tensA = _between(rng, 1, 7);
    final tensB = _between(rng, 1, 8 - tensA);
    final onesA = _between(rng, 1, 9);
    final onesB = _between(rng, 10 - onesA, 9);
    return (tensA * 10 + onesA, tensB * 10 + onesB);
  }

  int _between(Random rng, int min, int max) =>
      min + rng.nextInt(max - min + 1);
}
