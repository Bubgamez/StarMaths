/// The four topics of the free planets.
enum Topic { add, subtract, multiply, divide }

/// One multiple-choice maths problem shown to a child.
///
/// [topic], [step], [dial] and [seed] fully determine the problem, so a
/// reported bug can be reproduced by generating it again with the same values.
class Problem {
  const Problem({
    required this.topic,
    required this.step,
    required this.dial,
    required this.seed,
    required this.prompt,
    required this.answer,
    required this.options,
    required this.hint,
    required this.operands,
    this.story,
  });

  final Topic topic;

  /// Skill step 0..4 on the planet (4 is word problems).
  final int step;

  /// The adaptive dial (-2..6) the problem was made with.
  final int dial;
  final int seed;

  /// The sum as shown, for example `47 + 38` or `7 + ? = 10`.
  final String prompt;
  final int answer;

  /// Four answer buttons, one of them [answer], in shuffled order.
  final List<int> options;

  /// Orbi's hint, in Swedish.
  final String hint;

  /// The numbers in [prompt], for tests and visual aids.
  final List<int> operands;

  /// A word problem that wraps [prompt], in Swedish, or null.
  final String? story;

  bool isCorrect(int given) => given == answer;

  @override
  String toString() =>
      '$prompt = $answer (${topic.name}, step $step, dial $dial, seed $seed)';
}
