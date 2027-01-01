/// The small part of JavaScript's behaviour that the generated code relies on.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

typedef Fn = dynamic Function(List<dynamic> args);

/// Where random numbers come from. Tests replace it to get known questions.
double Function() jsRandom = math.Random().nextDouble;

/// Calls from the rules to the app: sounds, messages, saving, drawing.
dynamic Function(String name, List<dynamic> args) jsHook = (_, _) => null;
Fn jsHookFn(String name) =>
    (a) => jsHook(name, a);

/// Something the app provides in place of a browser object.
abstract mixin class JsHost {
  dynamic get(String k);
  void set(String k, dynamic v);
  dynamic call(String name, List<dynamic> a);
  bool has(String k) => get(k) != null;
}

/// The browser's own names (document, setTimeout, localStorage).
dynamic Function(String name) jsHost = (n) =>
    throw UnsupportedError('$n needs the app');
dynamic Function(String name, List<dynamic> a) jsHostNew = (n, a) =>
    throw UnsupportedError('new $n needs the app');

final _props = <String, Map<String, dynamic>>{};

/// The values kept on a function, as in `render.pop = 1`.
Map<String, dynamic> jsProps(String fn) => _props[fn] ??= <String, dynamic>{};

dynamic jsSetRandom(dynamic f) {
  jsRandom = () => jsNum(jsCall(f, const [])).toDouble();
  return f;
}

Future<dynamic> jsAwait(dynamic v) async => v is Future ? await v : v;
dynamic jsPromise(String f, List<dynamic> a) {
  Future<dynamic> one(dynamic v) => v is Future ? v : Future<dynamic>.value(v);
  switch (f) {
    case 'resolve':
      return one(jsArg(a, 0));
    case 'reject':
      return Future<dynamic>.error(jsStr(jsArg(a, 0)));
    case 'all':
      return Future.wait<dynamic>([for (final x in jsIter(a[0])) one(x)]);
    case 'race':
      return Future.any<dynamic>([for (final x in jsIter(a[0])) one(x)]);
  }
  throw UnsupportedError('Promise.$f');
}

Future<dynamic> jsNewPromise(List<dynamic> a) {
  final c = Completer<dynamic>();
  jsCall(a[0], [
    (List<dynamic> x) {
      if (!c.isCompleted) c.complete(jsArg(x, 0));
      return null;
    },
    (List<dynamic> x) {
      if (!c.isCompleted) c.completeError(jsStr(jsArg(x, 0)));
      return null;
    },
  ]);
  return c.future;
}

Map<String, dynamic> jsNewError(List<dynamic> a) => <String, dynamic>{
  'message': jsStr(jsArg(a, 0)),
};
List<dynamic> jsNewArray(List<dynamic> a) => jsArrayFn(a);

Never jsUnknown(String n) => throw UnsupportedError('$n is not ported');

dynamic jsArg(List<dynamic> a, int i) => i < a.length ? a[i] : null;
List<dynamic> jsRest(List<dynamic> a, int i) =>
    i < a.length ? a.sublist(i) : <dynamic>[];
Map<String, dynamic> jsOmit(dynamic o, List<String> keys) => {
  for (final e in (o as Map<String, dynamic>).entries)
    if (!keys.contains(e.key)) e.key: e.value,
};
dynamic jsSeq(List<dynamic> l) => l.last;

bool jsT(dynamic v) => switch (v) {
  null => false,
  final bool b => b,
  final num n => n != 0 && !n.isNaN,
  final String s => s.isNotEmpty,
  _ => true,
};
dynamic jsAnd(dynamic a, dynamic Function() b) => jsT(a) ? b() : a;
dynamic jsOr(dynamic a, dynamic Function() b) => jsT(a) ? a : b();
dynamic jsNullish(dynamic a, dynamic Function() b) => a ?? b();

/// Whole numbers are kept as int, as JavaScript prints them without decimals.
num _n(num v) =>
    v is double && v.isFinite && v == v.truncateToDouble() && v.abs() < 9e15
    ? v.toInt()
    : v;

num jsNum(dynamic v) => switch (v) {
  null => double.nan,
  final num n => n,
  final bool b => b ? 1 : 0,
  final String s => s.trim().isEmpty ? 0 : _n(_parse(s.trim())),
  final DateTime d => d.millisecondsSinceEpoch,
  final List<dynamic> l when l.length == 1 => jsNum(l[0]),
  _ => double.nan,
};
num _parse(String s) =>
    RegExp(r'^[+-]?(\d+\.?\d*|\.\d+)(e[+-]?\d+)?$').hasMatch(s)
    ? num.parse(s.endsWith('.') ? '${s}0' : s)
    : double.nan;

String jsStr(dynamic v) => switch (v) {
  null => 'undefined',
  final String s => s,
  final double d =>
    d.isNaN
        ? 'NaN'
        : d.isInfinite
        ? (d > 0 ? 'Infinity' : '-Infinity')
        : _n(d).toString(),
  final List<dynamic> l => l.map((e) => e == null ? '' : jsStr(e)).join(','),
  final Map<dynamic, dynamic> _ => '[object Object]',
  _ => v.toString(),
};

dynamic jsAdd(dynamic a, dynamic b) {
  if (a is num && b is num) return _n(a + b);
  if (a is String || b is String || a is List || b is List) {
    return jsStr(a) + jsStr(b);
  }
  return _n(jsNum(a) + jsNum(b));
}

num jsSub(dynamic a, dynamic b) => _n(jsNum(a) - jsNum(b));
num jsMul(dynamic a, dynamic b) => _n(jsNum(a) * jsNum(b));
num jsDiv(dynamic a, dynamic b) => _n(jsNum(a) / jsNum(b));
num jsMod(dynamic a, dynamic b) {
  final y = jsNum(b);
  return y == 0 ? double.nan : _n(jsNum(a).remainder(y));
}

num jsPow(dynamic a, dynamic b) => _n(math.pow(jsNum(a), jsNum(b)));
num jsNeg(dynamic a) => _n(-jsNum(a));
int _i32(dynamic v) {
  final n = jsNum(v);
  return n.isNaN || n.isInfinite ? 0 : n.toInt().toSigned(32);
}

int jsBitOr(dynamic a, dynamic b) => (_i32(a) | _i32(b)).toSigned(32);
int jsBitAnd(dynamic a, dynamic b) => (_i32(a) & _i32(b)).toSigned(32);
int jsBitXor(dynamic a, dynamic b) => (_i32(a) ^ _i32(b)).toSigned(32);
int jsShl(dynamic a, dynamic b) => (_i32(a) << (_i32(b) & 31)).toSigned(32);
int jsShr(dynamic a, dynamic b) => _i32(a) >> (_i32(b) & 31);
int jsUshr(dynamic a, dynamic b) => _i32(a).toUnsigned(32) >> (_i32(b) & 31);

bool _cmp(dynamic a, dynamic b, bool Function(num) f) {
  if (a is String && b is String) return f(a.compareTo(b));
  final x = jsNum(a), y = jsNum(b);
  if (x.isNaN || y.isNaN) return false;
  return f(
    x < y
        ? -1
        : x > y
        ? 1
        : 0,
  );
}

bool jsLt(dynamic a, dynamic b) => _cmp(a, b, (c) => c < 0);
bool jsGt(dynamic a, dynamic b) => _cmp(a, b, (c) => c > 0);
bool jsLe(dynamic a, dynamic b) => _cmp(a, b, (c) => c <= 0);
bool jsGe(dynamic a, dynamic b) => _cmp(a, b, (c) => c >= 0);
bool jsEq(dynamic a, dynamic b) =>
    a is num || a is String || a is bool ? a == b : identical(a, b);
bool jsLoose(dynamic a, dynamic b) {
  if (a == null || b == null) return a == null && b == null;
  if (a.runtimeType != b.runtimeType && a is! Map && b is! Map) {
    return jsNum(a) == jsNum(b);
  }
  return jsEq(a, b);
}

bool jsIn(dynamic k, dynamic o) => switch (o) {
  final JsHost h => h.has(jsStr(k)),
  final List<dynamic> l => jsNum(k) < l.length,
  _ => (o as Map).containsKey(jsStr(k)),
};
String jsTypeof(dynamic v) => switch (v) {
  null => 'undefined',
  num _ => 'number',
  String _ => 'string',
  bool _ => 'boolean',
  Function _ => 'function',
  _ => 'object',
};

dynamic jsOptGet(dynamic o, dynamic k) => o == null ? null : jsGet(o, k);

dynamic jsGet(dynamic o, dynamic k) {
  switch (o) {
    case final JsHost h:
      return h.get(jsStr(k));
    case final Map<String, dynamic> m:
      return m[k is String ? k : jsStr(k)];
    case final List<dynamic> l:
      if (k == 'length') return l.length;
      final i = k is num ? k : num.tryParse(jsStr(k));
      return i is int && i >= 0 && i < l.length ? l[i] : null;
    case final String s:
      if (k == 'length') return s.length;
      final i = k is num ? k : num.tryParse(jsStr(k));
      return i is int && i >= 0 && i < s.length ? s[i] : null;
    case final Set<dynamic> s:
      return k == 'size' ? s.length : null;
    case final JsMap m:
      return k == 'size' ? m.m.length : null;
    case null:
      throw StateError('Cannot read $k of undefined');
  }
  return null;
}

dynamic jsSet(dynamic o, dynamic k, dynamic v) {
  if (o is JsHost) {
    o.set(jsStr(k), v);
    return v;
  }
  if (o is List) {
    if (k == 'length') {
      o.length = (v as num).toInt();
      return v;
    }
    final i = jsNum(k).toInt();
    while (o.length <= i) {
      o.add(null);
    }
    o[i] = v;
  } else {
    (o as Map<String, dynamic>)[jsStr(k)] = v;
  }
  return v;
}

bool jsDelete(dynamic o, dynamic k) {
  if (o is JsHost) {
    o.call('delete', [k]);
  } else {
    (o as Map).remove(jsStr(k));
  }
  return true;
}

Iterable<dynamic> _iter(dynamic v) => switch (v) {
  null => throw StateError('undefined is not iterable'),
  final Iterable<dynamic> i => i,
  final String s => s.runes.map(String.fromCharCode),
  final Map<dynamic, dynamic> m => m.entries.map(
    (e) => <dynamic>[e.key, e.value],
  ),
  _ => throw StateError('$v is not iterable'),
};
List<dynamic> jsIter(dynamic v) =>
    v is List<dynamic> ? v : List<dynamic>.of(_iter(v));
Map<String, dynamic> jsObj(dynamic v) => switch (v) {
  final Map<String, dynamic> m => m,
  final List<dynamic> l => {for (var i = 0; i < l.length; i++) '$i': l[i]},
  _ => const {},
};

dynamic jsCall(dynamic f, List<dynamic> a) => (f as Fn)(a);

// Numbers as keys come first, smallest first, as in JavaScript.
List<String> _keys(dynamic o) {
  if (o is List) return [for (var i = 0; i < o.length; i++) '$i'];
  final k = jsObj(o).keys.toList(), n = <String>[];
  for (final x in k) {
    final v = int.tryParse(x);
    if (v != null && v >= 0 && '$v' == x) n.add(x);
  }
  if (n.isEmpty) return k;
  n.sort((a, b) => int.parse(a) - int.parse(b));
  return [...n, ...k.where((x) => !n.contains(x))];
}

dynamic jsObject(String f, List<dynamic> a) {
  final o = jsArg(a, 0);
  switch (f) {
    case 'keys':
      return List<dynamic>.of(_keys(o));
    case 'values':
      return <dynamic>[for (final k in _keys(o)) jsGet(o, k)];
    case 'entries':
      return <dynamic>[
        for (final k in _keys(o)) <dynamic>[k, jsGet(o, k)],
      ];
    case 'assign':
      for (final x in a.skip(1)) {
        (o as Map<String, dynamic>).addAll(jsObj(x));
      }
      return o;
    case 'fromEntries':
      return <String, dynamic>{
        for (final e in jsIter(o)) jsStr(jsGet(e, 0)): jsGet(e, 1),
      };
  }
  throw UnsupportedError('Object.$f');
}

dynamic jsArray(String f, List<dynamic> a) {
  final o = jsArg(a, 0);
  switch (f) {
    case 'isArray':
      return o is List;
    case 'from':
      final l = o is Map<String, dynamic>
          ? List<dynamic>.filled(
              jsNum(o['length']).toInt(),
              null,
              growable: true,
            )
          : List<dynamic>.of(_iter(o));
      return a.length < 2
          ? l
          : <dynamic>[
              for (var i = 0; i < l.length; i++) jsCall(a[1], [l[i], i]),
            ];
  }
  throw UnsupportedError('Array.$f');
}

List<dynamic> jsArrayFn(List<dynamic> a) =>
    List<dynamic>.filled(jsNum(a[0]).toInt(), null, growable: true);
String jsStringFn(List<dynamic> a) => jsStr(jsArg(a, 0));
num jsNumberFn(List<dynamic> a) => jsNum(jsArg(a, 0));
bool jsBooleanFn(List<dynamic> a) => jsT(jsArg(a, 0));
bool jsIsNaNFn(List<dynamic> a) => jsNum(jsArg(a, 0)).isNaN;
num jsParseIntFn(List<dynamic> a) {
  final m = RegExp(r'^\s*([+-]?\d+)').firstMatch(jsStr(jsArg(a, 0)));
  return m == null ? double.nan : int.parse(m[1]!);
}

num jsParseFloatFn(List<dynamic> a) {
  final m = RegExp(r'^\s*([+-]?(\d+\.?\d*|\.\d+))')
      .firstMatch(jsStr(jsArg(a, 0)));
  return m == null ? double.nan : _n(_parse(m[1]!));
}

dynamic jsNumber(String f, List<dynamic> a) => switch (f) {
  'isInteger' => a[0] is int,
  'isFinite' => a[0] is num && (a[0] as num).isFinite,
  'isNaN' => a[0] is num && (a[0] as num).isNaN,
  _ => throw UnsupportedError('Number.$f'),
};
dynamic jsString(String f, List<dynamic> a) =>
    String.fromCharCodes(a.map((x) => jsNum(x).toInt()));
dynamic jsDate(String f, List<dynamic> a) {
  int n(int i, int other) => i < a.length ? jsNum(a[i]).toInt() : other;
  return f == 'UTC'
      ? DateTime.utc(
          n(0, 1970),
          n(1, 0) + 1,
          n(2, 1),
          n(3, 0),
          n(4, 0),
          n(5, 0),
        ).millisecondsSinceEpoch
      : DateTime.now().millisecondsSinceEpoch;
}

dynamic jsMath(String f, [List<dynamic>? args]) {
  if (args == null) {
    return f == 'PI' ? math.pi : (List<dynamic> a) => jsMath(f, a);
  }
  num x(int i) => jsNum(jsArg(args, i));
  switch (f) {
    case 'random':
      return jsRandom();
    case 'floor':
      final v = x(0);
      return v.isFinite ? v.floor() : v;
    case 'ceil':
      final v = x(0);
      return v.isFinite ? v.ceil() : v;
    case 'trunc':
      final v = x(0);
      return v.isFinite ? v.truncate() : v;
    case 'round':
      final v = x(0);
      return v.isFinite ? (v + .5).floor() : v;
    case 'abs':
      return x(0).abs();
    case 'sign':
      return x(0).sign.toInt();
    case 'min':
    case 'max':
      num r = f == 'min' ? double.infinity : double.negativeInfinity;
      for (var i = 0; i < args.length; i++) {
        final v = x(i);
        if (v.isNaN) return v;
        if (f == 'min' ? v < r : v > r) r = v;
      }
      return r;
    case 'hypot':
      return _n(
        math.sqrt(args.fold<double>(0, (s, v) => s + jsNum(v) * jsNum(v))),
      );
    case 'sin':
      return _n(math.sin(x(0)));
    case 'cos':
      return _n(math.cos(x(0)));
    case 'atan2':
      return _n(math.atan2(x(0), x(1)));
    case 'tan':
      return _n(math.tan(x(0)));
    case 'atan':
      return _n(math.atan(x(0)));
    case 'asin':
      return _n(math.asin(x(0)));
    case 'acos':
      return _n(math.acos(x(0)));
    case 'exp':
      return _n(math.exp(x(0)));
    case 'log':
      return _n(math.log(x(0)));
    case 'log2':
      return _n(math.log(x(0)) / math.ln2);
    case 'cbrt':
      return _n(math.pow(x(0).abs(), 1 / 3) * x(0).sign);
    case 'imul':
      return (BigInt.from(_i32(x(0))) * BigInt.from(_i32(x(1))))
          .toSigned(32)
          .toInt();
    case 'sqrt':
      return _n(math.sqrt(x(0)));
    case 'pow':
      return jsPow(x(0), x(1));
  }
  throw UnsupportedError('Math.$f');
}

Object? _plain(dynamic v) => switch (v) {
  final Map<dynamic, dynamic> m => {
    for (final k in _keys(m))
      if (m[k] is! Function && m[k] != null) k: _plain(m[k]),
  },
  final Iterable<dynamic> l => [
    for (final x in l) x is Function ? null : _plain(x),
  ],
  final double d when !d.isFinite => null,
  _ => v,
};
dynamic jsJSON(String f, List<dynamic> a) {
  if (f == 'parse') return jsParseJson(jsStr(a[0]));
  final rep = jsArg(a, 1);
  if (rep != null) _visit(rep as Fn, '', a[0]);
  return jsonEncode(_plain(a[0]));
}

void _visit(Fn f, String k, dynamic v) {
  final x = f([k, v]);
  if (x is Map<String, dynamic>) x.forEach((k, v) => _visit(f, k, v));
  if (x is List) {
    for (final v in x) {
      _visit(f, '', v);
    }
  }
}

/// Decodes JSON to growable lists and `Map<String, dynamic>`.
dynamic jsParseJson(String s) => jsonDecode(s);

Set<dynamic> jsNewSet(List<dynamic> a) =>
    a.isEmpty || a[0] == null ? <dynamic>{} : Set<dynamic>.of(_iter(a[0]));
final _clock = Stopwatch()..start();

/// The clock behind performance.now(). Tests put in their own.
int Function() jsNow = () => _clock.elapsedMilliseconds;

/// A map whose keys are objects.
class JsMap {
  final Map<dynamic, dynamic> m = Map.identity();
}

JsMap jsNewWeakMap(List<dynamic> a) => JsMap();
JsMap jsNewMap(List<dynamic> a) {
  final r = JsMap();
  if (a.isNotEmpty && a[0] != null) {
    for (final e in _iter(a[0])) {
      r.m[jsGet(e, 0)] = jsGet(e, 1);
    }
  }
  return r;
}

DateTime jsNewDate(List<dynamic> a) => switch (a.length) {
  0 => DateTime.now(),
  1 =>
    a[0] is num
        ? DateTime.fromMillisecondsSinceEpoch(jsNum(a[0]).toInt())
        : DateTime.parse(jsStr(a[0])),
  _ => DateTime(
    jsNum(a[0]).toInt(),
    jsNum(a[1]).toInt() + 1,
    a.length > 2 ? jsNum(a[2]).toInt() : 1,
    a.length > 3 ? jsNum(a[3]).toInt() : 0,
  ),
};

class JsRegExp {
  JsRegExp(String source, String flags)
    : re = RegExp(
        source,
        caseSensitive: !flags.contains('i'),
        multiLine: flags.contains('m'),
        unicode: flags.contains('u'),
      ),
      global = flags.contains('g');
  final RegExp re;
  final bool global;
}

final _res = <String, JsRegExp>{};
JsRegExp jsRe(String source, String flags) =>
    _res['$flags/$source'] ??= JsRegExp(source, flags);
JsRegExp jsNewRegExp(List<dynamic> a) =>
    JsRegExp(jsStr(a[0]), a.length > 1 ? jsStr(a[1]) : '');

List<dynamic>? _match(Match? m) =>
    m == null ? null : <dynamic>[for (var i = 0; i <= m.groupCount; i++) m[i]];

String _replace(String s, dynamic pat, dynamic by, bool all) {
  String one(Match m) {
    if (by is Function) return jsStr(jsCall(by, [..._match(m)!, m.start, s]));
    return jsStr(by).replaceAllMapped(RegExp(r'\$(\$|&|\d)'), (x) {
      final k = x[1]!;
      if (k == r'$') return r'$';
      final g = k == '&' ? 0 : int.parse(k);
      return g <= m.groupCount ? m[g] ?? '' : x[0]!;
    });
  }

  final p = pat is JsRegExp ? pat.re : jsStr(pat);
  if (all || pat is JsRegExp && pat.global) return s.replaceAllMapped(p, one);
  final m = p.allMatches(s).firstOrNull;
  return m == null ? s : s.replaceRange(m.start, m.end, one(m));
}

void _sort(List<dynamic> l, dynamic f) {
  int c(dynamic a, dynamic b) {
    if (f == null) return jsStr(a).compareTo(jsStr(b));
    final v = jsNum(jsCall(f, [a, b]));
    return v.isNaN || v == 0
        ? 0
        : v < 0
        ? -1
        : 1;
  }

  // a stable sort, as JavaScript has
  final idx = [for (var i = 0; i < l.length; i++) (i, l[i])];
  idx.sort((a, b) {
    final r = c(a.$2, b.$2);
    return r != 0 ? r : a.$1 - b.$1;
  });
  for (var i = 0; i < l.length; i++) {
    l[i] = idx[i].$2;
  }
}

int _at(dynamic v, int len, int or) {
  if (v == null) return or;
  final n = jsNum(v);
  if (n.isNaN) return 0;
  if (n.isInfinite) return n < 0 ? 0 : len;
  return n < 0 ? math.max(0, len + n.toInt()) : math.min(len, n.toInt());
}

dynamic jsInvoke(dynamic o, dynamic name, List<dynamic> a, [bool opt = false]) {
  final n = name is String ? name : jsStr(name);
  dynamic arg(int i) => jsArg(a, i);
  if (o is JsHost) {
    if (opt && !o.has(n)) return null;
    return o.call(n, a);
  }
  if (o is Future) {
    final f = a.isEmpty ? null : a[0];
    switch (n) {
      case 'then':
        final r = o.then<dynamic>((v) => f == null ? v : jsCall(f, [v]));
        return a.length > 1 ? r.catchError((e) => jsCall(a[1], [e])) : r;
      case 'catch':
        return o
            .then<dynamic>((v) => v)
            .catchError((Object e) => jsCall(f, [e]));
      case 'finally':
        return o
            .then<dynamic>((v) => v)
            .whenComplete(() => jsCall(f, const []));
    }
  }
  if (name is num) return jsCall(jsGet(o, name), a);
  if (o is List<dynamic>) {
    bool t(int i, [dynamic f]) => jsT(jsCall(f ?? a[0], [o[i], i, o]));
    switch (n) {
      case 'map':
        return <dynamic>[
          for (var i = 0; i < o.length; i++) jsCall(a[0], [o[i], i, o]),
        ];
      case 'forEach':
        for (var i = 0; i < o.length; i++) {
          jsCall(a[0], [o[i], i, o]);
        }
        return null;
      case 'filter':
        return <dynamic>[
          for (var i = 0; i < o.length; i++)
            if (t(i, a[0] is Fn ? a[0] : jsBooleanFn)) o[i],
        ];
      case 'find':
        for (var i = 0; i < o.length; i++) {
          if (t(i)) return o[i];
        }
        return null;
      case 'findIndex':
        for (var i = 0; i < o.length; i++) {
          if (t(i)) return i;
        }
        return -1;
      case 'some':
        for (var i = 0; i < o.length; i++) {
          if (t(i)) return true;
        }
        return false;
      case 'every':
        for (var i = 0; i < o.length; i++) {
          if (!t(i)) return false;
        }
        return true;
      case 'flatMap':
        return <dynamic>[
          for (var i = 0; i < o.length; i++)
            ...switch (jsCall(a[0], [o[i], i, o])) {
              final List<dynamic> l => l,
              final dynamic v => [v],
            },
        ];
      case 'flat':
        return <dynamic>[
          for (final x in o)
            if (x is List) ...x else x,
        ];
      case 'reduce':
        var i = 0;
        dynamic r;
        if (a.length > 1) {
          r = a[1];
        } else {
          r = o[i++];
        }
        for (; i < o.length; i++) {
          r = jsCall(a[0], [r, o[i], i, o]);
        }
        return r;
      case 'push':
        o.addAll(a);
        return o.length;
      case 'pop':
        return o.isEmpty ? null : o.removeLast();
      case 'shift':
        return o.isEmpty ? null : o.removeAt(0);
      case 'unshift':
        o.insertAll(0, a);
        return o.length;
      case 'splice':
        final s = _at(arg(0), o.length, 0),
            c = a.length < 2
                ? o.length - s
                : math.max(0, math.min(o.length - s, jsNum(a[1]).toInt())),
            r = List<dynamic>.of(o.getRange(s, s + c));
        o.replaceRange(s, s + c, a.length > 2 ? a.sublist(2) : const []);
        return r;
      case 'slice':
        final s = _at(arg(0), o.length, 0), e = _at(arg(1), o.length, o.length);
        return s < e ? o.sublist(s, e) : <dynamic>[];
      case 'concat':
        return <dynamic>[
          ...o,
          for (final x in a)
            if (x is List) ...x else x,
        ];
      case 'join':
        return o
            .map((e) => e == null ? '' : jsStr(e))
            .join(a.isEmpty ? ',' : jsStr(a[0]));
      case 'includes':
        return o.any((e) => jsEq(e, a[0]));
      case 'indexOf':
        return o.indexWhere((e) => jsEq(e, a[0]));
      case 'lastIndexOf':
        return o.lastIndexWhere((e) => jsEq(e, a[0]));
      case 'reverse':
        final r = o.reversed.toList();
        o.setAll(0, r);
        return o;
      case 'fill':
        o.fillRange(
          _at(arg(1), o.length, 0),
          _at(arg(2), o.length, o.length),
          a[0],
        );
        return o;
      case 'sort':
        _sort(o, arg(0));
        return o;
      case 'keys':
        return <dynamic>[for (var i = 0; i < o.length; i++) i];
      case 'entries':
        return <dynamic>[
          for (var i = 0; i < o.length; i++) <dynamic>[i, o[i]],
        ];
      case 'at':
        final i = jsNum(a[0]).toInt(), j = i < 0 ? o.length + i : i;
        return j >= 0 && j < o.length ? o[j] : null;
      case 'toString':
        return jsStr(o);
    }
  } else if (o is String) {
    switch (n) {
      case 'split':
        final p = arg(0);
        if (p == null) return <dynamic>[o];
        if (p is JsRegExp) return List<dynamic>.of(o.split(p.re));
        if (p == '') return List<dynamic>.of(o.split(''));
        return List<dynamic>.of(o.split(jsStr(p)));
      case 'replace':
        return _replace(o, a[0], arg(1), false);
      case 'replaceAll':
        return _replace(o, a[0], arg(1), true);
      case 'match':
        final r = a[0] as JsRegExp;
        if (!r.global) return _match(r.re.firstMatch(o));
        final l = <dynamic>[for (final m in r.re.allMatches(o)) m[0]];
        return l.isEmpty ? null : l;
      case 'matchAll':
        return <dynamic>[
          for (final m in (a[0] as JsRegExp).re.allMatches(o)) _match(m),
        ];
      case 'includes':
        return o.contains(jsStr(a[0]));
      case 'startsWith':
        return o.startsWith(jsStr(a[0]));
      case 'endsWith':
        return o.endsWith(jsStr(a[0]));
      case 'indexOf':
        return o.indexOf(jsStr(a[0]));
      case 'slice':
        final s = _at(arg(0), o.length, 0), e = _at(arg(1), o.length, o.length);
        return s < e ? o.substring(s, e) : '';
      case 'substring':
        final s = jsNum(a[0]).toInt().clamp(0, o.length),
            e = a.length < 2
                ? o.length
                : jsNum(a[1]).toInt().clamp(0, o.length);
        return s < e ? o.substring(s, e) : o.substring(e, s);
      case 'toLowerCase':
        return o.toLowerCase();
      case 'toUpperCase':
        return o.toUpperCase();
      case 'trim':
        return o.trim();
      case 'trimStart':
        return o.trimLeft();
      case 'trimEnd':
        return o.trimRight();
      case 'repeat':
        return o * jsNum(a[0]).toInt();
      case 'padStart':
        return o.padLeft(jsNum(a[0]).toInt(), a.length > 1 ? jsStr(a[1]) : ' ');
      case 'charAt':
        return jsGet(o, a[0]) ?? '';
      case 'charCodeAt':
        return o.codeUnitAt(a.isEmpty ? 0 : jsNum(a[0]).toInt());
      case 'localeCompare':
        return o.compareTo(jsStr(a[0]));
      case 'toString':
        return o;
    }
  } else if (o is num) {
    switch (n) {
      case 'toFixed':
        return o.toStringAsFixed(a.isEmpty ? 0 : jsNum(a[0]).toInt());
      case 'toString':
        return jsStr(o);
      case 'toLocaleString':
        return jsStr(o);
    }
  } else if (o is JsRegExp) {
    if (n == 'test') return o.re.hasMatch(jsStr(a[0]));
    if (n == 'exec') return _match(o.re.firstMatch(jsStr(a[0])));
  } else if (o is Set<dynamic>) {
    switch (n) {
      case 'has':
        return o.contains(a[0]);
      case 'add':
        o.add(a[0]);
        return o;
      case 'delete':
        return o.remove(a[0]);
      case 'forEach':
        for (final x in o.toList()) {
          jsCall(a[0], [x]);
        }
        return null;
    }
  } else if (o is JsMap) {
    switch (n) {
      case 'get':
        return o.m[a[0]];
      case 'has':
        return o.m.containsKey(a[0]);
      case 'set':
        o.m[a[0]] = a[1];
        return o;
    }
  } else if (o is DateTime) {
    switch (n) {
      case 'getTime':
        return o.millisecondsSinceEpoch;
      case 'getDay':
        return o.weekday % 7;
      case 'getDate':
        return o.day;
      case 'getMonth':
        return o.month - 1;
      case 'getFullYear':
        return o.year;
      case 'getHours':
        return o.hour;
      case 'getMinutes':
        return o.minute;
      case 'getTimezoneOffset':
        return -o.timeZoneOffset.inMinutes;
    }
  } else if (o is Map<String, dynamic>) {
    final f = o[n];
    if (f is Fn) return f(a);
    if (n == 'hasOwnProperty') return o.containsKey(jsStr(a[0]));
    if (f == null && opt) return null;
  } else if (o == null && opt) {
    return null;
  }
  throw UnsupportedError('${jsTypeof(o)}.$n(${a.length})');
}
