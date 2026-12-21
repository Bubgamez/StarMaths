/// The operation a problem asks the child to perform.
enum Operation {
  add('+'),
  subtract('-'),
  multiply('×'),
  divide('÷');

  const Operation(this.symbol);

  final String symbol;
}

/// A single maths problem shown to a child.
///
/// The [seed] and [level] fully determine the problem, so a reported bug can
/// be reproduced by regenerating with the same values.
class Problem {
  const Problem({
    required this.skillId,
    required this.level,
    required this.seed,
    required this.a,
    required this.b,
    required this.operation,
  });

  final String skillId;
  final int level;
  final int seed;
  final int a;
  final int b;
  final Operation operation;

  int get answer => switch (operation) {
    Operation.add => a + b,
    Operation.subtract => a - b,
    Operation.multiply => a * b,
    Operation.divide => a ~/ b,
  };

  bool isCorrect(int given) => given == answer;

  String get prompt => '$a ${operation.symbol} $b';

  @override
  String toString() => '$prompt = $answer ($skillId, level $level, seed $seed)';
}
