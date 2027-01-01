/// Progress on the five skill steps of one planet.
///
/// A step counts as mastered when the child has answered it at least
/// [minAnswers] times and got at least [masteredAt] of the last [window] right
/// on the first try. Missions practise the first step that is not mastered.
class SkillSteps {
  const SkillSteps([this.history = const [[], [], [], [], []]]);

  static const int count = 5;
  static const int window = 10;
  static const int minAnswers = 5;
  static const double masteredAt = 0.8;

  /// Per step, the last first tries, oldest first.
  final List<List<bool>> history;

  bool isMastered(int step) {
    final h = history[step];
    return h.length >= minAnswers &&
        h.where((r) => r).length / h.length >= masteredAt;
  }

  /// The step a mission should practise now.
  int get current {
    for (var s = 0; s < count; s++) {
      if (!isMastered(s)) return s;
    }
    return count - 1;
  }

  /// The highest step the child can already do alone, or -1.
  int get independent =>
      current == count - 1 && isMastered(count - 1) ? count - 1 : current - 1;

  SkillSteps record(int step, {required bool firstTryRight}) {
    final next = [for (final h in history) List<bool>.of(h)];
    next[step].add(firstTryRight);
    if (next[step].length > window) next[step].removeAt(0);
    return SkillSteps(List.unmodifiable(next.map(List<bool>.unmodifiable)));
  }
}
