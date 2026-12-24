import 'dart:math';

import 'package:maths_core/maths_core.dart';
import 'package:test/test.dart';

void main() {
  const gen = TopicGenerator();
  const seeds = 1500;

  List<Problem> all(Topic t, int step, int dial) => [
    for (var s = 0; s < seeds; s++)
      gen.generate(topic: t, step: step, dial: dial, seed: s),
  ];

  test('same arguments give the same problem', () {
    final a = gen.generate(topic: Topic.add, step: 3, dial: 1, seed: 9);
    final b = gen.generate(topic: Topic.add, step: 3, dial: 1, seed: 9);
    expect(a.prompt, b.prompt);
    expect(a.options, b.options);
  });

  test('rejects steps outside 0..4', () {
    expect(
      () => gen.generate(topic: Topic.add, step: 5, dial: 0, seed: 1),
      throwsRangeError,
    );
  });

  test('every problem has 4 distinct options including the answer', () {
    for (final t in Topic.values) {
      for (var step = 0; step < 5; step++) {
        for (final dial in [-2, 0, 3, 6]) {
          for (final p in all(t, step, dial).take(200)) {
            expect(p.options.toSet().length, 4, reason: '$p');
            expect(p.options, contains(p.answer), reason: '$p');
            expect(p.hint, isNotEmpty);
          }
        }
      }
    }
  });

  test('answers and options are never negative', () {
    for (final t in Topic.values) {
      for (var step = 0; step < 5; step++) {
        for (final dial in [-2, 0, 6]) {
          for (final p in all(t, step, dial)) {
            expect(p.answer, greaterThanOrEqualTo(0), reason: '$p');
            expect(p.options.every((o) => o >= 0), isTrue, reason: '$p');
          }
        }
      }
    }
  });

  group('addition', () {
    test('step 0 asks for the number that makes 10', () {
      for (final p in all(Topic.add, 0, 0)) {
        expect(p.prompt, endsWith('+ ? = 10'));
        expect(p.operands.first + p.answer, 10);
      }
    });

    test('step 2 never carries at dial 0', () {
      for (final p in all(Topic.add, 2, 0)) {
        expect(p.operands[0] % 10 + p.operands[1] % 10, lessThan(10));
      }
    });

    test('step 3 always carries', () {
      for (final p in all(Topic.add, 3, 0)) {
        expect(
          p.operands[0] % 10 + p.operands[1] % 10,
          greaterThanOrEqualTo(10),
        );
      }
    });

    test('step 4 is a word problem', () {
      expect(all(Topic.add, 4, 0).every((p) => p.story != null), isTrue);
    });

    test('a high dial makes bigger numbers', () {
      final low = all(Topic.add, 3, 0).map((p) => p.answer).reduce(max);
      final high = all(Topic.add, 3, 4).map((p) => p.answer).reduce(min);
      expect(low, lessThan(100));
      expect(high, greaterThan(1000));
    });

    test('a negative dial keeps step 1 small', () {
      for (final p in all(Topic.add, 1, -2)) {
        expect(p.answer, lessThanOrEqualTo(13));
      }
    });
  });

  test('subtraction step 3 always needs regrouping', () {
    for (final p in all(Topic.subtract, 3, 0)) {
      expect(p.operands[0] % 10, lessThan(p.operands[1] % 10));
    }
  });

  test('multiplication step 0 uses the 2, 5 and 10 tables', () {
    for (final p in all(Topic.multiply, 0, 0)) {
      expect([2, 5, 10], contains(p.operands[0]));
    }
  });

  test('division always comes out even', () {
    for (final p in all(Topic.divide, 3, 3)) {
      expect(p.operands[0] % p.operands[1], 0);
      expect(p.operands[0] ~/ p.operands[1], p.answer);
    }
  });
}
