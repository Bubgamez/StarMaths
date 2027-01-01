import 'dart:convert';
import 'dart:io';

import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_core/sim_core.dart' show jsGet, jsStr;
import 'package:test/test.dart';

/// The same random numbers as in tool/sim_port/golden.mjs.
int _seed = 1;
int _imul(int a, int b) =>
    ((a.toUnsigned(32) * (b.toUnsigned(32) & 0xffff)) +
            (((a.toUnsigned(32) * (b.toUnsigned(32) >> 16)) & 0xffff) << 16))
        .toSigned(32);
double _random() {
  _seed = (_seed + 0x6D2B79F5).toSigned(32);
  int u(int v, int n) => (v.toUnsigned(32) >> n);
  var t = _imul((_seed ^ u(_seed, 15)).toSigned(32), 1 | _seed);
  t = ((t + _imul((t ^ u(t, 7)).toSigned(32), 61 | t)).toSigned(32) ^ t)
      .toSigned(32);
  return (t ^ u(t, 14)).toUnsigned(32) / 4294967296;
}

String _pack(dynamic p) {
  if (p == null) return '';
  String s(String k) => sim.jsT(jsGet(p, k)) ? jsStr(jsGet(p, k)) : '';
  final o = jsGet(p, 'o') as List<dynamic>? ?? [];
  return sim.jsJSON('stringify', [
        <String, dynamic>{
          'eq': jsStr(jsGet(p, 'eq')),
          'q': s('q'),
          'ans': jsStr(jsGet(p, 'ans')),
          'o': <dynamic>[for (final x in o) jsStr(x)],
          'hint': s('hint'),
          'fig': s('fig'),
          'done': s('done'),
          'h': jsGet(p, 'h') ?? 0,
          'L': jsGet(p, 'L'),
        },
      ])
      as String;
}

void main() {
  test('asks exactly what the simulation asks', () {
    // The questions need no browser: whatever is asked of it, nothing happens.
    final nothing = _Nothing();
    sim.jsHost = (n) => n == n.toLowerCase() ? nothing : (List<dynamic> a) => 0;
    sim.jsHostNew = (n, a) => nothing;
    sim.simInit();
    sim.jsRandom = _random;
    final cases =
        jsonDecode(File('test/golden.json').readAsStringSync()) as List;
    final md5 = _Md5();
    dynamic age;
    var bad = 0;
    final shown = <String>[];
    for (final c in cases.cast<List<dynamic>>()) {
      if (c[0] != age) {
        age = c[0];
        sim.S = sim.blank([]);
        sim.jsSet(sim.S, 'disc', <dynamic>[]);
        sim.setAge([age]);
      }
      sim.jsSet(sim.S, 'planet', c[1]);
      (sim.RECENT as List).clear();
      sim.QOFF = 0;
      _seed = age is String
          ? 99991 + (c[3] as int)
          : (age as int) * 1000 + (c[2] as int) * 100 + (c[3] as int);
      sim.T = <String, dynamic>{'m': c[2]};
      var a = '', b = '', v = '';
      try {
        a = _pack(sim.genProblem([c[1], c[2], (c[3] as int) % 3 == 2]));
        b = _pack(sim.makeHands([c[1], c[2]]));
        v = _pack(sim.special(['v']));
      } catch (e, s) {
        v = '$e ${'$s'.split('\n').take(4).join(' ')}';
      }
      if (md5.hex(a + b + v).substring(0, 10) != c[4]) {
        bad++;
        if (shown.length < 6) {
          shown.add('${c.take(4)}\n  sim ${c.length > 5 ? c[5] : ''}\n  app $a | $v');
        }
      }
    }
    expect(bad, 0, reason: '$bad of ${cases.length} differ\n${shown.join('\n')}');
  });
}

/// MD5, only to compare long texts in a short file.
class _Md5 {
  String hex(String s) => md5hex(utf8.encode(s));
}

String md5hex(List<int> data) {
  const s = [7, 12, 17, 22, 5, 9, 14, 20, 4, 11, 16, 23, 6, 10, 15, 21];
  final k = [
    for (var i = 0; i < 64; i++)
      (_sin(i + 1).abs() * 4294967296).floor() & 0xffffffff,
  ];
  final m = [...data, 0x80];
  while (m.length % 64 != 56) {
    m.add(0);
  }
  for (var i = 0; i < 8; i++) {
    m.add((data.length * 8 >> (8 * i)) & 0xff);
  }
  var a0 = 0x67452301, b0 = 0xefcdab89, c0 = 0x98badcfe, d0 = 0x10325476;
  for (var off = 0; off < m.length; off += 64) {
    final w = [
      for (var i = 0; i < 16; i++)
        m[off + i * 4] |
            m[off + i * 4 + 1] << 8 |
            m[off + i * 4 + 2] << 16 |
            m[off + i * 4 + 3] << 24,
    ];
    var a = a0, b = b0, c = c0, d = d0;
    for (var i = 0; i < 64; i++) {
      int f, g;
      if (i < 16) {
        f = (b & c) | (~b & d);
        g = i;
      } else if (i < 32) {
        f = (d & b) | (~d & c);
        g = (5 * i + 1) % 16;
      } else if (i < 48) {
        f = b ^ c ^ d;
        g = (3 * i + 5) % 16;
      } else {
        f = c ^ (b | (~d & 0xffffffff));
        g = (7 * i) % 16;
      }
      f = (f + a + k[i] + w[g]) & 0xffffffff;
      a = d;
      d = c;
      c = b;
      final r = s[(i ~/ 16) * 4 + i % 4];
      b = (b + ((f << r | f >> (32 - r)) & 0xffffffff)) & 0xffffffff;
    }
    a0 = (a0 + a) & 0xffffffff;
    b0 = (b0 + b) & 0xffffffff;
    c0 = (c0 + c) & 0xffffffff;
    d0 = (d0 + d) & 0xffffffff;
  }
  return [
    for (final v in [a0, b0, c0, d0])
      for (var i = 0; i < 4; i++)
        ((v >> (8 * i)) & 0xff).toRadixString(16).padLeft(2, '0'),
  ].join();
}

double _sin(int x) => sim.jsNum(sim.jsMath('sin', [x])).toDouble();

class _Nothing with sim.JsHost {
  @override
  dynamic get(String k) => this;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) => this;
}
