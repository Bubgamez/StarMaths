import 'dart:math';

import 'problem.dart';

/// Generates the problems of the four free planets, ported from the app
/// simulation.
///
/// Each topic has five skill steps (0..4, where 4 adds a word problem) and is
/// shifted by the adaptive dial (-2..6): a negative dial gives smaller
/// numbers, a high dial adds tens, hundreds and thousands.
class TopicGenerator {
  const TopicGenerator();

  static const int steps = 5;

  /// Returns the same problem every time for the same arguments.
  Problem generate({
    required Topic topic,
    required int step,
    required int dial,
    required int seed,
  }) {
    if (step < 0 || step >= steps) {
      throw RangeError.range(step, 0, steps - 1, 'step');
    }
    final g = _Gen(Random(seed));
    final d = dial.clamp(-2, 6);
    final p = switch (topic) {
      Topic.add => g.add(step, d),
      Topic.subtract => g.subtract(step, d),
      Topic.multiply => g.multiply(step, d),
      Topic.divide => g.divide(step, d),
    };
    return Problem(
      topic: topic,
      step: step,
      dial: d,
      seed: seed,
      prompt: p.prompt,
      answer: p.answer,
      options: g.options(p.answer, p.distractors),
      hint: p.hint,
      operands: p.operands,
      story: p.story,
    );
  }
}

class _Raw {
  _Raw(
    this.prompt,
    this.answer,
    this.operands,
    this.distractors,
    this.hint, [
    this.story,
  ]);

  final String prompt;
  final int answer;
  final List<int> operands;
  final List<int> distractors;
  final String hint;
  final String? story;
}

class _Gen {
  _Gen(this.rng);

  final Random rng;

  int r(int min, int max) => min + rng.nextInt(max - min + 1);
  T pick<T>(List<T> list) => list[rng.nextInt(list.length)];
  List<int> near(int n) => [n + 1, n - 1, n + 10, n - 10, n + 2, n - 2];

  /// Four distinct answer buttons with [answer] among them, shuffled.
  List<int> options(int answer, List<int> distractors) {
    final set = <int>{answer};
    for (final c in [...distractors]..shuffle(rng)) {
      if (set.length >= 4) break;
      if (c < 0 && answer >= 0) continue;
      set.add(c);
    }
    for (var k = 1; set.length < 4; k++) {
      set.add(answer + k * 3);
    }
    return List.unmodifiable(set.toList()..shuffle(rng));
  }

  int _bumpTens(int a) => min(9, a ~/ 10 + r(1, 3)) * 10 + a % 10;

  _Raw add(int step, int dl) {
    if (step == 0) {
      final a = r(1, 9), ans = 10 - a;
      return _Raw(
        '$a + ? = 10',
        ans,
        [a, 10],
        near(ans),
        'Räkna uppåt från $a tills du kommer till 10. Hur många steg tog du?',
      );
    }
    int a, b;
    if (step == 1) {
      a = r(4, 12);
      b = r(3, 9);
      if (dl < 0) {
        a = r(2, 8);
        b = r(1, 5);
      }
    } else if (step == 2) {
      a = r(1, 7) * 10 + r(0, 5);
      b = r(1, 2) * 10 + r(0, min(3, 9 - a % 10));
    } else {
      do {
        a = r(15, 69);
        b = r(12, 29);
      } while (a % 10 + b % 10 < 10);
    }
    if (step >= 2 && dl >= 1) a = _bumpTens(a);
    if (step >= 2 && dl >= 2) a += r(1, 9) * 100;
    if (step >= 2 && dl >= 3) b += r(1, 9) * 100;
    if (step >= 2 && dl >= 4) a += r(1, 9) * 1000;
    final ans = a + b;
    String? story;
    if (step == 4) {
      final thing = pick([
        'lysande stenar',
        'månkakor',
        'rymdklistermärken',
        'bränsleceller',
      ]);
      story =
          'Pip har $a $thing och hittar $b till. '
          'Hur många $thing är det nu?';
    }
    final ones = a % 10 + b % 10;
    final hint = ans > 20
        ? 'Lägg ihop entalen först: ${a % 10} + ${b % 10} = $ones.'
              '${ones >= 10 ? ' Det blir ett nytt tiotal, så minnessiffran åker med!' : ''}'
              ' Lägg sedan ihop tiotalen.'
        : 'Börja på det största talet, ${max(a, b)}, '
              'och räkna ${min(a, b)} steg uppåt.';
    final reversed = int.parse(ans.toString().split('').reversed.join());
    return _Raw('$a + $b', ans, [a, b], [...near(ans), reversed], hint, story);
  }

  _Raw subtract(int step, int dl) {
    int a, b;
    if (step == 0) {
      a = r(5, 10);
      b = r(1, a - 1);
    } else if (step == 1) {
      a = r(11, 20);
      b = r(2, 9);
      if (dl < 0) {
        a = r(6, 12);
        b = r(1, 5);
      }
    } else if (step == 2) {
      a = r(3, 9) * 10 + r(5, 9);
      b = r(1, 2) * 10 + r(0, a % 10);
    } else {
      do {
        a = r(31, 95);
        b = r(12, 29);
      } while (a % 10 >= b % 10);
    }
    if (step >= 2 && dl >= 1) a = _bumpTens(a);
    if (step >= 2 && dl >= 2) a += r(1, 9) * 100;
    if (step >= 2 && dl >= 3 && a >= 200) b += r(1, a ~/ 100 - 1) * 100;
    if (step >= 2 && dl >= 4) a += r(1, 9) * 1000;
    final ans = a - b;
    final story = step == 4
        ? 'Dash hade $a månmorötter och gav $b till sina vänner. '
              'Hur många finns kvar?'
        : null;
    final hint = step >= 3 && a % 10 < b % 10
        ? 'Det går inte att ta ${b % 10} från ${a % 10}, så växla ett tiotal '
              'till 10 ental. Ta nu ${b % 10} från ${a % 10 + 10}.'
        : 'Börja på $a och räkna bakåt $b. Eller tänk: vad plus $b blir $a?';
    return _Raw('$a − $b', ans, [a, b], [...near(ans), a + b], hint, story);
  }

  static const _tables = [
    [2, 5, 10],
    [3, 4],
    [6, 7, 8, 9],
    [2, 3, 4, 5, 6, 7, 8, 9],
  ];

  List<int> _tablesFor(int step, int dl) {
    final t = _tables[min(step, 3)];
    return dl >= 3 && step >= 3 ? [...t, 11, 12] : t;
  }

  int _factor(int dl) => dl < 0 ? r(2, 5) : r(2, 10 + dl.clamp(0, 2));

  _Raw multiply(int step, int dl) {
    final a = dl >= 4 && step >= 3 ? r(11, 19) : pick(_tablesFor(step, dl));
    final b = _factor(dl), ans = a * b;
    final story = step == 4
        ? 'Tork staplar $a rader med $b stenar i varje rad. '
              'Hur många stenar är det?'
        : null;
    final counts = [for (var i = 1; i <= min(a, 4); i++) b * i].join(', ');
    return _Raw(
      '$a × $b',
      ans,
      [a, b],
      [ans + a, ans - a, ans + b, ans - b, a + b, ans + 1],
      '$a × $b betyder $a rader med $b i varje. '
          'Räkna $b i taget: $counts${a > 4 ? '…' : ''}',
      story,
    );
  }

  _Raw divide(int step, int dl) {
    final b = pick(_tablesFor(step, dl));
    final ans = _factor(dl), a = b * ans;
    final story = step == 4
        ? 'Vida delar $a pärlor lika mellan $b maneter. '
              'Hur många får varje manet?'
        : null;
    return _Raw(
      '$a ÷ $b',
      ans,
      [a, b],
      [ans + 1, ans - 1, ans + 2, b, ans * 2],
      'Använd gångertabellen: $b × vad = $a?',
      story,
    );
  }
}
