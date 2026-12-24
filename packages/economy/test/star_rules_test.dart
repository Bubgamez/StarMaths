import 'package:economy/economy.dart';
import 'package:test/test.dart';

void main() {
  const rules = StarRules();

  test('a right first answer pays the level stars', () {
    for (final n in [1, 2, 3]) {
      expect(rules.starsForAnswer(rightFirstTry: true, starsPerRight: n), n);
    }
  });

  test('a wrong first answer pays nothing', () {
    expect(rules.starsForAnswer(rightFirstTry: false, starsPerRight: 3), 0);
  });

  test('rejects a negative level', () {
    expect(
      () => rules.starsForAnswer(rightFirstTry: true, starsPerRight: -1),
      throwsArgumentError,
    );
  });
}
