/// Reads the simulation's style sheet and works out the style of each element.
library;

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Color;

import 'dom.dart';

// ------------------------------------------------------------------ parsing

/// Splits at [sep] outside brackets and quotes.
List<String> splitTop(String s, String sep) {
  final out = <String>[], b = StringBuffer();
  var depth = 0;
  String? q;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (q != null) {
      if (c == q) q = null;
    } else if (c == '"' || c == "'") {
      q = c;
    } else if (c == '(' || c == '[') {
      depth++;
    } else if (c == ')' || c == ']') {
      depth--;
    } else if (depth == 0 &&
        (c == sep || sep == ' ' && (c == '\n' || c == '\t'))) {
      if (sep != ' ' || b.isNotEmpty) out.add(b.toString().trim());
      b.clear();
      continue;
    }
    b.write(c);
  }
  if (b.toString().trim().isNotEmpty) out.add(b.toString().trim());
  return out;
}

final _words = <String, List<String>>{};
List<String> words(String s) => _words[s] ??= splitTop(s, ' ');

final _declCache = <String, List<(String, String)>>{};
List<(String, String)> parseDecls(String s) {
  if (s.isEmpty) return const [];
  final hit = _declCache[s];
  if (hit != null) return hit;
  final out = <(String, String)>[];
  for (final d in splitTop(s, ';')) {
    final c = d.indexOf(':');
    if (c < 1) continue;
    final k = d.substring(0, c).trim();
    out.add((
      k.startsWith('--') ? k : k.toLowerCase(),
      d.substring(c + 1).trim(),
    ));
  }
  if (_declCache.length > 4000) _declCache.clear();
  return _declCache[s] = out;
}

const _sides = ['top', 'right', 'bottom', 'left'];
const _corners = ['top-left', 'top-right', 'bottom-right', 'bottom-left'];
List<T> _four<T>(List<T> w) => switch (w.length) {
  1 => [w[0], w[0], w[0], w[0]],
  2 => [w[0], w[1], w[0], w[1]],
  3 => [w[0], w[1], w[2], w[1]],
  _ => w.sublist(0, 4),
};
final _isLen = RegExp(r'^(-?[\d.]|calc\(|min\(|max\(|clamp\(|auto$)');
const _lineStyles = {'solid', 'dashed', 'dotted', 'none', 'double'};
const _weights = {'normal', 'bold', '400', '500', '600', '700', '800', '900'};

final _expandCache = <(String, String), Map<String, String>>{};

/// The long forms of a declaration, such as border -> border-top-width.
Map<String, String> expand(String k, String v) {
  switch (k) {
    case 'margin' ||
        'padding' ||
        'inset' ||
        'border' ||
        'border-top' ||
        'border-right' ||
        'border-bottom' ||
        'border-left':
    case 'border-width' ||
        'border-style' ||
        'border-color' ||
        'border-radius' ||
        'background' ||
        'flex' ||
        'font' ||
        'gap':
    case 'overflow' ||
        'place-items' ||
        'place-content' ||
        'outline' ||
        'transition' ||
        'animation' ||
        'flex-flow' ||
        'list-style':
    case 'text-decoration-line' || '-webkit-mask' || 'place-self':
      break;
    default:
      return {k: v};
  }
  final hit = _expandCache[(k, v)];
  if (hit != null) return hit;
  if (_expandCache.length > 8000) _expandCache.clear();
  return _expandCache[(k, v)] = _expand(k, v);
}

Map<String, String> _expand(String k, String v) {
  final w = words(v);
  Map<String, String> line(String p) {
    var width = '3px', style = 'none', color = 'currentcolor';
    for (final x in w) {
      if (_lineStyles.contains(x)) {
        style = x;
      } else if (_isLen.hasMatch(x)) {
        width = x;
      } else {
        color = x;
      }
    }
    return {'$p-width': width, '$p-style': style, '$p-color': color};
  }

  switch (k) {
    case 'margin' || 'padding':
      final f = _four(w);
      return {for (var i = 0; i < 4; i++) '$k-${_sides[i]}': f[i]};
    case 'inset':
      final f = _four(w);
      return {for (var i = 0; i < 4; i++) _sides[i]: f[i]};
    case 'border':
      return {for (final s in _sides) ...line('border-$s')};
    case 'border-top' || 'border-right' || 'border-bottom' || 'border-left':
      return line(k);
    case 'outline':
      return line('outline');
    case 'border-width' || 'border-style' || 'border-color':
      final f = _four(w), t = k.substring(6);
      return {for (var i = 0; i < 4; i++) 'border-${_sides[i]}$t': f[i]};
    case 'border-radius':
      final p = splitTop(v, '/'),
          a = _four(words(p[0])),
          b = p.length > 1 ? _four(words(p[1])) : a;
      return {
        for (var i = 0; i < 4; i++)
          'border-${_corners[i]}-radius': a[i] == b[i]
              ? a[i]
              : '${a[i]} ${b[i]}',
      };
    case 'gap':
      return {'row-gap': w[0], 'column-gap': w.length > 1 ? w[1] : w[0]};
    case 'overflow':
      return {'overflow-x': w[0], 'overflow-y': w.length > 1 ? w[1] : w[0]};
    case 'place-items':
      return {'align-items': w[0], 'justify-items': w.length > 1 ? w[1] : w[0]};
    case 'place-self':
      return {'align-self': w[0], 'justify-self': w.length > 1 ? w[1] : w[0]};
    case 'place-content':
      return {
        'align-content': w[0],
        'justify-content': w.length > 1 ? w[1] : w[0],
      };
    case 'flex-flow':
      return {
        for (final x in w)
          if (x.contains('wrap')) 'flex-wrap': x else 'flex-direction': x,
      };
    case 'list-style':
      return {'list-style-type': w.first};
    case '-webkit-mask':
      return {'mask': v};
    case 'text-decoration-line':
      return {'text-decoration': v};
    case 'flex':
      if (v == 'none') {
        return {'flex-grow': '0', 'flex-shrink': '0', 'flex-basis': 'auto'};
      }
      if (v == 'auto') {
        return {'flex-grow': '1', 'flex-shrink': '1', 'flex-basis': 'auto'};
      }
      final n = [
            for (final x in w)
              if (double.tryParse(x) != null) x,
          ],
          b = w.where((x) => double.tryParse(x) == null).firstOrNull;
      return {
        'flex-grow': n.isEmpty ? '1' : n[0],
        'flex-shrink': n.length > 1 ? n[1] : '1',
        'flex-basis': b ?? (n.length > 2 ? '0px' : '0%'),
      };
    case 'font':
      if (v == 'inherit') {
        return {
          for (final x in const [
            'font-family',
            'font-size',
            'font-weight',
            'line-height',
            'font-style',
          ])
            x: 'inherit',
        };
      }
      final o = {
        'font-weight': '400',
        'font-style': 'normal',
        'line-height': 'normal',
      };
      var i = 0;
      for (; i < w.length; i++) {
        final x = w[i];
        if (_weights.contains(x)) {
          o['font-weight'] = x;
        } else if (x == 'italic') {
          o['font-style'] = x;
        } else {
          break;
        }
      }
      if (i < w.length) {
        final s = splitTop(w[i], '/');
        o['font-size'] = s[0];
        if (s.length > 1) o['line-height'] = s[1];
        o['font-family'] = w.sublist(i + 1).join(' ');
      }
      return o;
    case 'animation':
      return {
        'animation': v,
        for (final x in const [
          'name',
          'delay',
          'duration',
          'iteration-count',
          'direction',
          'fill-mode',
          'timing-function',
        ])
          'animation-$x': '',
      };
    case 'transition':
      return {'transition': v, 'transition-duration': ''};
    case 'background':
      final l = splitTop(v, ','),
          img = <String>[],
          pos = <String>[],
          size = <String>[],
          rep = <String>[];
      var color = 'transparent';
      for (final layer in l) {
        var image = 'none', repeat = 'repeat', sizing = false;
        final p = <String>[], s = <String>[];
        for (var x in [
          for (final (i, h) in splitTop(layer, '/').indexed) ...[
            if (i > 0) '/',
            ...words(h),
          ],
        ]) {
          if (x == '/') {
            sizing = true;
          } else if (x.startsWith('url(') || x.contains('gradient(')) {
            image = x;
          } else if (x.contains('repeat')) {
            repeat = x;
          } else if (_isLen.hasMatch(x) ||
              const {
                'center',
                'top',
                'left',
                'right',
                'bottom',
                'cover',
                'contain',
              }.contains(x)) {
            (sizing ? s : p).add(x);
          } else if (x != 'none' &&
              x != 'border-box' &&
              x != 'padding-box' &&
              x != 'fixed' &&
              x != 'scroll') {
            color = x;
          }
        }
        img.add(image);
        pos.add(p.isEmpty ? '0% 0%' : p.join(' '));
        size.add(s.isEmpty ? 'auto' : s.join(' '));
        rep.add(repeat);
      }
      return {
        'background-color': color,
        'background-image': img.every((x) => x == 'none')
            ? 'none'
            : img.join(', '),
        'background-position': pos.join(', '),
        'background-size': size.join(', '),
        'background-repeat': rep.join(', '),
        'background-position-x': '',
      };
  }
  return {k: v};
}

// ------------------------------------------------------------------ selectors

typedef ElTest = bool Function(El e, El? scope);

class Compound {
  String? tag, id;
  final List<String> classes = [];
  final List<ElTest> tests = [];
  bool matches(El e, El? scope) {
    if (id != null && e.id != id) return false;
    if (tag != null && e.tag != tag) return false;
    for (final c in classes) {
      if (!e.classes.contains(c)) return false;
    }
    for (final t in tests) {
      if (!t(e, scope)) return false;
    }
    return true;
  }
}

class Selector {
  final List<Compound> parts = [];
  final List<String> combs = []; // before each part: ' ', '>', '+', '~'
  String pseudo = '';
  int a = 0, b = 0, c = 0;
  int get spec => a * 1000000 + b * 1000 + c;
  bool matches(El e, [El? scope]) =>
      pseudo.isEmpty && matchAt(parts.length - 1, e, scope);
  bool matchAt(int i, El e, El? scope) {
    if (!parts[i].matches(e, scope)) return false;
    if (i == 0) return combs[0] != '>' || e.parent == scope;
    switch (combs[i]) {
      case '>':
        return e.parent != null && matchAt(i - 1, e.parent!, scope);
      case '+':
      case '~':
        final l = e.parent?.els.toList() ?? const <El>[];
        var k = l.indexOf(e) - 1;
        if (combs[i] == '+') return k >= 0 && matchAt(i - 1, l[k], scope);
        for (; k >= 0; k--) {
          if (matchAt(i - 1, l[k], scope)) return true;
        }
        return false;
      default:
        for (var p = e.parent; p != null; p = p.parent) {
          if (matchAt(i - 1, p, scope)) return true;
        }
        return false;
    }
  }
}

final _selCache = <String, List<Selector>>{};
List<Selector> parseSelectors(String s) =>
    _selCache[s] ??= [for (final x in splitTop(s, ',')) _selector(x)];

final _ident = RegExp(r'[\w\-åäöÅÄÖ]+');
Selector _selector(String s) {
  final r = Selector();
  var i = 0, comb = ' ';
  var cur = Compound();
  var any = false;
  void done() {
    if (!any) return;
    r.parts.add(cur);
    r.combs.add(comb);
    cur = Compound();
    any = false;
    comb = ' ';
  }

  String ident() {
    final m = _ident.matchAsPrefix(s, i)!;
    i = m.end;
    return m[0]!;
  }

  String parens() {
    var d = 0, j = i;
    for (; j < s.length; j++) {
      if (s[j] == '(') d++;
      if (s[j] == ')' && --d == 0) break;
    }
    final x = s.substring(i + 1, j);
    i = j + 1;
    return x;
  }

  while (i < s.length) {
    final c = s[i];
    if (c == ' ' || c == '\n' || c == '>' || c == '+' || c == '~') {
      done();
      if (c != ' ' && c != '\n') comb = c;
      i++;
      continue;
    }
    any = true;
    if (c == '*') {
      i++;
    } else if (c == '.') {
      i++;
      cur.classes.add(ident());
      r.b++;
    } else if (c == '#') {
      i++;
      cur.id = ident();
      r.a++;
    } else if (c == '[') {
      final e = s.indexOf(']', i), body = s.substring(i + 1, e);
      i = e + 1;
      r.b++;
      final m = RegExp(
        r'^([\w-]+)\s*(?:([\^$*~]?)=\s*(.*))?$',
        dotAll: true,
      ).firstMatch(body)!;
      final k = m[1]!, op = m[2];
      var v = m[3] ?? '';
      if (v.length > 1 && (v[0] == '"' || v[0] == "'")) {
        v = v.substring(1, v.length - 1);
      }
      cur.tests.add((e, _) {
        final x = k == 'style' ? e.styleText : e.attrs[k];
        if (x == null) return false;
        return switch (op) {
          null => true,
          '^' => x.startsWith(v),
          r'$' => x.endsWith(v),
          '*' =>
            k == 'style'
                ? x.replaceAll(' ', '').contains(v.replaceAll(' ', ''))
                : x.contains(v),
          _ => x == v,
        };
      });
    } else if (c == ':') {
      i++;
      if (s[i] == ':') {
        i++;
        r.pseudo = ident();
        continue;
      }
      final n = ident();
      if (n == 'before' || n == 'after') {
        r.pseudo = n;
        continue;
      }
      final arg = i < s.length && s[i] == '(' ? parens() : '';
      if (n != 'is' && n != 'not' && n != 'has') r.b++;
      if (n == 'not' || n == 'is' || n == 'has') {
        final l = parseSelectors(arg),
            best = l.reduce((x, y) => x.spec >= y.spec ? x : y);
        r
          ..a += best.a
          ..b += best.b
          ..c += best.c;
        cur.tests.add(switch (n) {
          'not' => (e, _) => !l.any((x) => x.matches(e)),
          'is' => (e, _) => l.any((x) => x.matches(e)),
          _ => (e, _) => e.all.any((d) => l.any((x) => x.matches(d, e))),
        });
      } else {
        cur.tests.add(_pseudo(n, arg));
      }
    } else {
      cur.tag = ident().toLowerCase();
      r.c++;
    }
  }
  done();
  if (r.parts.isEmpty) {
    r.parts.add(Compound());
    r.combs.add(' ');
  }
  return r;
}

ElTest _pseudo(String n, String arg) {
  bool nth(int pos) {
    if (arg == 'even') return pos.isEven;
    if (arg == 'odd') return pos.isOdd;
    final m = RegExp(r'^(?:([+-]?\d*)n)?\s*([+-]?\s*\d+)?$').firstMatch(arg)!;
    final a = m[1] == null
            ? 0
            : m[1] == '' || m[1] == '+'
            ? 1
            : m[1] == '-'
            ? -1
            : int.parse(m[1]!),
        b = m[2] == null ? 0 : int.parse(m[2]!.replaceAll(' ', ''));
    return a == 0 ? pos == b : (pos - b) % a == 0 && (pos - b) / a >= 0;
  }

  int index(El e, bool type) {
    var i = 1;
    for (final x in e.parent?.els ?? const <El>[]) {
      if (identical(x, e)) return i;
      if (!type || x.tag == e.tag) i++;
    }
    return i;
  }

  return switch (n) {
    'first-child' => (e, _) => e.parent?.els.firstOrNull == e,
    'last-child' => (e, _) => e.parent?.els.lastOrNull == e,
    'only-child' => (e, _) => e.parent?.els.length == 1,
    'nth-child' => (e, _) => nth(index(e, false)),
    'nth-of-type' => (e, _) => nth(index(e, true)),
    'disabled' => (e, _) => e.disabled,
    'active' => (e, _) => e.active,
    'checked' => (e, _) => e.get('checked') == true,
    'empty' => (e, _) => e.nodes.isEmpty,
    'root' => (e, _) => e is RootEl,
    'scope' => (e, s) => identical(e, s),
    _ => (_, _) => false, // hover and keyboard focus do not exist on a phone
  };
}

// ------------------------------------------------------------------ the sheet

class Rule {
  Rule(this.sel, this.decls, this.order);
  final Selector sel;
  final List<(String, String, bool)> decls;
  final int order;
}

class KeyFrame {
  KeyFrame(this.at, this.decls, this.ease);
  final double at;
  final Map<String, String> decls;
  final String? ease;
}

class Sheet {
  Sheet(String css) {
    _read(css.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), ''));
  }
  final Map<String, List<Rule>> byId = {}, byClass = {}, byTag = {};
  final List<Rule> rest = [];
  final Map<String, List<KeyFrame>> keyframes = {};
  int _n = 0;

  void _read(String s) {
    var i = 0;
    while (true) {
      final o = s.indexOf('{', i);
      if (o < 0) break;
      final head = s.substring(i, o).trim();
      var d = 1, j = o + 1;
      String? q;
      for (; j < s.length && d > 0; j++) {
        final c = s[j];
        if (q != null) {
          if (c == q) q = null;
        } else if (c == '"' || c == "'") {
          q = c;
        } else if (c == '{') {
          d++;
        } else if (c == '}') {
          d--;
        }
      }
      final body = s.substring(o + 1, j - 1);
      i = j;
      if (head.startsWith('@keyframes')) {
        _frames(head.substring(10).trim(), body);
      } else if (head.startsWith('@media')) {
        continue; // the phone frame is 390 wide, and reduced motion is handled by the app
      } else if (!head.startsWith('@')) {
        _rule(head, body);
      }
    }
  }

  void _rule(String head, String body) {
    final decls = [
      for (final (k, v) in parseDecls(body))
        v.endsWith('!important')
            ? (k, v.substring(0, v.length - 10).trim(), true)
            : (k, v, false),
    ];
    for (final s in parseSelectors(head)) {
      final r = Rule(s, decls, _n++), p = s.parts.last;
      if (p.id != null) {
        (byId[p.id!] ??= []).add(r);
      } else if (p.classes.isNotEmpty) {
        (byClass[p.classes.first] ??= []).add(r);
      } else if (p.tag != null) {
        (byTag[p.tag!] ??= []).add(r);
      } else {
        rest.add(r);
      }
    }
  }

  void _frames(String name, String body) {
    final l = <KeyFrame>[];
    for (final m in RegExp(r'([^{}]+)\{([^}]*)\}').allMatches(body)) {
      final d = <String, String>{};
      String? ease;
      for (final (k, v) in parseDecls(m[2]!)) {
        if (k == 'animation-timing-function') {
          ease = v;
        } else {
          d.addAll(expand(k, v.replaceAll('!important', '')));
        }
      }
      for (final at in m[1]!.split(',')) {
        final t = at.trim();
        l.add(
          KeyFrame(
            t == 'from'
                ? 0
                : t == 'to'
                ? 1
                : double.parse(t.replaceAll('%', '')) / 100,
            d,
            ease,
          ),
        );
      }
    }
    l.sort((a, b) => a.at.compareTo(b.at));
    keyframes[name] = l;
  }

  /// The rules for [e], weakest first. Pseudo elements get their own lists.
  Map<String, List<Rule>> match(El e) {
    final out = <String, List<Rule>>{};
    void look(List<Rule>? l) {
      if (l == null) return;
      for (final r in l) {
        if (r.sel.matchAt(r.sel.parts.length - 1, e, null)) {
          (out[r.sel.pseudo] ??= []).add(r);
        }
      }
    }

    look(rest);
    look(byTag[e.tag]);
    for (final c in e.classes) {
      look(byClass[c]);
    }
    if (e.id.isNotEmpty) look(byId[e.id]);
    for (final l in out.values) {
      l.sort(
        (a, b) => a.sel.spec != b.sel.spec
            ? a.sel.spec - b.sel.spec
            : a.order - b.order,
      );
    }
    return out;
  }
}

// ------------------------------------------------------------------ values

/// A length: pixels and a share of something.
class Len {
  const Len(this.px, [this.pct = 0]) : auto = false, f = null;
  const Len.auto() : px = 0, pct = 0, auto = true, f = null;
  const Len.fn(double Function(double base) this.f)
    : px = 0,
      pct = 1,
      auto = false;
  final double px, pct;
  final bool auto;
  final double Function(double)? f;
  double of(double base) => f != null ? f!(base) : px + pct * base;
  bool get rel => pct != 0;
  static const zero = Len(0);
}

final _num = RegExp(r'^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?');

/// Lengths as calculations over (percent base).
Len parseLen(String s, double em, {double vw = 3.9, double vh = 8.44}) {
  s = s.trim();
  if (s == 'auto' ||
      s == 'none' ||
      s == 'normal' ||
      s.isEmpty ||
      s.contains('-content')) {
    return const Len.auto();
  }
  final m = _num.firstMatch(s);
  if (m != null) {
    final n = double.parse(m[0]!.endsWith('.') ? '${m[0]}0' : m[0]!);
    return switch (s.substring(m.end)) {
      '' || 'px' => Len(n),
      '%' => Len(0, n / 100),
      'em' => Len(n * em),
      'rem' => Len(n * 16),
      'vw' => Len(n * vw),
      'vh' || 'dvh' => Len(n * vh),
      'pt' => Len(n * 4 / 3),
      _ => Len(n),
    };
  }
  final p = s.indexOf('(');
  if (p > 0 && s.endsWith(')')) {
    final fn = s.substring(0, p),
        args = splitTop(s.substring(p + 1, s.length - 1), ',');
    Len one(String x) => _calc(x, em, vw, vh);
    final l = [for (final a in args) one(a)];
    if (fn == 'calc') return l[0];
    final rel = l.any((x) => x.rel);
    double go(double b) {
      final v = [for (final x in l) x.of(b)];
      return switch (fn) {
        'min' => v.reduce(math.min),
        'max' => v.reduce(math.max),
        'clamp' => math.max(v[0], math.min(v[1], v[2])),
        _ => 0,
      };
    }

    return rel ? Len.fn(go) : Len(go(0));
  }
  return const Len.auto();
}

Len _calc(String s, double em, double vw, double vh) {
  // a sum of products of lengths and plain numbers
  final t = <String>[];
  for (final w in splitTop(
    s.replaceAllMapped(RegExp(r'(?<=[\w)%])\s*([*/])\s*'), (m) => ' ${m[1]} '),
    ' ',
  )) {
    t.add(w);
  }
  var i = 0;
  (Len, double?) atom() {
    final w = t[i++];
    if (w.startsWith('(')) {
      return (_calc(w.substring(1, w.length - 1), em, vw, vh), null);
    }
    return (parseLen(w, em, vw: vw, vh: vh), double.tryParse(w));
  }

  Len mul(Len a, double k) =>
      a.f != null ? Len.fn((b) => a.f!(b) * k) : Len(a.px * k, a.pct * k);
  Len term() {
    var (a, n) = atom();
    while (i < t.length && (t[i] == '*' || t[i] == '/')) {
      final div = t[i++] == '/';
      final (b, m) = atom();
      final k = m ?? b.px;
      if (div) {
        a = mul(a, 1 / k);
        n = n == null ? null : n / k;
      } else if (m == null && n != null) {
        a = mul(b, n);
        n = null;
      } else {
        a = mul(a, k);
        n = n == null ? null : n * k;
      }
    }
    return a;
  }

  var r = term();
  while (i < t.length) {
    final neg = t[i++] == '-', b = term(), k = neg ? -1.0 : 1.0, a = r;
    r = a.f != null || b.f != null
        ? Len.fn((x) => a.of(x) + k * b.of(x))
        : Len(a.px + k * b.px, a.pct + k * b.pct);
  }
  return r;
}

const _names = {
  'white': 0xFFFFFFFF,
  'black': 0xFF000000,
  'transparent': 0x00000000,
  'red': 0xFFFF0000,
  'gold': 0xFFFFD700, //
  'gray': 0xFF808080,
  'grey': 0xFF808080,
  'silver': 0xFFC0C0C0,
  'none': 0x00000000,
  'green': 0xFF008000,
  'blue': 0xFF0000FF,
  'yellow': 0xFFFFFF00, 'orange': 0xFFFFA500, 'pink': 0xFFFFC0CB,
};
final _colors = <String, Color>{};
Color parseColor(String s, [Color current = const Color(0xFF000000)]) {
  s = s.trim();
  if (s.toLowerCase() == 'currentcolor') return current;
  final hit = _colors[s];
  if (hit != null) return hit;
  if (_colors.length > 3000) _colors.clear();
  return _colors[s] = _color(s, current);
}

Color _color(String s, Color current) {
  if (s.startsWith('#')) {
    var h = s.substring(1);
    if (h.length == 3 || h.length == 4) {
      h = h.split('').map((c) => c + c).join();
    }
    final v = int.tryParse(h, radix: 16);
    if (v == null) return const Color(0x00000000);
    return h.length == 8
        ? Color((v & 0xff) << 24 | v >> 8)
        : Color(0xFF000000 | v);
  }
  final n = _names[s.toLowerCase()];
  if (n != null) return Color(n);
  if (s.startsWith('rgb')) {
    final a = RegExp(r'[\d.]+%?').allMatches(s).map((m) => m[0]!).toList();
    double v(int i) => double.parse(a[i].replaceAll('%', ''));
    final o = a.length > 3 ? (a[3].endsWith('%') ? v(3) / 100 : v(3)) : 1.0;
    return Color.from(
      alpha: o.clamp(0, 1),
      red: v(0) / 255,
      green: v(1) / 255,
      blue: v(2) / 255,
    );
  }
  if (s.startsWith('hsl')) {
    final a = RegExp(r'-?[\d.]+')
        .allMatches(s)
        .map((m) => double.parse(m[0]!))
        .toList();
    final h = a[0] % 360 / 60,
        sat = a[1] / 100,
        l = a[2] / 100,
        c = (1 - (2 * l - 1).abs()) * sat;
    final x = c * (1 - (h % 2 - 1).abs()), m = l - c / 2;
    final (r, g, b) = switch (h.floor()) {
      0 => (c, x, 0.0),
      1 => (x, c, 0.0),
      2 => (0.0, c, x),
      3 => (0.0, x, c),
      4 => (x, 0.0, c),
      _ => (c, 0.0, x),
    };
    return Color.from(
      alpha: a.length > 3 ? a[3] : 1,
      red: r + m,
      green: g + m,
      blue: b + m,
    );
  }
  if (s.startsWith('color-mix(')) {
    final p = splitTop(s.substring(10, s.length - 1), ','),
        a = words(p[1]),
        b = words(p[2]);
    final k = a.length > 1 ? double.parse(a[1].replaceAll('%', '')) / 100 : .5;
    return Color.lerp(parseColor(b[0], current), parseColor(a[0], current), k)!;
  }
  return const Color(0x00000000);
}

/// A flat transform: x' = a x + c y + e, y' = b x + d y + f.
class Mx {
  const Mx(this.a, this.b, this.c, this.d, this.e, this.f);
  static const id = Mx(1, 0, 0, 1, 0, 0);
  final double a, b, c, d, e, f;
  bool get isId => a == 1 && b == 0 && c == 0 && d == 1 && e == 0 && f == 0;
  Mx operator *(Mx o) => Mx(
    a * o.a + c * o.b,
    b * o.a + d * o.b,
    a * o.c + c * o.d,
    b * o.c + d * o.d, //
    a * o.e + c * o.f + e,
    b * o.e + d * o.f + f,
  );
  (double, double) at(double x, double y) =>
      (a * x + c * y + e, b * x + d * y + f);
  Mx get inverse {
    final k = a * d - b * c;
    if (k == 0) return const Mx(0, 0, 0, 0, -1e9, -1e9);
    return Mx(
      d / k,
      -b / k,
      -c / k,
      a / k,
      (c * f - d * e) / k,
      (b * e - a * f) / k,
    );
  }

  Float64List get m4 =>
      Float64List.fromList([a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, e, f, 0, 1]);
  static Mx move(double x, double y) => Mx(1, 0, 0, 1, x, y);
  static Mx rot(double r) =>
      Mx(math.cos(r), math.sin(r), -math.sin(r), math.cos(r), 0, 0);
}

double parseAngle(String s) {
  final m = _num.firstMatch(s.trim());
  if (m == null) return 0;
  final v = double.parse(m[0]!);
  return s.contains('turn')
      ? v * 2 * math.pi
      : s.contains('rad')
      ? v
      : v * math.pi / 180;
}

final _fnCache = <String, List<(String, List<String>)>>{};
List<(String, List<String>)> parseFns(String s) {
  final hit = _fnCache[s];
  if (hit != null) return hit;
  final l = <(String, List<String>)>[];
  var i = 0;
  while (true) {
    final o = s.indexOf('(', i);
    if (o < 0) break;
    var d = 0, j = o;
    for (; j < s.length; j++) {
      if (s[j] == '(') d++;
      if (s[j] == ')' && --d == 0) break;
    }
    if (j >= s.length) break;
    final body = s.substring(o + 1, j);
    l.add((
      s.substring(i, o).trim().replaceAll(',', ''),
      body.contains(',') ? splitTop(body, ',') : splitTop(body, ' '),
    ));
    i = j + 1;
  }
  if (_fnCache.length > 2000) _fnCache.clear();
  return _fnCache[s] = l;
}

double _n1(String s) => s.endsWith('%')
    ? double.parse(s.substring(0, s.length - 1)) / 100
    : double.tryParse(s) ?? 0;

/// A transform list for a box of [w] x [h].
Mx parseTransform(String s, double w, double h, double em) {
  if (s.isEmpty || s == 'none') return Mx.id;
  var m = Mx.id;
  for (final (n, a) in parseFns(s)) {
    double x(int i, double base) =>
        i < a.length ? parseLen(a[i], em).of(base) : 0;
    m =
        m *
        switch (n) {
          'translate' || 'translate3d' => Mx.move(x(0, w), x(1, h)),
          'translateX' => Mx.move(x(0, w), 0),
          'translateY' => Mx.move(0, x(0, h)),
          'scale' => Mx(_n1(a[0]), 0, 0, _n1(a.length > 1 ? a[1] : a[0]), 0, 0),
          'scaleX' => Mx(_n1(a[0]), 0, 0, 1, 0, 0),
          'scaleY' => Mx(1, 0, 0, _n1(a[0]), 0, 0),
          'rotate' when a.length == 3 =>
            Mx.move(x(1, 0), x(2, 0)) *
                Mx.rot(parseAngle(a[0])) *
                Mx.move(-x(1, 0), -x(2, 0)),
          'rotate' || 'rotateZ' => Mx.rot(parseAngle(a[0])),
          'rotateY' => Mx(math.cos(parseAngle(a[0])), 0, 0, 1, 0, 0),
          'rotateX' => Mx(1, 0, 0, math.cos(parseAngle(a[0])), 0, 0),
          'skewX' => Mx(1, 0, math.tan(parseAngle(a[0])), 1, 0, 0),
          'skewY' => Mx(1, math.tan(parseAngle(a[0])), 0, 1, 0, 0),
          'matrix' => Mx(
            _n1(a[0]),
            _n1(a[1]),
            _n1(a[2]),
            _n1(a[3]),
            _n1(a[4]),
            _n1(a[5]),
          ),
          _ => Mx.id,
        };
  }
  return m;
}

// ------------------------------------------------------------------ an element's style

const _inherited = {
  'color',
  'font-family',
  'font-size',
  'font-weight',
  'font-style',
  'line-height',
  'text-align',
  'letter-spacing', //
  'white-space',
  'text-transform',
  'text-shadow',
  'visibility',
  'pointer-events',
  'overflow-wrap',
  'list-style-type',
  'fill',
  'stroke',
  'stroke-width',
  'stroke-linecap',
  'stroke-linejoin',
  'fill-rule',
  'text-anchor',
  'stroke-dasharray',
  'stroke-dashoffset',
  'fill-opacity',
  'stroke-opacity',
  'font-variant-numeric',
  'cursor',
  'user-select',
  'paint-order',
};

class CS {
  CS(this.decl, this.parent, {this.pseudo = false}) : base = null;

  /// [base] with some values replaced, while it is animated.
  CS.over(CS this.base, this.decl) : parent = base.parent, pseudo = base.pseudo;
  final Map<String, String> decl;
  final CS? parent, base;
  final bool pseudo;
  final Map<Object, Object?> _memo = {};

  /// The value as written, with variables filled in.
  String? raw(String p) {
    final v = decl[p] ?? base?.raw(p);
    if (v == 'inherit') return parent?.raw(p);
    if (v == 'currentcolor' && p == 'color') return parent?.raw(p);
    if (v != null && v != 'unset' && v != 'initial' && v.isNotEmpty) return v;
    if (v != 'initial' && (_inherited.contains(p) || p.startsWith('--'))) {
      return parent?.raw(p);
    }
    return null;
  }

  T memo<T>(Object key, T Function() f) {
    final v = _memo[key];
    if (v != null || _memo.containsKey(key)) return v as T;
    final r = f();
    _memo[key] = r;
    return r;
  }

  String str(String p, String or) => raw(p) ?? or;
  double dbl(String p, double or) {
    final v = raw(p);
    return v == null ? or : _n1(v);
  }

  Len len(String p) => memo(p, () {
    final v = raw(p);
    return v == null ? const Len.auto() : parseLen(v, fontSize);
  });
  Len lenZ(String p) {
    final l = len(p);
    return l.auto ? Len.zero : l;
  }

  Color col(String p, [Color or = const Color(0x00000000)]) =>
      memo((p, 'c'), () {
        final v = raw(p);
        return v == null ? or : parseColor(v, color);
      });

  late final double fontSize = () {
    for (CS? c = this; c != null; c = c.base) {
      final v = c.decl['font-size'];
      if (v == null || v.isEmpty || v == 'inherit') continue;
      final up = parent?.fontSize ?? 16;
      final l = parseLen(v, up);
      return l.auto ? up : l.of(up);
    }
    return parent?.fontSize ?? 16.0;
  }();
  late final Color color = () {
    final v = raw('color');
    return v == null
        ? const Color(0xFFFFFFFF)
        : parseColor(v, parent?.color ?? const Color(0xFFFFFFFF));
  }();

  /// The line height in pixels, or null for the font's own.
  double? get lineHeight => memo('lh', () {
    for (CS? c = this; c != null; c = c.parent) {
      for (CS? b = c; b != null; b = b.base) {
        final v = b.decl['line-height'];
        if (v == null || v.isEmpty || v == 'inherit') continue;
        if (v == 'normal') return null;
        final n = double.tryParse(v);
        return n != null
            ? n * fontSize
            : parseLen(v, c.fontSize).of(c.fontSize);
      }
    }
    return null;
  });

  late final String display = str('display', 'inline');
  late final String position = str('position', 'static');
  bool get positioned => position != 'static';
  bool get abs => position == 'absolute' || position == 'fixed';
  double get opacity => dbl('opacity', 1).clamp(0, 1);
  bool get hidden => raw('visibility') == 'hidden';
  int? get zIndex => memo('z', () {
    final v = raw('z-index');
    return v == null ? null : double.tryParse(v)?.toInt();
  });
  bool get borderBox => !pseudo || raw('box-sizing') == 'border-box';
  double border(int side) => memo(('bw', side), () {
    final s = 'border-${_sides[side]}';
    final st = raw('$s-style');
    if (st == null || st == 'none') return 0.0;
    return lenZ('$s-width').px;
  });
  Len pad(int side) => lenZ('padding-${_sides[side]}');
  Len margin(int side) => raw('margin-${_sides[side]}') == null
      ? Len.zero
      : len('margin-${_sides[side]}');
  Len inset(int side) => len(_sides[side]);
  Color borderColor(int side) => col('border-${_sides[side]}-color', color);
  String borderStyle(int side) => str('border-${_sides[side]}-style', 'none');
  String get overflowX => str('overflow-x', 'visible');
  String get overflowY => str('overflow-y', 'visible');
  bool get clips => overflowX != 'visible' || overflowY != 'visible';
  bool get scrolls => memo(
    'scrolls',
    () =>
        const {'auto', 'scroll'}.contains(overflowX) ||
        const {'auto', 'scroll'}.contains(overflowY),
  );
  bool get hasTransform {
    bool on(String p) {
      final v = raw(p);
      return v != null && v != 'none';
    }

    return on('transform') ||
        on('translate') ||
        on('rotate') ||
        on('scale') ||
        on('offset-path');
  }

  /// Draws its content as one picture, so that z-index inside stays inside.
  bool get context => memo(
    'ctx',
    () =>
        positioned && zIndex != null ||
        position == 'fixed' ||
        opacity < 1 ||
        hasTransform ||
        raw('filter') != null && raw('filter') != 'none' ||
        raw('clip-path') != null ||
        raw('mask') != null ||
        raw('isolation') == 'isolate' ||
        raw('will-change') != null,
  );
  (double, double) radius(int i, double w, double h) {
    final v = raw('border-${_corners[i]}-radius');
    if (v == null) return (0, 0);
    final p = words(v),
        a = parseLen(p[0], fontSize),
        b = p.length > 1 ? parseLen(p[1], fontSize) : a;
    return (a.of(w), b.of(h));
  }

  String get family => memo('fam', () {
    final f = str('font-family', 'Nunito');
    return f.contains('Baloo')
        ? 'Baloo 2'
        : f.contains('mono')
        ? 'monospace'
        : 'Nunito';
  });
  int get weight => memo('wt', () {
    final v = str('font-weight', '400');
    return v == 'bold'
        ? 700
        : v == 'normal'
        ? 400
        : int.tryParse(v) ?? 400;
  });
  bool get nowrap => const {'nowrap', 'pre'}.contains(raw('white-space'));
}

final _var = RegExp(r'var\(');

/// Fills in var(--x, or) from [look].
String fillVars(String v, String? Function(String) look) {
  var guard = 0;
  while (v.contains('var(') && guard++ < 20) {
    final s = v.lastIndexOf(_var);
    var d = 0, j = s + 3;
    for (; j < v.length; j++) {
      if (v[j] == '(') d++;
      if (v[j] == ')' && --d == 0) break;
    }
    final body = v.substring(s + 4, j), c = body.indexOf(',');
    final name = (c < 0 ? body : body.substring(0, c)).trim(),
        or = c < 0 ? '' : body.substring(c + 1).trim();
    v = v.replaceRange(s, math.min(v.length, j + 1), look(name) ?? or);
  }
  return v;
}

/// The values that belong to a tag when no rule says otherwise.
const Map<String, Map<String, String>> tagDefaults = {
  'html': {'display': 'block'},
  'body': {'display': 'block'},
  'div': {'display': 'block'},
  'p': {'display': 'block'},
  'h1': {'display': 'block', 'font-weight': '700', 'font-size': '2em'},
  'h2': {'display': 'block', 'font-weight': '700', 'font-size': '1.5em'},
  'h3': {'display': 'block', 'font-weight': '700', 'font-size': '1.17em'},
  'ul': {
    'display': 'block',
    'margin-top': '16px',
    'margin-bottom': '16px',
    'padding-left': '40px',
    'list-style-type': 'disc',
  },
  'ol': {
    'display': 'block',
    'margin-top': '16px',
    'margin-bottom': '16px',
    'padding-left': '40px',
    'list-style-type': 'decimal',
  },
  'li': {'display': 'list-item'},
  'nav': {'display': 'block'},
  'form': {'display': 'block'},
  'fieldset': {'display': 'block'},
  'legend': {'display': 'block'},
  'details': {'display': 'block'},
  'summary': {'display': 'block'},
  'section': {'display': 'block'},
  'table': {'display': 'table'},
  'thead': {'display': 'table-row-group'},
  'tbody': {'display': 'table-row-group'},
  'tr': {'display': 'table-row'},
  'td': {'display': 'table-cell'},
  'th': {'display': 'table-cell', 'font-weight': '700', 'text-align': 'center'},
  'b': {'font-weight': '700'},
  'strong': {'font-weight': '700'},
  'em': {'font-style': 'italic'},
  'i': {'font-style': 'italic'},
  'u': {'text-decoration': 'underline'},
  's': {'text-decoration': 'line-through'},
  'small': {'font-size': '13px'},
  'sup': {'font-size': '13px', 'vertical-align': 'super'},
  'button': {
    'display': 'inline-block',
    'text-align': 'center',
    'font-size': '13.333px',
    'font-weight': '400',
    'line-height': 'normal', //
    'padding-top': '1px',
    'padding-bottom': '1px',
    'padding-left': '6px',
    'padding-right': '6px',
    'color': '#000',
    'white-space': 'normal', 'letter-spacing': 'normal', 'text-shadow': 'none',
  },
  'input': {
    'display': 'inline-block',
    'font-size': '13.333px',
    'color': '#000',
    'padding-left': '2px',
    'padding-right': '2px',
    'background-color': '#fff',
  },
  'select': {
    'display': 'inline-block',
    'font-size': '13.333px',
    'color': '#000',
  },
  'label': {'display': 'inline'},
  'option': {'display': 'none'},
  'script': {'display': 'none'},
  'style': {'display': 'none'},
  'defs': {'display': 'none'},
  'svg': {'overflow-x': 'hidden', 'overflow-y': 'hidden'},
};
