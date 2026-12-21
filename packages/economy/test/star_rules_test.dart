import 'package:economy/economy.dart';
import 'package:test/test.dart';

void main() {
  const rules = StarRules();

  test('wrong answers earn nothing', () {
    expect(rules.starsForAnswer(correct: false, firstTry: true, ms: 100), 0);
  });

  test('first-try answers earn 1 to 3 stars by speed', () {
    expect(rules.starsForAnswer(correct: true, firstTry: true, ms: 3000), 3);
    expect(rules.starsForAnswer(correct: true, firstTry: true, ms: 8000), 2);
    expect(rules.starsForAnswer(correct: true, firstTry: true, ms: 30000), 1);
  });

  test('a correct answer after a wrong try earns 1 star', () {
    expect(rules.starsForAnswer(correct: true, firstTry: false, ms: 1000), 1);
  });

  test('planet bonus only for a perfect run', () {
    expect(rules.planetBonus(problems: 10, firstTryCorrect: 10), 5);
    expect(rules.planetBonus(problems: 10, firstTryCorrect: 9), 0);
    expect(rules.planetBonus(problems: 0, firstTryCorrect: 0), 0);
  });
}
