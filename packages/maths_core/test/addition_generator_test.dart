import 'package:maths_core/maths_core.dart';
import 'package:test/test.dart';

void main() {
  final gen = AdditionGenerator();

  test('same level and seed gives the same problem', () {
    final a = gen.generate(level: 4, seed: 42);
    final b = gen.generate(level: 4, seed: 42);
    expect(a.prompt, b.prompt);
  });

  test('a session has the requested number of problems', () {
    expect(gen.session(level: 2, sessionSeed: 7).length, 10);
    expect(gen.session(level: 2, sessionSeed: 7, count: 8).length, 8);
  });

  test('rejects levels outside 1..5', () {
    expect(() => gen.generate(level: 0, seed: 1), throwsRangeError);
    expect(() => gen.generate(level: 6, seed: 1), throwsRangeError);
  });

  group('level rules hold over many seeds', () {
    const seeds = 2000;

    test('level 1: sum up to 10, both addends at least 1', () {
      for (var s = 0; s < seeds; s++) {
        final p = gen.generate(level: 1, seed: s);
        expect(p.answer, inInclusiveRange(2, 10));
        expect(p.a, greaterThanOrEqualTo(1));
        expect(p.b, greaterThanOrEqualTo(1));
      }
    });

    test('level 2: sum from 11 to 20', () {
      for (var s = 0; s < seeds; s++) {
        expect(
          gen.generate(level: 2, seed: s).answer,
          inInclusiveRange(11, 20),
        );
      }
    });

    test('level 3: two-digit, no carrying', () {
      for (var s = 0; s < seeds; s++) {
        final p = gen.generate(level: 3, seed: s);
        expect(p.a, inInclusiveRange(10, 99));
        expect(p.b, inInclusiveRange(10, 99));
        expect(p.a % 10 + p.b % 10, lessThan(10));
        expect(p.answer, lessThan(100));
      }
    });

    test('level 4: two-digit, always carrying, answer below 100', () {
      for (var s = 0; s < seeds; s++) {
        final p = gen.generate(level: 4, seed: s);
        expect(p.a, inInclusiveRange(10, 99));
        expect(p.b, inInclusiveRange(10, 99));
        expect(p.a % 10 + p.b % 10, greaterThanOrEqualTo(10));
        expect(p.answer, lessThan(100));
      }
    });

    test('level 5: three-digit numbers', () {
      for (var s = 0; s < seeds; s++) {
        final p = gen.generate(level: 5, seed: s);
        expect(p.a, inInclusiveRange(100, 899));
        expect(p.b, inInclusiveRange(100, 899));
      }
    });
  });
}
