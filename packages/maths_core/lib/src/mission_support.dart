/// In-mission support: after [wrongToEase] wrong first tries in a row the
/// mission drops one step easier, and after [rightToRestore] right first tries
/// in a row it goes back up.
class MissionSupport {
  const MissionSupport({this.ease = 0, this.wrongRun = 0, this.rightRun = 0});

  static const int wrongToEase = 3;
  static const int rightToRestore = 2;

  /// How many steps easier than planned the mission is now (0 or 1).
  final int ease;
  final int wrongRun;
  final int rightRun;

  int stepFor(int planned) => (planned - ease).clamp(0, planned);

  MissionSupport record({required bool firstTryRight}) {
    if (firstTryRight) {
      final right = rightRun + 1;
      if (ease > 0 && right >= rightToRestore) return const MissionSupport();
      return MissionSupport(ease: ease, rightRun: right);
    }
    final wrong = wrongRun + 1;
    if (wrong >= wrongToEase) return const MissionSupport(ease: 1);
    return MissionSupport(ease: ease, wrongRun: wrong);
  }
}
