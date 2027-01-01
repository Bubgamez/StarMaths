import 'package:maths_core/maths_core.dart';
import 'package:test/test.dart';

(AdaptiveDial, List<DialChange>) play(AdaptiveDial d, List<bool> answers) {
  final changes = <DialChange>[];
  for (final a in answers) {
    final (next, c) = d.record(firstTryRight: a);
    d = next;
    changes.add(c);
  }
  return (d, changes);
}

void main() {
  group('AdaptiveDial', () {
    test('5 right in a row steps up at once', () {
      final (d, changes) = play(const AdaptiveDial(), List.filled(5, true));
      expect(d.value, 1);
      expect(changes.last, DialChange.hotStreak);
    });

    test('every further 5 in a row steps up again, up to 6', () {
      final (d, _) = play(const AdaptiveDial(), List.filled(60, true));
      expect(d.value, AdaptiveDial.max);
    });

    test('a wrong answer breaks the streak', () {
      // 7 answers: too few for the slow rule, and no 5 in a row.
      final (d, _) = play(const AdaptiveDial(), [
        true, true, true, true, false, true, true, //
      ]);
      expect(d.value, 0);
      expect(d.streak, 2);
    });

    test('the slow rule steps down at 50% or less after 8 answers', () {
      final (d, changes) = play(const AdaptiveDial(), [
        for (var i = 0; i < 8; i++) i.isEven,
      ]);
      expect(d.value, -1);
      expect(changes.last, DialChange.down);
    });

    test('the slow rule waits 8 answers between changes', () {
      final (d, _) = play(const AdaptiveDial(), List.filled(12, false));
      expect(d.value, -1);
      final (d2, _) = play(d, List.filled(4, false));
      expect(d2.value, -2);
    });

    test('never goes below -2', () {
      final (d, _) = play(const AdaptiveDial(), List.filled(80, false));
      expect(d.value, AdaptiveDial.min);
    });

    test('effective adds the level choice and clamps', () {
      expect(const AdaptiveDial(value: 5).effective(2), 6);
      expect(const AdaptiveDial(value: -1).effective(-2), -2);
      expect(const AdaptiveDial(value: 1).effective(0), 1);
    });
  });

  group('SkillSteps', () {
    test('starts on step 0', () {
      expect(const SkillSteps().current, 0);
      expect(const SkillSteps().independent, -1);
    });

    test('moves on after 5 answers at 80% or better', () {
      var s = const SkillSteps();
      for (final a in [true, true, false, true, true]) {
        s = s.record(0, firstTryRight: a);
      }
      expect(s.isMastered(0), isTrue);
      expect(s.current, 1);
      expect(s.independent, 0);
    });

    test('stays while accuracy is low', () {
      var s = const SkillSteps();
      for (var i = 0; i < 10; i++) {
        s = s.record(0, firstTryRight: i.isEven);
      }
      expect(s.current, 0);
    });
  });

  group('MissionSupport', () {
    test('eases after 3 wrong in a row and restores after 2 right', () {
      var m = const MissionSupport();
      for (var i = 0; i < 3; i++) {
        m = m.record(firstTryRight: false);
      }
      expect(m.stepFor(3), 2);
      m = m.record(firstTryRight: true);
      expect(m.stepFor(3), 2);
      m = m.record(firstTryRight: true);
      expect(m.stepFor(3), 3);
    });

    test('never goes below step 0', () {
      const m = MissionSupport(ease: 1);
      expect(m.stepFor(0), 0);
    });
  });

  test('levels pay 1, 2 and 3 stars', () {
    expect(Difficulty.values.map((d) => d.starsPerRight), [1, 2, 3]);
    expect(Difficulty.values.map((d) => d.label), ['Lätt', 'Medel', 'Svår']);
  });
}
