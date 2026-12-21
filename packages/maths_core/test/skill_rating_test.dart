import 'package:maths_core/maths_core.dart';
import 'package:test/test.dart';

void main() {
  test('correct answers raise the rating, wrong answers lower it', () {
    const start = SkillRating();
    expect(
      start.update(level: 2, correct: true, ms: 2000).rating,
      greaterThan(start.rating),
    );
    expect(
      start.update(level: 2, correct: false, ms: 2000).rating,
      lessThan(start.rating),
    );
  });

  test('a fast correct answer counts more than a slow one', () {
    const start = SkillRating();
    final fast = start.update(level: 2, correct: true, ms: 1000);
    final slow = start.update(level: 2, correct: true, ms: 20000);
    expect(fast.rating, greaterThan(slow.rating));
  });

  test('expected success falls as the level rises', () {
    const r = SkillRating();
    for (var level = 1; level < 5; level++) {
      expect(
        r.expectedSuccess(level),
        greaterThan(r.expectedSuccess(level + 1)),
      );
    }
  });

  test('pickLevel climbs as the child keeps answering right', () {
    var r = const SkillRating(rating: 900);
    final startLevel = r.pickLevel(minLevel: 1, maxLevel: 5);
    for (var i = 0; i < 40; i++) {
      final level = r.pickLevel(minLevel: 1, maxLevel: 5);
      r = r.update(level: level, correct: true, ms: 1500);
    }
    expect(r.pickLevel(minLevel: 1, maxLevel: 5), greaterThan(startLevel));
  });

  test('pickLevel never leaves the allowed range', () {
    expect(const SkillRating(rating: 0).pickLevel(minLevel: 1, maxLevel: 5), 1);
    expect(
      const SkillRating(rating: 5000).pickLevel(minLevel: 1, maxLevel: 5),
      5,
    );
  });
}
