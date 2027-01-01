/// Movement: css animations, css transitions and element.animate().
library;

import 'dart:math' as math;

import 'package:sim_core/js.dart';

import 'css.dart';
import 'dom.dart';

double _cubic(double x1, double y1, double x2, double y2, double x) {
  if (x <= 0) return 0;
  if (x >= 1) return 1;
  double f(double a, double b, double t) =>
      3 * (1 - t) * (1 - t) * t * a + 3 * (1 - t) * t * t * b + t * t * t;
  var lo = 0.0, hi = 1.0, t = x;
  for (var i = 0; i < 24; i++) {
    final v = f(x1, x2, t);
    if ((v - x).abs() < 1e-5) break;
    if (v < x) {
      lo = t;
    } else {
      hi = t;
    }
    t = (lo + hi) / 2;
  }
  return f(y1, y2, t);
}

double ease(String e, double t) {
  switch (e) {
    case 'linear':
      return t;
    case 'ease':
      return _cubic(.25, .1, .25, 1, t);
    case 'ease-in':
      return _cubic(.42, 0, 1, 1, t);
    case 'ease-out':
      return _cubic(0, 0, .58, 1, t);
    case 'ease-in-out':
      return _cubic(.42, 0, .58, 1, t);
    case 'step-end':
      return t < 1 ? 0 : 1;
    case 'step-start':
      return 1;
  }
  final f = parseFns(e);
  if (f.isEmpty) return t;
  final (n, a) = f.first;
  if (n == 'cubic-bezier') {
    return _cubic(
      double.parse(a[0]),
      double.parse(a[1]),
      double.parse(a[2]),
      double.parse(a[3]),
      t,
    );
  }
  if (n == 'steps') {
    final k = int.parse(a[0]), how = a.length > 1 ? a[1] : 'jump-end';
    if (t >= 1) return 1;
    final s = (t * k).floor();
    return switch (how) {
      'jump-none' => k < 2 ? 0 : math.min(1, s / (k - 1)),
      'start' || 'jump-start' => (s + 1) / k,
      'jump-both' => (s + 1) / (k + 1),
      _ => s / k,
    };
  }
  return t;
}

final _tok = RegExp(r'#[0-9a-fA-F]{3,8}\b|[+-]?(?:\d+\.?\d*|\.\d+)(?:e-?\d+)?');
String _norm(String v) => v.replaceAllMapped(RegExp(r'#[0-9a-fA-F]{3,8}\b'), (
  m,
) {
  final c = parseColor(m[0]!);
  return 'rgba(${(c.r * 255).round()},${(c.g * 255).round()},${(c.b * 255).round()},${c.a})';
});
final _mixCache =
    <(String, String), (List<String>, List<double>, List<double>)?>{};

/// The value between [a] and [b]. Values of a different shape switch halfway.
String mix(String p, String a, String b, double t) {
  if (a == b || p == 'background-image' || p == 'background-repeat') {
    return t < .5 ? a : b;
  }
  if (a == b || t == 0) return a;
  if (t == 1) return b;
  if (_mixCache.length > 2000) _mixCache.clear();
  final m = _mixCache.putIfAbsent((a, b), () => _shape(p, a, b));
  if (m == null) return t < .5 ? a : b;
  final s = StringBuffer();
  for (var i = 0; i < m.$2.length; i++) {
    s.write(m.$1[i]);
    final v = m.$2[i] + (m.$3[i] - m.$2[i]) * t;
    s.write(v.abs() < 1e-4 ? '0' : v.toStringAsFixed(4));
  }
  s.write(m.$1.last);
  return s.toString();
}

(List<String>, List<double>, List<double>)? _shape(
  String p,
  String a,
  String b,
) {
  if (p == 'transform' || p == 'filter') (a, b) = _align(p, a, b);
  // plain numbers and names of colours get the same form first
  if (const {'translate'}.contains(p)) {
    if (a == 'none') a = '0px 0px';
    if (b == 'none') b = '0px 0px';
    if (words(a).length == 1) a = '$a 0px';
    if (words(b).length == 1) b = '$b 0px';
  }
  if (p == 'rotate') {
    if (a == 'none') a = '0deg';
    if (b == 'none') b = '0deg';
  }
  if (p.contains('color') || p == 'fill' || p == 'stroke') {
    a = _rgba(a);
    b = _rgba(b);
  }
  a = _norm(a);
  b = _norm(b);
  // 0 has no unit: borrow it from the other side
  final ta = _tok.allMatches(a).toList(), tb = _tok.allMatches(b).toList();
  if (ta.length != tb.length) return null;
  final gaps = <String>[], x = <double>[], y = <double>[];
  var ia = 0, ib = 0;
  String unit(String s, int at) => RegExp(r'[a-z%]*').matchAsPrefix(s, at)![0]!;
  for (var i = 0; i < ta.length; i++) {
    final ga = a.substring(ia, ta[i].start), gb = b.substring(ib, tb[i].start);
    if (ga.replaceAll(' ', '') != gb.replaceAll(' ', '')) return null;
    gaps.add(ga);
    final va = double.parse(ta[i][0]!), vb = double.parse(tb[i][0]!);
    x.add(va);
    y.add(vb);
    ia = ta[i].end;
    ib = tb[i].end;
    final ua = unit(a, ia), ub = unit(b, ib);
    if (ua != ub) {
      if (va == 0 && ua.isEmpty) {
        a = a.replaceRange(ia, ia, ub);
        return _shape2(p, a, b);
      }
      if (vb == 0 && ub.isEmpty) {
        b = b.replaceRange(ib, ib, ua);
        return _shape2(p, a, b);
      }
      if (va == 0) {
        a = a.replaceRange(ia, ia + ua.length, ub);
        return _shape2(p, a, b);
      }
      if (vb == 0) {
        b = b.replaceRange(ib, ib + ub.length, ua);
        return _shape2(p, a, b);
      }
      return null;
    }
  }
  if (a.substring(ia).replaceAll(' ', '') !=
      b.substring(ib).replaceAll(' ', '')) {
    return null;
  }
  gaps.add(a.substring(ia));
  return (gaps, x, y);
}

(List<String>, List<double>, List<double>)? _shape2(
  String p,
  String a,
  String b,
) => _shape(p.contains('color') ? 'x' : 'x$p', a, b);
String _rgba(String s) {
  final c = parseColor(s);
  return 'rgba(${(c.r * 255).round()},${(c.g * 255).round()},${(c.b * 255).round()},${c.a})';
}

const _neutral = {
  'scale': '1',
  'scaleX': '1',
  'scaleY': '1',
  'brightness': '1',
  'saturate': '1',
  'opacity': '1',
  'contrast': '1',
};

/// Gives two lists of functions the same functions in the same order.
(String, String) _align(String p, String a, String b) {
  final x = a == 'none' ? <(String, List<String>)>[] : parseFns(a),
      y = b == 'none' ? <(String, List<String>)>[] : parseFns(b);
  String zero((String, List<String>) f) {
    final n = f.$1;
    if (n == 'drop-shadow') {
      return f.$2
          .map(
            (v) => RegExp(r'^-?[\d.]').hasMatch(v)
                ? '0px'
                : (v.startsWith('#') || v.startsWith('rgb')
                      ? _rgba(v).replaceFirst(RegExp(r'[\d.]+\)$'), '0)')
                      : v),
          )
          .join(' ');
    }
    return f.$2
        .map(
          (_) =>
              _neutral[n] ??
              (n.startsWith('rotate') ||
                      n.startsWith('skew') ||
                      n == 'hue-rotate'
                  ? '0deg'
                  : n.startsWith('translate') || n == 'blur'
                  ? '0px'
                  : '0'),
        )
        .join(',');
  }

  String norm((String, List<String>) f) =>
      f.$1 == 'drop-shadow' ? f.$2.join(' ') : f.$2.join(',');
  // one argument where the other side has two
  void pad(List<(String, List<String>)> l, List<(String, List<String>)> o) {
    for (var i = 0; i < l.length && i < o.length; i++) {
      if (l[i].$1 == o[i].$1 && l[i].$2.length == 1 && o[i].$2.length == 2) {
        l[i] = (l[i].$1, [l[i].$2[0], l[i].$1 == 'scale' ? l[i].$2[0] : '0px']);
      }
    }
  }

  final xs = List.of(x), ys = List.of(y);
  pad(xs, ys);
  pad(ys, xs);
  final n = math.min(xs.length, ys.length);
  var same = true;
  for (var i = 0; i < n; i++) {
    if (xs[i].$1 != ys[i].$1) same = false;
  }
  final oa = StringBuffer(), ob = StringBuffer();
  if (same) {
    for (var i = 0; i < math.max(xs.length, ys.length); i++) {
      final f = i < xs.length ? xs[i] : ys[i];
      oa.write('${f.$1}(${i < xs.length ? norm(xs[i]) : zero(ys[i])}) ');
      ob.write('${f.$1}(${i < ys.length ? norm(ys[i]) : zero(xs[i])}) ');
    }
  } else {
    // everything from the first, then everything from the second
    for (final f in xs) {
      oa.write('${f.$1}(${norm(f)}) ');
      ob.write('${f.$1}(${zero(f)}) ');
    }
    for (final f in ys) {
      oa.write('${f.$1}(${zero(f)}) ');
      ob.write('${f.$1}(${norm(f)}) ');
    }
  }
  return (oa.toString().trim(), ob.toString().trim());
}

class Anim with JsHost {
  Anim(
    this.el,
    this.frames, {
    this.duration = 0,
    this.delay = 0,
    this.iterations = 1,
    this.easing = 'linear',
    this.direction = 'normal',
    this.fill = 'none',
    this.pseudo = '',
    this.name = '',
    required this.start,
    this.each = false,
  });
  final El el;
  final List<KeyFrame> frames;
  double duration, delay, iterations, start;
  final String direction, pseudo, name, easing;
  String fill;

  /// The easing goes between each pair of frames, as in css animations.
  final bool each;
  bool done = false, cancelled = false;
  double? paused;
  dynamic onfinish;

  /// The property that a css transition moves.
  String? trans;
  final List<dynamic> _wait = [];

  /// The values at [now], or null when it has no effect.
  Map<String, String>? at(double now, String? Function(String) base) {
    if (paused != null) now = paused!;
    var t = now - start - delay;
    if (t < 0) {
      if (fill != 'backwards' && fill != 'both') return null;
      t = 0;
    }
    final end = duration * iterations;
    double p;
    int k;
    if (t >= end || duration <= 0) {
      if (fill != 'forwards' &&
          fill != 'both' &&
          (done || now - start - delay >= end)) {
        return null;
      }
      k = iterations.isFinite ? math.max(0, iterations.ceil() - 1) : 0;
      p = iterations.isFinite && iterations != iterations.floorToDouble()
          ? iterations - iterations.floorToDouble()
          : 1;
    } else {
      k = (t / duration).floor();
      p = t / duration - k;
    }
    final back =
        direction == 'reverse' ||
        direction == 'alternate' && k.isOdd ||
        direction == 'alternate-reverse' && k.isEven;
    if (back) p = 1 - p;
    if (!each) p = ease(easing, p);
    return values(p, base);
  }

  late final Set<String> names = {for (final f in frames) ...f.decls.keys};
  Map<String, String> values(double p, String? Function(String) base) {
    final out = <String, String>{};
    for (final n in names) {
      double a0 = 0, b0 = 1;
      String? a, b, e;
      for (final f in frames) {
        final v = f.decls[n];
        if (v == null) continue;
        if (f.at <= p || f.at == 0) {
          a0 = f.at;
          a = v;
          e = f.ease;
        }
        if (f.at > p && b == null || b == null && f.at == 1 && p >= 1) {
          b0 = f.at;
          b = v;
        }
      }
      final own = a == null || b == null ? base(n) ?? initial(n) : '';
      a ??= own;
      b ??= own;
      var q = b0 == a0 ? 1.0 : (p - a0) / (b0 - a0);
      if (each || e != null) q = ease(e ?? easing, q.clamp(0, 1));
      out[n] = mix(n, a, b, q);
    }
    return out;
  }

  static String initial(String n) => switch (n) {
    'opacity' || 'scale' => '1',
    'transform' ||
    'filter' ||
    'translate' ||
    'rotate' ||
    'box-shadow' => 'none',
    'background-image' => 'none',
    'background-repeat' => 'repeat',
    'background-position' => '0% 0%',
    'background-size' || 'width' || 'height' => 'auto',
    _ when n.contains('color') => 'rgba(0,0,0,0)',
    _ => '0px',
  };

  double get endTime => start + delay + duration * iterations;

  void finish() {
    if (done) return;
    done = true;
    if (onfinish != null) {
      jsCall(onfinish, [
        <String, dynamic>{'target': this},
      ]);
    }
    for (final f in _wait) {
      jsCall(f, [this]);
    }
  }

  @override
  dynamic get(String k) => switch (k) {
    'onfinish' => onfinish,
    'finished' => _Fin(this),
    'playState' =>
      done
          ? 'finished'
          : paused != null
          ? 'paused'
          : 'running',
    'currentTime' => (paused ?? el.stage?.now ?? start) - start,
    _ => null,
  };
  @override
  void set(String k, dynamic v) {
    if (k == 'onfinish') onfinish = v;
    if (k == 'currentTime') {
      final now = el.stage?.now ?? start;
      if (paused != null) {
        paused = start + jsNum(v);
      } else {
        start = now - jsNum(v);
      }
    }
  }

  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'cancel':
        cancelled = done = true;
        el.stage?.dropAnim(this);
      case 'finish':
        start = -1e12;
        finish();
      case 'pause':
        paused ??= el.stage?.now ?? start;
      case 'play':
        if (paused != null) {
          start += (el.stage?.now ?? paused!) - paused!;
          paused = null;
        }
      case 'addEventListener':
        if (a[0] == 'finish') _wait.add(a[1]);
    }
    return null;
  }
}

class _Fin with JsHost {
  _Fin(this.a);
  final Anim a;
  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> x) {
    if (name == 'then') a.done ? jsCall(x[0], [a]) : a._wait.add(x[0]);
    return this;
  }
}

/// What animate() gives for an element that is not on the screen.
class DeadAnim with JsHost {
  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) => null;
}
