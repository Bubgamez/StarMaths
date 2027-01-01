/// How the dial moved after an answer.
enum DialChange { none, up, down, hotStreak }

/// Keeps one planet in the child's zone of proximal development.
///
/// The dial goes from [min] to [max] and changes slowly over time: it looks at
/// the last [window] first tries, and only after [minAnswersBetween] answers
/// since the last change it steps up one notch at [upAt] or more right, or down
/// one notch at [downAt] or less.
///
/// A hot streak is the exception: every [streakLength] right first tries in a
/// row step the dial up at once, up to [max]. The slow rule alone stops at
/// [slowMax].
class AdaptiveDial {
  const AdaptiveDial({
    this.value = 0,
    this.recent = const [],
    this.sinceChange = 0,
    this.streak = 0,
  });

  static const int min = -2;
  static const int slowMax = 4;
  static const int max = 6;
  static const int window = 10;
  static const int minAnswersBetween = 8;
  static const double upAt = 0.85;
  static const double downAt = 0.5;
  static const int streakLength = 5;

  final int value;

  /// Last first tries, oldest first: true when right.
  final List<bool> recent;
  final int sinceChange;

  /// Right first tries in a row.
  final int streak;

  /// The dial to generate with once the child's level choice is added.
  int effective(int levelOffset) => (value + levelOffset).clamp(min, max);

  /// Records one first try and returns the new dial and what changed.
  (AdaptiveDial, DialChange) record({required bool firstTryRight}) {
    final recent = [...this.recent, firstTryRight];
    if (recent.length > window) recent.removeAt(0);
    final streak = firstTryRight ? this.streak + 1 : 0;
    var since = sinceChange + 1;
    var value = this.value;
    var change = DialChange.none;

    if (firstTryRight && streak % streakLength == 0 && value < max) {
      value++;
      change = DialChange.hotStreak;
      since = 0;
    } else if (recent.length >= minAnswersBetween &&
        since >= minAnswersBetween) {
      final right = recent.where((r) => r).length / recent.length;
      if (right >= upAt && value < slowMax) {
        value++;
        change = DialChange.up;
      } else if (right <= downAt && value > min) {
        value--;
        change = DialChange.down;
      }
      if (change != DialChange.none) since = 0;
    }

    return (
      AdaptiveDial(
        value: value,
        recent: List.unmodifiable(recent),
        sinceChange: since,
        streak: streak,
      ),
      change,
    );
  }
}
