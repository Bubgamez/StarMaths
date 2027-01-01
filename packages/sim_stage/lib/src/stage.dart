/// The page: keeps styles, places and movement up to date, and sends touches
/// to the script.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:sim_core/js.dart';

import 'anim.dart';
import 'canvas.dart';
import 'css.dart';
import 'dom.dart';
import 'images.dart';
import 'layout.dart';
import 'paint.dart';
import 'svg.dart';

/// Changes to these only need a new drawing.
bool _paintOnly(String p) =>
    const {
      'transform',
      'opacity',
      'translate',
      'rotate',
      'scale',
      'filter',
      'box-shadow',
      'z-index',
      'visibility',
      'pointer-events', //
      'cursor',
      'transform-origin',
      'clip-path',
      'offset-distance',
      'offset-path',
      'offset-rotate',
      'animation',
      'transition',
      'will-change',
      'fill',
      'stroke',
      'stroke-width',
      'stroke-dashoffset',
      'stroke-dasharray',
      'mask',
      'touch-action',
      'user-select',
      'object-fit',
    }.contains(p) ||
    p.startsWith('background') ||
    p.startsWith('outline') ||
    p.startsWith('animation') ||
    p.startsWith('transition') ||
    p.startsWith('--') ||
    p.startsWith('border-') && (p.endsWith('color') || p.endsWith('radius'));
const _places = {'left', 'top', 'right', 'bottom'};
const _inheritedText = {
  'color',
  'font-family',
  'font-size',
  'font-weight',
  'font-style',
  'line-height',
  'text-align',
  'letter-spacing',
  'white-space', //
  'text-transform',
  'text-shadow',
  'visibility',
  'pointer-events',
  'overflow-wrap',
  'list-style-type',
  'fill',
  'stroke',
  'stroke-width',
  'stroke-linecap', 'stroke-linejoin', 'font-variant-numeric',
};

class Stage {
  Stage(String css, {required this.images, this.width = 390, this.height = 844})
    : sheet = Sheet(css) {
    root = RootEl(this);
    layout = Layout(images, height);
    painter = Painter(images, () => now);
  }
  final Sheet sheet;
  final ImageStore images;
  final double width, height;
  late final RootEl root;
  late final Layout layout;
  late final Painter painter;

  /// Asks the widget for a new frame.
  void Function() onDirty = () {};

  /// Something the widget has to show itself, such as a list to pick from.
  void Function(El select)? onSelect;
  void Function()? onFocus;
  void Function(Object error, StackTrace stack)? onError;

  double get now => jsNow().toDouble();
  bool _styleAll = true, _layoutDirty = true;
  final Set<El> _inline = {};
  final Set<El> _animated = {};
  final List<(int, dynamic)> _raf = [];
  int _rafId = 0, _timerId = 0;
  final Map<int, Timer> _timers = {};
  El? captured, focused;
  final List<(String, dynamic, bool)> docListeners = [];

  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _timers.clear();
  }

  // ---------------------------------------------------------------- what changed
  void repaint() => onDirty();
  final Set<Watcher> _watchers = {};
  void _noted(El e, String what) {
    for (final w in _watchers) {
      w._note(e, what);
    }
  }

  void treeChanged(El e) {
    _noted(e, 'childList');
    _ids = null;
    _styleAll = true;
    _dirtyBox(e);
    onDirty();
  }

  void textChanged(El e) {
    _noted(e, 'childList');
    _dirtyBox(e);
    onDirty();
  }

  void valueChanged(El e) => onDirty();
  void attrChanged(El e, String k) {
    _noted(e, k);
    if (k == 'id') _ids = null;
    if (k == 'class' ||
        k == 'id' ||
        k == 'disabled' ||
        k == 'hidden' ||
        k == 'open' ||
        k.startsWith('data-')) {
      _styleAll = true;
    }
    if (!e.isSvg || e.tag == 'svg') {
      if (k == 'src' ||
          k == 'width' ||
          k == 'height' ||
          k == 'open' ||
          k == 'viewbox') {
        _dirtyBox(e);
      }
    } else {
      _styleAll = true;
    }
    onDirty();
  }

  void inlineChanged(El e) {
    _noted(e, 'style');
    _inline.add(e);
    onDirty();
  }

  void _dirtyBox(El e) {
    for (El? p = e; p != null; p = p.parent) {
      p.boxStale = true;
      p.box?.dirty = true;
    }
    _layoutDirty = true;
  }

  void gone(El e) {
    _ids = null;
    void one(El x) {
      _animated.remove(x);
      _inline.remove(x);
      x.anims = null;
      x.sig.clear();
      x.boxStale = true;
      x.cs = x.live = x.csBefore = x.csAfter = x.liveBefore = x.liveAfter =
          null;
      x.box = x.boxBefore = x.boxAfter = null;
      if (identical(focused, x)) {
        focused = null;
        onFocus?.call();
      }
    }

    one(e);
    e.all.forEach(one);
  }

  /// A new picture may change how big its box is.
  void pictureReady(bool size) {
    if (size) {
      for (final e in root.all) {
        if (e.tag == 'img') _dirtyBox(e);
      }
    }
    onDirty();
  }

  // ---------------------------------------------------------------- styles
  Map<String, String> _decls(
    El e,
    List<Rule>? rules,
    CS? up, {
    bool pseudo = false,
  }) {
    final l = <(String, String)>[], strong = <(String, String)>[];
    final d = <String, String>{};
    if (!pseudo) {
      final t = tagDefaults[e.tag];
      if (t != null) d.addAll(t);
      if (e.isSvg) d.addAll(svgAttrs(e));
    }
    for (final r in rules ?? const <Rule>[]) {
      for (final (k, v, imp) in r.decls) {
        (imp ? strong : l).add((k, v));
      }
    }
    if (!pseudo) {
      for (final x in e.style.entries) {
        x.value.endsWith('!important')
            ? strong.add((
                x.key,
                x.value.substring(0, x.value.length - 10).trim(),
              ))
            : l.add((x.key, x.value));
      }
    }
    if (strong.isNotEmpty) l.addAll(strong);
    for (final (k, v) in l) {
      if (k.startsWith('--')) {
        d[k] = v.contains('var(') ? fillVars(v, (n) => up?.raw(n)) : v;
      }
    }
    for (final (k, v) in l) {
      if (k.startsWith('--')) continue;
      final x = v.contains('var(') ? fillVars(v, (n) => d[n] ?? up?.raw(n)) : v;
      final m = expand(k, x);
      if (m.length == 1) {
        d[k] = x;
      } else {
        d.addAll(m);
      }
    }
    if (!pseudo && e.attrs.containsKey('hidden')) d['display'] = 'none';
    return d;
  }

  static Set<String> _diff(Map<String, String> a, Map<String, String> b) {
    final o = <String>{};
    for (final e in a.entries) {
      if (b[e.key] != e.value) o.add(e.key);
    }
    for (final k in b.keys) {
      if (!a.containsKey(k)) o.add(k);
    }
    return o;
  }

  void _style(El e, CS? up, bool force, bool deep) {
    final m = sheet.match(e), d = _decls(e, m[''], up);
    final old = e.cs;
    var ch = const <String>{};
    if (old == null) {
      e.cs = e.live = CS(d, up);
      _dirtyBox(e);
    } else {
      ch = _diff(old.decl, d);
      if (ch.isNotEmpty || force) {
        e.cs = CS(d, up);
        _changedStyle(e, old, e.cs!, ch, force);
        e.live = e.cs;
        if (e.box != null) e.box!.cs = e.cs!;
      }
    }
    final pass =
        old == null ||
        force ||
        ch.any((k) => k.startsWith('--') || _inheritedText.contains(k));
    _startAnims(e, '', e.cs!);
    _pseudo(e, 'before', m['before'], pass);
    _pseudo(e, 'after', m['after'], pass);
    if (deep || pass) {
      for (final c in e.els) {
        _style(c, e.cs, pass, deep);
      }
    }
  }

  void _pseudo(El e, String which, List<Rule>? rules, bool pass) {
    final before = which == 'before', old = before ? e.csBefore : e.csAfter;
    CS? n;
    if (rules != null) {
      final d = _decls(e, rules, e.cs, pseudo: true);
      if (d['content'] != null &&
          d['content'] != 'none' &&
          d['display'] != 'none') {
        n = CS(d, e.cs, pseudo: true);
      }
    }
    if (n == null && old == null) return;
    if (n != null && old != null) {
      final ch = _diff(old.decl, n.decl);
      if (ch.isEmpty && !pass) return;
      if (!ch.every(_paintOnly) || pass) _dirtyBox(e);
    } else {
      _dirtyBox(e);
    }
    if (before) {
      e
        ..csBefore = n
        ..liveBefore = n;
      if (n != null) e.boxBefore?.cs = n;
    } else {
      e
        ..csAfter = n
        ..liveAfter = n;
      if (n != null) e.boxAfter?.cs = n;
    }
    if (n != null) {
      _startAnims(e, which, n);
    } else {
      e.anims?.removeWhere((a) => a.pseudo == which);
    }
  }

  void _changedStyle(El e, CS old, CS cs, Set<String> ch, bool force) {
    if (e.isSvg && e.tag != 'svg') {
      onDirty();
    } else if (force && old.parent != cs.parent && ch.isEmpty) {
      _dirtyBox(e);
    } else if (ch.every(_paintOnly)) {
      if (cs.hasTransform != old.hasTransform && !cs.positioned) _dirtyBox(e);
    } else if (cs.abs &&
        old.abs &&
        ch.every((k) => _places.contains(k) || _paintOnly(k)) &&
        e.box != null &&
        !e.box!.dirty &&
        !_layoutDirty &&
        _canMove(cs) &&
        _canMove(old)) {
      _moved.add(e);
    } else {
      _dirtyBox(e);
    }
    _transitions(e, old, cs, ch);
  }

  final Set<El> _moved = {};
  // a box with both sides set changes its size when it moves
  static bool _canMove(CS c) =>
      !(!c.inset(3).auto && !c.inset(1).auto && c.len('width').auto) &&
      !(!c.inset(0).auto && !c.inset(2).auto && c.len('height').auto);

  // ---------------------------------------------------------------- movement
  static double _ms(String s) => s.endsWith('ms')
      ? double.parse(s.substring(0, s.length - 2))
      : double.parse(s.replaceAll('s', '')) * 1000;
  static final _time = RegExp(r'^-?[\d.]+m?s$');
  static bool _isEase(String w) =>
      w.startsWith('cubic-bezier') ||
      w.startsWith('steps') ||
      const {
        'linear',
        'ease',
        'ease-in',
        'ease-out',
        'ease-in-out',
        'step-end',
        'step-start',
      }.contains(w);

  void _startAnims(El e, String pseudo, CS cs) {
    final v = cs.raw('animation') ?? '', nm = cs.raw('animation-name');
    final has =
        e.anims?.any((a) => a.pseudo == pseudo && a.name.isNotEmpty) ?? false;
    if ((v.isEmpty || v == 'none') && nm == null) {
      if (has) {
        e.anims!.removeWhere((a) => a.pseudo == pseudo && a.name.isNotEmpty);
        e.sig.remove(pseudo);
        _live(e);
      }
      return;
    }
    String? lng(String k, int i) {
      final x = cs.raw('animation-$k');
      if (x == null || x.isEmpty) return null;
      final l = splitTop(x, ',');
      return l[i % l.length];
    }

    final sig = [
      v,
      for (final k in const [
        'name',
        'delay',
        'duration',
        'iteration-count',
        'direction',
        'fill-mode',
        'timing-function',
      ])
        cs.raw('animation-$k') ?? '',
    ].join('|');
    if (e.sig[pseudo] == sig) return;
    e.sig[pseudo] = sig;
    final was = {
      for (final a in e.anims ?? const <Anim>[])
        if (a.pseudo == pseudo && a.name.isNotEmpty) a.name: a,
    };
    final list = <Anim>[];
    final parts = v.isEmpty || v == 'none'
        ? [for (final _ in splitTop(nm!, ',')) '']
        : splitTop(v, ',');
    for (final (i, one) in parts.indexed) {
      var dur = 0.0,
          delay = 0.0,
          n = 1.0,
          es = 'ease',
          dir = 'normal',
          fill = 'none',
          name = '',
          t = 0;
      for (final w in words(one)) {
        if (_time.hasMatch(w)) {
          t++ == 0 ? dur = _ms(w) : delay = _ms(w);
        } else if (_isEase(w)) {
          es = w;
        } else if (w == 'infinite') {
          n = double.infinity;
        } else if (double.tryParse(w) != null) {
          n = double.parse(w);
        } else if (const {
          'normal',
          'reverse',
          'alternate',
          'alternate-reverse',
        }.contains(w)) {
          dir = w;
        } else if (const {'forwards', 'backwards', 'both'}.contains(w)) {
          fill = w;
        } else if (w != 'none' && w != 'running') {
          name = w;
        }
      }
      name = lng('name', i) ?? name;
      if (lng('duration', i) case final String x) dur = _ms(x);
      if (lng('delay', i) case final String x) delay = _ms(x);
      if (lng('iteration-count', i) case final String x) {
        n = x == 'infinite' ? double.infinity : double.parse(x);
      }
      dir = lng('direction', i) ?? dir;
      fill = lng('fill-mode', i) ?? fill;
      es = lng('timing-function', i) ?? es;
      final f = sheet.keyframes[name];
      if (f == null) continue;
      final o = was[name];
      list.add(
        Anim(
          e,
          f,
          duration: dur,
          delay: delay,
          iterations: n,
          easing: es,
          direction: dir,
          fill: fill,
          pseudo: pseudo,
          name: name,
          start: o?.start ?? now,
          each: true,
        ),
      );
    }
    (e.anims ??= []).removeWhere(
      (a) => a.pseudo == pseudo && a.name.isNotEmpty,
    );
    e.anims!.insertAll(0, list);
    if (e.anims!.isNotEmpty) _animated.add(e);
    onDirty();
  }

  void _transitions(El e, CS old, CS cs, Set<String> ch) {
    final t = cs.raw('transition');
    if (t == null || t == 'none' || ch.isEmpty) return;
    for (final one in splitTop(t, ',')) {
      var dur = 0.0, delay = 0.0, n = 0, es = 'ease', prop = 'all';
      for (final w in words(one)) {
        if (_time.hasMatch(w)) {
          n++ == 0 ? dur = _ms(w) : delay = _ms(w);
        } else if (_isEase(w)) {
          es = w;
        } else {
          prop = w;
        }
      }
      if (cs.raw('transition-duration') case final String x) dur = _ms(x);
      if (dur <= 0) continue;
      for (final k in ch) {
        if (k.startsWith('transition') ||
            k.startsWith('animation') ||
            k.startsWith('--')) {
          continue;
        }
        if (prop != 'all' &&
            k != prop &&
            !k.startsWith('$prop-') &&
            !(prop == 'background' && k.startsWith('background'))) {
          continue;
        }
        final from = (e.live ?? old).raw(k) ?? Anim.initial(k),
            to = cs.raw(k) ?? Anim.initial(k);
        if (from == to || from == 'auto' || to == 'auto') continue;
        e.anims ??= [];
        e.anims!.removeWhere((a) => a.trans == k);
        e.anims!.add(
          Anim(
            e,
            [
              KeyFrame(0, {k: from}, null),
              KeyFrame(1, {k: to}, null),
            ],
            duration: dur,
            delay: delay,
            easing: es,
            fill: 'backwards',
            start: now,
          )..trans = k,
        );
        _animated.add(e);
      }
    }
  }

  Anim animate(El e, List<dynamic> a) {
    flush();
    final o = a.length > 1 ? a[1] : 0,
        opt = o is Map<String, dynamic> ? o : <String, dynamic>{'duration': o};
    final raw = a[0], l = raw is List ? raw : <dynamic>[];
    final frames = <KeyFrame>[];
    if (raw is Map<String, dynamic>) {
      // { transform: [a, b] }
      final n = raw.values
          .map((v) => v is List ? v.length : 1)
          .fold(1, math.max);
      for (var i = 0; i < n; i++) {
        frames.add(
          KeyFrame(n == 1 ? 1 : i / (n - 1), {
            for (final x in raw.entries)
              ...expand(
                El.kebab(x.key),
                jsStr(x.value is List ? (x.value as List)[i] : x.value),
              ),
          }, null),
        );
      }
    }
    final at = <double?>[
      for (final f in l)
        jsGet(f, 'offset') == null
            ? null
            : jsNum(jsGet(f, 'offset')).toDouble(),
    ];
    if (at.isNotEmpty) {
      if (at.length == 1) {
        at[0] ??= 1;
      } else {
        at[0] ??= 0;
        at[at.length - 1] ??= 1;
      }
      for (var i = 1; i < at.length; i++) {
        if (at[i] != null) continue;
        var j = i;
        while (at[j] == null) {
          j++;
        }
        at[i] = at[i - 1]! + (at[j]! - at[i - 1]!) / (j - i + 1);
      }
    }
    for (final (i, f) in l.indexed) {
      final d = <String, String>{};
      String? es;
      for (final x in (f as Map<String, dynamic>).entries) {
        if (x.key == 'offset' || x.key == 'composite') continue;
        if (x.key == 'easing') {
          es = jsStr(x.value);
        } else {
          d.addAll(expand(El.kebab(x.key), jsStr(x.value)));
        }
      }
      frames.add(KeyFrame(at[i]!, d, es));
    }
    final n = opt['iterations'];
    final an = Anim(
      e,
      frames, //
      duration: jsT(opt['duration']) ? jsNum(opt['duration']).toDouble() : 0,
      delay: jsT(opt['delay']) ? jsNum(opt['delay']).toDouble() : 0,
      iterations: n == null ? 1 : jsNum(n).toDouble(),
      easing: opt['easing'] == null ? 'linear' : jsStr(opt['easing']),
      direction: opt['direction'] == null ? 'normal' : jsStr(opt['direction']),
      fill: opt['fill'] == null ? 'none' : jsStr(opt['fill']),
      start: now,
    );
    (e.anims ??= []).add(an);
    _animated.add(e);
    if (an.duration.isNaN || !an.duration.isFinite) an.duration = 0;
    // the end comes even while nothing is drawn
    _live(e);
    onDirty();
    return an;
  }

  void dropAnim(Anim a) {
    a.el.anims?.remove(a);
    _live(a.el);
    onDirty();
  }

  /// Puts the animated values on top of the style of [e].
  void _live(El e) {
    for (final ps in const ['', 'before', 'after']) {
      final cs = ps == ''
          ? e.cs
          : ps == 'before'
          ? e.csBefore
          : e.csAfter;
      if (cs == null) continue;
      Map<String, String>? o;
      for (final a in e.anims ?? const <Anim>[]) {
        if (a.pseudo != ps || a.cancelled) continue;
        final v = a.at(now, cs.raw);
        if (v != null) (o ??= {}).addAll(v);
      }
      final was = ps == ''
          ? e.live
          : ps == 'before'
          ? e.liveBefore
          : e.liveAfter;
      final next = o == null ? cs : CS.over(cs, o);
      if (identical(next, was)) continue;
      // values that change the layout
      final touched = {
        ...?o?.keys,
        if (was != null && was.base != null) ...was.decl.keys,
      };
      final box = ps == ''
          ? e.box
          : ps == 'before'
          ? e.boxBefore
          : e.boxAfter;
      if (ps == '') {
        e.live = next;
      } else if (ps == 'before') {
        e.liveBefore = next;
      } else {
        e.liveAfter = next;
      }
      box?.cs = next;
      if ((!e.isSvg || e.tag == 'svg') && !touched.every(_paintOnly)) {
        if (touched.any((k) => !_paintOnly(k) && next.raw(k) != was?.raw(k))) {
          if (ps == '' &&
              next.abs &&
              touched.every((k) => _paintOnly(k) || _places.contains(k)) &&
              _canMove(next) &&
              !_layoutDirty) {
            _moved.add(e);
          } else {
            _dirtyBox(e);
          }
        }
      }
    }
  }

  bool get moving =>
      _animated.isNotEmpty || _raf.isNotEmpty || _flings.isNotEmpty;

  /// One step of time. Gives true when there is more to come.
  bool tick() {
    final l = List.of(_raf);
    _raf.clear();
    for (final (_, f) in l) {
      guard(() => jsCall(f, [now]));
    }
    _scrollStep();
    flush(anims: false);
    for (final e in List.of(_animated)) {
      final an = e.anims;
      if (an == null || an.isEmpty || e.cs == null) {
        _animated.remove(e);
        if (e.cs != null) _live(e);
        continue;
      }
      _live(e);
      final t = now;
      for (final a in List.of(an)) {
        if (a.paused != null || a.done || t < a.endTime) continue;
        guard(a.finish);
        final keep =
            a.fill == 'forwards' || a.fill == 'both' || a.name.isNotEmpty;
        if (!keep) e.anims?.remove(a);
      }
      // things that have stopped cost nothing
      if (an.isEmpty || an.every((a) => a.done)) {
        _animated.remove(e);
        if (e.cs != null) _live(e);
      }
    }
    flush();
    return moving;
  }

  void guard(void Function() f) {
    try {
      f();
    } catch (e, s) {
      if (onError == null) rethrow;
      onError!(e, s);
    }
  }

  // ---------------------------------------------------------------- places
  bool _busy = false;
  void flush({bool anims = true}) {
    if (_busy) return;
    _busy = true;
    try {
      if (_styleAll) {
        _styleAll = false;
        _inline.clear();
        _style(root, null, false, true);
      } else if (_inline.isNotEmpty) {
        final l = List.of(_inline);
        _inline.clear();
        for (final e in l) {
          if (e.cs != null && e.root == root) {
            _style(e, e.parent?.cs, false, false);
          }
        }
      }
      if (_animated.isNotEmpty && anims) _animated.toList().forEach(_live);
      if (_layoutDirty) {
        _layoutDirty = false;
        _moved.clear();
        final b = _box(root)!;
        layout.run(b, width, height, w: width, h: height);
      } else if (_moved.isNotEmpty) {
        for (final e in _moved) {
          final b = e.box, o = b?.holder;
          if (b != null && o != null) {
            layout.placeAbs(
              o,
              b,
              o.cs.border(3),
              o.cs.border(0),
              o.clientW,
              o.clientH,
            );
          }
        }
        _moved.clear();
      }
    } finally {
      _busy = false;
    }
  }

  static Kind _kindOf(El e, CS cs) => switch (e.tag) {
    'img' || 'svg' || 'canvas' || 'input' || 'select' => Kind.replaced,
    'br' => Kind.br,
    _ => switch (cs.display) {
      'flex' || 'inline-flex' => Kind.flex,
      'grid' || 'inline-grid' => Kind.grid,
      'table' => Kind.table,
      'inline' => Kind.inline,
      _ => Kind.block,
    },
  };
  static bool _inlineOut(CS cs) => cs.display.startsWith('inline');

  Bx? _box(El e) {
    final cs = e.live!;
    if (cs.display == 'none') {
      e.box = null;
      e.boxStale = false;
      return null;
    }
    if (!e.boxStale && e.box != null) return e.box;
    e.boxStale = false;
    var kind = _kindOf(e, cs);
    if (kind == Kind.inline && (cs.abs || _boxy(cs))) kind = Kind.block;
    final b = Bx(e, cs, kind);
    b.inlineLevel = _inlineOut(cs) || kind == Kind.br;
    e.box = b;
    if (kind != Kind.replaced && kind != Kind.br) _fill(b, e);
    return b;
  }

  /// A piece of text with a background of its own is laid out as a box.
  static bool _boxy(CS cs) {
    if (cs.positioned || cs.hasTransform) return true;
    for (var i = 0; i < 4; i++) {
      if (cs.border(i) > 0 ||
          cs.pad(i).px > 0 ||
          !cs.margin(i).auto && cs.margin(i).px != 0) {
        return true;
      }
    }
    return cs.col('background-color').a > 0 ||
        (cs.raw('background-image') ?? 'none') != 'none' ||
        cs.raw('animation') != null ||
        cs.raw('filter') != null;
  }

  void _fill(Bx b, El e) {
    final l = <Bx>[];
    Bx? pseudo(CS? live, String w) {
      if (live == null || live.display == 'none') return null;
      var k = switch (live.display) {
        'flex' || 'inline-flex' => Kind.flex,
        'grid' || 'inline-grid' => Kind.grid,
        'inline' => Kind.inline,
        _ => Kind.block,
      };
      if (k == Kind.inline &&
          (live.abs ||
              _boxy(live) ||
              b.kind == Kind.flex ||
              b.kind == Kind.grid)) {
        k = Kind.block;
      }
      final p = Bx(e, live, k, pseudo: w)..inlineLevel = _inlineOut(live);
      var t = live.raw('content') ?? '';
      if (t.startsWith('counter(')) {
        t = '${(e.parent?.els.toList().indexOf(e) ?? 0) + 1}';
      } else if (t.startsWith('attr(')) {
        t = e.attrs[t.substring(5, t.length - 1)] ?? '';
      } else if (t.length > 1) {
        t = t
            .substring(1, t.length - 1)
            .replaceAllMapped(
              RegExp(r'\\([0-9a-fA-F]{1,6}) ?'),
              (m) => String.fromCharCode(int.parse(m[1]!, radix: 16)),
            );
      }
      if (t.isNotEmpty) {
        final x = Bx(null, live, Kind.text, text: t);
        if (k == Kind.flex || k == Kind.grid) {
          final w = Bx(null, CS(const {'display': 'block'}, live), Kind.block)
            ..kids = [x];
          _adopt(w);
          p.kids.add(w);
        } else {
          p.kids.add(x);
        }
      }
      w == 'before' ? e.boxBefore = p : e.boxAfter = p;
      _adopt(p);
      return p;
    }

    void nodes(El from) {
      for (final n in from.nodes) {
        if (n is Tx) {
          if (n.data.isNotEmpty) {
            l.add(Bx(null, from.live!, Kind.text, text: n.data));
          }
        } else if (n is El) {
          final cs = n.live;
          if (cs == null) continue;
          if (e.tag == 'details' &&
              !e.attrs.containsKey('open') &&
              n.tag != 'summary') {
            continue;
          }
          if (cs.display == 'contents') {
            n.box = null;
            n.boxStale = false;
            nodes(n);
            continue;
          }
          final k = _box(n);
          if (k != null) l.add(k);
        }
      }
    }

    final before = pseudo(e.liveBefore, 'before');
    if (before != null) l.add(before);
    nodes(e);
    final after = pseudo(e.liveAfter, 'after');
    if (after != null) l.add(after);

    bool blank(Bx x) =>
        x.kind == Kind.text &&
        x.text.trim().isEmpty &&
        !(b.cs.raw('white-space') ?? '').startsWith('pre');
    if (b.kind == Kind.flex || b.kind == Kind.grid || b.kind == Kind.table) {
      // everything in a flex box or a grid becomes a box
      final out = <Bx>[];
      Bx? run;
      for (final k in l) {
        if (k.kind == Kind.text) {
          if (blank(k)) continue;
          run ??= Bx(
            null,
            CS(const {
              'display': 'block',
            }, b.el == e && b.pseudo.isEmpty ? e.cs : b.cs),
            Kind.block,
          );
          if (run.kids.isEmpty) out.add(run);
          run.kids.add(k);
        } else {
          run = null;
          if (k.kind == Kind.inline) {
            final f = Bx(k.el, k.cs, Kind.block, pseudo: k.pseudo)
              ..kids = k.kids;
            if (k.pseudo.isEmpty) {
              k.el!.box = f;
            } else {
              k.pseudo == 'before' ? k.el!.boxBefore = f : k.el!.boxAfter = f;
            }
            _wrap(f);
            _adopt(f);
            out.add(f);
          } else {
            k.inlineLevel = false;
            out.add(k);
          }
        }
      }
      for (final x in out) {
        if (x.el == null) _adopt(x);
      }
      b.kids = out;
    } else {
      b.kids = l;
      if (b.kind == Kind.block) _wrap(b);
    }
    _adopt(b);
  }

  /// Text beside blocks gets a block of its own.
  void _wrap(Bx b) {
    bool blank(Bx x) => x.kind == Kind.text && x.text.trim().isEmpty;
    bool inl(Bx x) => x.kind == Kind.text || x.inlineLevel;
    final flow = b.kids.where((k) => k.kind == Kind.text || !k.cs.abs).toList();
    final hasBlock = flow.any((k) => !inl(k)),
        hasInline = flow.any((k) => inl(k) && !blank(k));
    if (!hasBlock) {
      if (!hasInline) b.kids.removeWhere((k) => k.kind == Kind.text);
      return;
    }
    final out = <Bx>[];
    Bx? run;
    for (final k in b.kids) {
      if (k.kind != Kind.text && k.cs.abs) {
        out.add(k);
      } else if (inl(k)) {
        if (run == null) {
          if (blank(k)) continue;
          out.add(
            run = Bx(
              null,
              CS(const {'display': 'block'}, b.cs.base ?? b.cs),
              Kind.block,
            ),
          );
        }
        run.kids.add(k);
      } else {
        run = null;
        out.add(k);
      }
    }
    for (final x in out) {
      if (x.el == null && x.kind == Kind.block && x.up == null) _adopt(x);
    }
    b.kids = out;
  }

  static void _adopt(Bx b) {
    b.absKids = [];
    b.absOut = [];
    for (final k in b.kids) {
      k.up = b;
      if (k.kind == Kind.text || k.kind == Kind.br) continue;
      if (k.cs.abs) b.absOut.add(k);
      b.absOut.addAll(k.absOut);
    }
    if (b.holds &&
        !(b.up == null &&
            b.el is! RootEl &&
            !b.cs.positioned &&
            !b.cs.hasTransform &&
            !_holdsFilter(b.cs))) {
      b.absKids = b.absOut;
      b.absOut = [];
    }
  }

  static bool _holdsFilter(CS cs) =>
      cs.raw('filter') != null && cs.raw('filter') != 'none' ||
      cs.raw('will-change') == 'transform';

  /// From an element's own coordinates to the page.
  Mx toPage(Bx b) {
    var m = painter.matrix(b), x = b.x, y = b.y;
    for (var p = b.up; p != null; p = p.up) {
      if (p.kind == Kind.inline) continue;
      if (p.el != null && p.cs.clips) {
        x -= p.el!.scrollLeft;
        y -= p.el!.scrollTop;
      }
      m = painter.matrix(p) * Mx.move(x, y) * m;
      x = p.x;
      y = p.y;
    }
    return Mx.move(x, y) * m;
  }

  /// How big the page is shown, and where: set by the widget.
  double zoom = 1;
  Map<String, dynamic> rectOf(El e) {
    var b = e.box;
    Mx m;
    double x0 = 0, y0 = 0, w, h;
    if (b == null) {
      // a part of a drawing, or something without a box
      El? svg = e;
      while (svg != null && svg.box == null) {
        svg = svg.parent;
      }
      if (svg == null || !e.isSvg) return rectMap(0, 0, 0, 0);
      b = svg.box!;
      final (vm, vw, vh) = painter.svg.view(svg, b.w, b.h);
      var t = Mx.id;
      for (El? p = e; p != null && p != svg; p = p.parent) {
        t = painter.svg.transformOf(p, p.live ?? p.cs!, vw, vh) * t;
      }
      final r = painter.svg.bounds(e, vw, vh);
      m = toPage(b) * vm * t;
      (x0, y0, w, h) = (r.left, r.top, r.width, r.height);
    } else {
      m = toPage(b);
      (w, h) = (b.w, b.h);
    }
    final p = [
      m.at(x0, y0),
      m.at(x0 + w, y0),
      m.at(x0, y0 + h),
      m.at(x0 + w, y0 + h),
    ];
    final l = p.map((v) => v.$1).reduce(math.min),
        t = p.map((v) => v.$2).reduce(math.min);
    return rectMap(
      l,
      t,
      p.map((v) => v.$1).reduce(math.max) - l,
      p.map((v) => v.$2).reduce(math.max) - t,
    );
  }

  void paint(ui.Canvas c) {
    flush();
    final b = root.box;
    if (b != null) painter.root(c, b);
  }

  Map<String, El>? _ids;
  El? byId(String id) {
    final m = _ids ??= () {
      final m = <String, El>{};
      for (final e in root.all) {
        if (e.id.isNotEmpty) m.putIfAbsent(e.id, () => e);
      }
      return m;
    }();
    return m[id];
  }

  /// How the focused text field looks, so that the keyboard's own field can be
  /// put on top of it.
  InputLook? inputLook() {
    final e = focused, cs = e?.live ?? e?.cs;
    if (e == null || cs == null || e.tag != 'input' || e.box == null) {
      return null;
    }
    final r = rectOf(e);
    double v(String k) => (r[k] as num).toDouble();
    return InputLook(
      el: e,
      rect: ui.Rect.fromLTWH(v('left'), v('top'), v('width'), v('height')),
      color: cs.color,
      family: cs.family,
      size: cs.fontSize,
      weight: cs.weight,
      center: cs.raw('text-align') == 'center',
      padding: cs.len('padding-left').px,
      value: '${e.get('value')}',
      placeholder: e.attrs['placeholder'] ?? '',
      maxLength: int.tryParse(e.attrs['maxlength'] ?? ''),
      numeric: e.attrs['inputmode'] == 'numeric',
      words: e.attrs['autocapitalize'] == 'words',
    );
  }

  /// What a screen reader can read and press, in the order of the page.
  List<Spoken> spoken() {
    flush();
    final out = <Spoken>[];
    // a sheet on top hides everything under it
    final sheetEl = byId('sheet'),
        on =
            sheetEl != null &&
            '${sheetEl.get('className')}'.split(' ').contains('on');
    void walk(El e) {
      if (e.attrs['aria-hidden'] == 'true' || e.attrs.containsKey('hidden')) {
        return;
      }
      final cs = e.live ?? e.cs;
      if (cs == null ||
          cs.display == 'none' ||
          cs.raw('visibility') == 'hidden') {
        return;
      }
      final press = e.tag == 'button' || e.tag == 'input' || e.tag == 'select',
          name = e.attrs['aria-label'];
      final plain = e.nodes.any((k) => k is Tx && k.data.trim().isNotEmpty);
      if (press || name != null || plain) {
        final r = rectOf(e),
            w = (r['width'] as num).toDouble(),
            h = (r['height'] as num).toDouble();
        final t =
            (name ?? (e.tag == 'input' ? e.attrs['placeholder'] ?? '' : e.text))
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
        if (t.isNotEmpty && w > 1 && h > 1) {
          out.add(
            Spoken(
              e,
              ui.Rect.fromLTWH(
                (r['left'] as num).toDouble(),
                (r['top'] as num).toDouble(),
                w,
                h,
              ),
              t,
              press,
              e.disabled,
            ),
          );
          return;
        }
      }
      e.els.forEach(walk);
    }

    walk(on ? sheetEl : root);
    return out;
  }

  // ---------------------------------------------------------------- touch
  El? hit(double x, double y) {
    flush();
    final b = root.box;
    return b == null ? null : painter.hit(b, x, y);
  }

  /// Calls everyone who listens. Gives false when preventDefault was called.
  bool dispatch(
    El? target,
    String type,
    Map<String, dynamic> data, {
    bool bubbles = true,
  }) {
    final ev = Ev(type, target, data), path = <El>[];
    for (El? p = target; p != null; p = p.parent) {
      path.add(p);
    }
    void run(List<(String, dynamic, bool)> l, bool cap, Object at) {
      for (final (t, f, c) in List.of(l)) {
        if (ev.now || t != type || c != cap) continue;
        ev.current = at;
        guard(() => jsCall(f, [ev]));
      }
    }

    run(docListeners, true, document);
    for (final e in path.reversed) {
      if (ev.stopped) return !ev.prevented;
      run(e.listeners, true, e);
    }
    for (final e in bubbles ? path : path.take(1)) {
      if (ev.stopped) return !ev.prevented;
      ev.current = e;
      final f = e.props['on$type'];
      if (f is Function) guard(() => jsCall(f, [ev]));
      run(e.listeners, false, e);
    }
    if (!ev.stopped && bubbles) run(docListeners, false, document);
    return !ev.prevented;
  }

  El? _down;
  El? _scroller;
  double _sx = 0, _sy = 0, _lx = 0, _ly = 0, _vx = 0, _vy = 0, _lt = 0;
  bool _dragging = false, _moved2 = false;
  final List<El> _active = [];

  Map<String, dynamic> _pt(double x, double y, int id) => {
    'clientX': x,
    'clientY': y,
    'pageX': x,
    'pageY': y,
    'pointerId': id,
    'button': 0,
    'buttons': 1,
    'isTrusted': true,
    'pointerType': 'touch',
    'detail': 1,
    'isPrimary': true,
  };

  void pointerDown(double x, double y, int id) {
    final t = hit(x, y);
    _down = t;
    _sx = _lx = x;
    _sy = _ly = y;
    _vx = _vy = 0;
    _lt = now;
    _dragging = _moved2 = false;
    _flings.clear();
    _scroller = _scrollerFor(t);
    for (El? p = t; p != null; p = p.parent) {
      p.active = true;
      _active.add(p);
    }
    if (_active.isNotEmpty) {
      _styleAll = true;
      onDirty();
    }
    if (focused != null && !identical(t, focused)) blur(focused!);
    dispatch(t, 'pointerdown', _pt(x, y, id));
  }

  El? _scrollerFor(El? t) {
    for (El? p = t; p != null; p = p.parent) {
      final ta = p.live?.decl['touch-action'] ?? p.cs?.decl['touch-action'];
      if (ta == 'none') return null;
      final b = p.box;
      if (b != null &&
          b.cs.scrolls &&
          (b.maxScrollY > 1 && b.cs.overflowY != 'hidden' ||
              b.maxScrollX > 1 && b.cs.overflowX != 'hidden')) {
        return p;
      }
    }
    return null;
  }

  void pointerMove(double x, double y, int id) {
    if (_down == null) return;
    final far = (x - _sx).abs() > 8 || (y - _sy).abs() > 8;
    if (far) _moved2 = true;
    final s = _scroller;
    if (s != null && captured == null && s.box != null) {
      if (!_dragging && far) {
        final v = (y - _sy).abs() >= (x - _sx).abs();
        if (v ? s.box!.maxScrollY > 1 : s.box!.maxScrollX > 1) {
          _dragging = true;
          dispatch(_down, 'pointercancel', _pt(x, y, id));
          _calm();
        }
      }
      if (_dragging) {
        final dt = math.max(1.0, now - _lt);
        _vx = .6 * _vx + .4 * (_lx - x) / dt;
        _vy = .6 * _vy + .4 * (_ly - y) / dt;
        _scrollBy(s, _lx - x, _ly - y);
        _lx = x;
        _ly = y;
        _lt = now;
        return;
      }
    }
    dispatch(captured ?? _down, 'pointermove', _pt(x, y, id));
  }

  void _calm() {
    if (_active.isEmpty) return;
    for (final e in _active) {
      e.active = false;
    }
    _active.clear();
    _styleAll = true;
    onDirty();
  }

  void pointerUp(double x, double y, int id, {bool cancel = false}) {
    final d = _down, s = _scroller, cap = captured;
    _calm();
    _down = null;
    _scroller = null;
    captured = null;
    if (d == null) return;
    if (_dragging) {
      if (s != null && now - _lt < 80 && (_vy.abs() > .05 || _vx.abs() > .05)) {
        _flings[s] = (_vx, _vy, now);
      }
      onDirty();
      return;
    }
    dispatch(cap ?? d, cancel ? 'pointercancel' : 'pointerup', _pt(x, y, id));
    if (cancel) return;
    final t = cap ?? hit(x, y);
    // a click lands on what both the press and the release were on
    El? both = d;
    if (_moved2 || !identical(t, d)) {
      bool holds(El a, El? b) {
        for (El? p = b; p != null; p = p.parent) {
          if (identical(p, a)) return true;
        }
        return false;
      }

      while (both != null && !holds(both, t)) {
        both = both.parent;
      }
    }
    if (both == null || both.root != root) {
      // the press itself redrew the page: use what is there now
      if (_moved2 || t == null) return;
      both = t;
    }
    click(both, x, y);
  }

  void click(El e, [double x = 0, double y = 0]) {
    final b = e.closest('button');
    if (b != null && b.disabled) return;
    if (!dispatch(e, 'click', _pt(x, y, 1))) return;
    final f = e.closest('input,select,summary,label');
    if (f == null) {
      if (b != null && b.attrs['type'] != 'button') {
        final form = b.closest('form');
        if (form != null) dispatch(form, 'submit', {});
      }
      return;
    }
    switch (f.tag) {
      case 'summary':
        final d = f.parent!;
        d.setAttr('open', d.attrs.containsKey('open') ? null : '');
        dispatch(d, 'toggle', {}, bubbles: false);
      case 'select':
        onSelect?.call(f);
      case 'label':
        final k = f.attrs['for'],
            i = k != null ? byId(k) : f.query('input,select');
        if (i != null && !identical(i, e)) click(i, x, y);
      case 'input':
        final ty = f.attrs['type'] ?? 'text';
        if (ty == 'checkbox' || ty == 'radio') {
          f.props['checked'] = ty == 'radio' || f.get('checked') != true;
          _styleAll = true;
          onDirty();
          dispatch(f, 'input', {});
          dispatch(f, 'change', {});
        } else {
          focus(f);
        }
    }
  }

  void picked(El e, String value) {
    e.props['value'] = value;
    onDirty();
    dispatch(e, 'input', {});
    dispatch(e, 'change', {});
  }

  void focus(El e) {
    if (identical(focused, e)) return;
    if (focused != null) blur(focused!);
    focused = e;
    if (e.tag == 'input') onFocus?.call();
    onDirty();
  }

  void blur(El e) {
    if (!identical(focused, e)) return;
    focused = null;
    if (e.tag == 'input') {
      onFocus?.call();
      if (e.props.remove('typed') == true) dispatch(e, 'change', {});
    }
    onDirty();
  }

  void typed(String s) {
    final e = focused;
    if (e == null) return;
    e.props['value'] = s;
    e.props['typed'] = true;
    dispatch(e, 'input', {});
  }

  void submitted() {
    final e = focused;
    if (e == null) return;
    final go = dispatch(e, 'keydown', {'key': 'Enter'});
    final form = e.closest('form');
    blur(e);
    if (go && form != null) dispatch(form, 'submit', {});
  }

  // ---------------------------------------------------------------- scrolling
  final Map<El, (double, double, double)> _flings = {};
  final Map<El, (double, double, double, double, double)> _smooth = {};
  void scrolled(El e) {
    onDirty();
    dispatch(e, 'scroll', {}, bubbles: false);
  }

  void _scrollBy(El e, double dx, double dy) {
    final b = e.box;
    if (b == null) return;
    final x = e.scrollLeft, y = e.scrollTop;
    if (b.cs.overflowX != 'hidden') {
      e.scrollLeft = (x + dx).clamp(0, b.maxScrollX);
    }
    if (b.cs.overflowY != 'hidden') {
      e.scrollTop = (y + dy).clamp(0, b.maxScrollY);
    }
    if (e.scrollLeft != x || e.scrollTop != y) scrolled(e);
  }

  void smoothScroll(El e, Map<dynamic, dynamic> o) {
    flush();
    final b = e.box;
    if (b == null) return;
    final l = o['left'] == null
        ? e.scrollLeft
        : jsNum(o['left']).toDouble().clamp(0.0, b.maxScrollX);
    final t = o['top'] == null
        ? e.scrollTop
        : jsNum(o['top']).toDouble().clamp(0.0, b.maxScrollY);
    _smooth[e] = (e.scrollLeft, e.scrollTop, l, t, now);
    onDirty();
  }

  void scrollIntoView(El e) {
    flush();
    for (El? p = e.parent; p != null; p = p.parent) {
      final b = p.box;
      if (b == null || !b.cs.scrolls || e.box == null) continue;
      final a = rectOf(e), c = rectOf(p);
      _scrollBy(
        p,
        0,
        (a['top'] as double) - (c['top'] as double) - b.clientH / 3,
      );
      return;
    }
  }

  void _scrollStep() {
    for (final x in List.of(_smooth.entries)) {
      final (l0, t0, l1, t1, s) = x.value;
      final k = ((now - s) / 380).clamp(0.0, 1.0), q = ease('ease-in-out', k);
      x.key.scrollLeft = l0 + (l1 - l0) * q;
      x.key.scrollTop = t0 + (t1 - t0) * q;
      if (k >= 1 || x.key.box == null) _smooth.remove(x.key);
      scrolled(x.key);
    }
    for (final x in List.of(_flings.entries)) {
      final (vx, vy, t) = x.value;
      final dt = now - t, k = math.exp(-dt / 325);
      if (x.key.box == null || vx.abs() < .02 && vy.abs() < .02) {
        _flings.remove(x.key);
        continue;
      }
      _flings[x.key] = (vx * k, vy * k, now);
      _scrollBy(x.key, vx * dt, vy * dt);
      onDirty();
    }
    if (_smooth.isNotEmpty) onDirty();
  }

  // ---------------------------------------------------------------- the browser's own names
  late final DocObj document = DocObj(this);
  final Map<String, String> storage = {};
  void Function() onStore = () {};

  dynamic host(String n) {
    num ms(List<dynamic> a) => a.length > 1 && a[1] != null ? jsNum(a[1]) : 0;
    switch (n) {
      case 'document':
        return document;
      case 'window':
        return _win;
      case 'localStorage':
        return _store;
      case 'innerWidth':
        return width;
      case 'innerHeight':
        return height;
      case 'setTimeout':
        return (List<dynamic> a) {
          final id = ++_timerId, t = ms(a);
          _timers[id] = Timer(
            Duration(
              microseconds: t.isNaN ? 0 : (math.max(0, t) * 1000).round(),
            ),
            () {
              _timers.remove(id);
              guard(() => jsCall(a[0], a.length > 2 ? a.sublist(2) : []));
            },
          );
          return id;
        };
      case 'setInterval':
        return (List<dynamic> a) {
          final id = ++_timerId;
          _timers[id] = Timer.periodic(
            Duration(milliseconds: math.max(10, ms(a).round())),
            (_) => guard(() => jsCall(a[0], [])),
          );
          return id;
        };
      case 'clearTimeout' || 'clearInterval':
        return (List<dynamic> a) {
          if (a.isNotEmpty && a[0] is int) _timers.remove(a[0])?.cancel();
          return null;
        };
      case 'requestAnimationFrame':
        return (List<dynamic> a) {
          _raf.add((++_rafId, a[0]));
          onDirty();
          return _rafId;
        };
      case 'cancelAnimationFrame':
        return (List<dynamic> a) {
          if (a.isNotEmpty) _raf.removeWhere((r) => r.$1 == a[0]);
          return null;
        };
      case 'getComputedStyle':
        return (List<dynamic> a) {
          flush();
          return _Computed(a[0] as El);
        };
      case 'matchMedia':
        return (List<dynamic> a) => <String, dynamic>{'matches': false};
      case 'addEventListener':
        return (List<dynamic> a) => document.call('addEventListener', a);
      case 'console':
        return <String, dynamic>{
          for (final k in const ['log', 'warn', 'error'])
            k: (List<dynamic> a) => null,
        };
      case 'navigator':
        return <String, dynamic>{};
      case 'encodeURIComponent':
        return (List<dynamic> a) => Uri.encodeComponent(jsStr(a[0]));
      case 'decodeURIComponent':
        return (List<dynamic> a) => Uri.decodeComponent(jsStr(a[0]));
      case 'queueMicrotask':
        return (List<dynamic> a) {
          scheduleMicrotask(() => guard(() => jsCall(a[0], [])));
          return null;
        };
    }
    if (win[n] != null) return win[n];
    throw UnsupportedError('The app has no $n');
  }

  /// Extra things on window, such as the voice.
  final Map<String, dynamic> win = {};
  late final _Win _win = _Win(this);
  late final _Store _store = _Store(this);

  dynamic hostNew(String n, List<dynamic> a) => switch (n) {
    'Image' => PicObj(images.fetch),
    'MutationObserver' => Watcher(this, a[0]),
    'DOMMatrix' => DomMatrix(
      a.isEmpty ? Mx.id : parseTransform(jsStr(a[0]), 0, 0, 16),
    ),
    _ => throw UnsupportedError('The app has no new $n'),
  };
}

/// A MutationObserver for an element's own children and attributes, which is
/// all that the simulation watches.
class Watcher with JsHost {
  Watcher(this._stage, this._tell);
  final Stage _stage;
  final dynamic _tell;
  final Map<El, (bool, Set<String>, List<Nd>)> _on = {};
  final Set<El> _hit = {};

  void _note(El e, String what) {
    final o = _on[e];
    if (o == null || !(what == 'childList' ? o.$1 : o.$2.contains(what))) {
      return;
    }
    if (_hit.isEmpty) scheduleMicrotask(_report);
    _hit.add(e);
  }

  void _report() {
    final l = _take();
    if (l.isNotEmpty) _stage.guard(() => jsCall(_tell, [l, this]));
  }

  List<dynamic> _take() {
    final l = <dynamic>[];
    for (final e in _hit) {
      final o = _on[e];
      if (o == null) continue;
      final was = o.$3.toSet(), now = e.nodes.toSet();
      _on[e] = (o.$1, o.$2, [...e.nodes]);
      l.add(<String, dynamic>{
        'target': e,
        'addedNodes': <dynamic>[...now.difference(was)],
        'removedNodes': <dynamic>[...was.difference(now)],
      });
    }
    _hit.clear();
    return l;
  }

  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'observe':
        final e = a[0] as El, o = a[1] as Map, f = o['attributeFilter'];
        _on[e] = (
          o['childList'] == true,
          f is List ? {for (final x in f) '$x'} : {},
          [...e.nodes],
        );
        _stage._watchers.add(this);
      case 'disconnect':
        _on.clear();
        _hit.clear();
        _stage._watchers.remove(this);
      case 'takeRecords':
        return _take();
    }
    return null;
  }
}

/// See [Stage.inputLook].
class InputLook {
  const InputLook({
    required this.el,
    required this.rect,
    required this.color,
    required this.family,
    required this.size,
    required this.weight,
    required this.center,
    required this.padding,
    required this.value,
    required this.placeholder,
    required this.maxLength,
    required this.numeric,
    required this.words,
  });
  final El el;
  final ui.Rect rect;
  final ui.Color color;
  final String family, value, placeholder;
  final double size, padding;
  final int weight;
  final int? maxLength;
  final bool center, numeric, words;
}

/// One thing on the page for a screen reader.
class Spoken {
  const Spoken(this.el, this.rect, this.text, this.button, this.disabled);
  final El el;
  final ui.Rect rect;
  final String text;
  final bool button, disabled;
}

class Ev with JsHost {
  Ev(this.type, this.target, this.data);
  final String type;
  final El? target;
  final Map<String, dynamic> data;
  Object? current;
  bool stopped = false, now = false, prevented = false;
  @override
  dynamic get(String k) => switch (k) {
    'type' => type,
    'target' => target ?? (current is DocObj ? current : null),
    'currentTarget' => current,
    'defaultPrevented' => prevented,
    _ => data[k],
  };
  @override
  void set(String k, dynamic v) => data[k] = v;
  @override
  dynamic call(String name, List<dynamic> a) {
    if (name == 'preventDefault') prevented = true;
    if (name == 'stopPropagation') stopped = true;
    if (name == 'stopImmediatePropagation') stopped = now = true;
    if (name == 'composedPath') {
      return <dynamic>[for (El? e = target; e != null; e = e.parent) e];
    }
    return null;
  }
}

class DocObj with JsHost {
  DocObj(this.s);
  final Stage s;
  @override
  dynamic get(String k) => switch (k) {
    'body' => s.root.els.first,
    'documentElement' => s.root,
    'activeElement' => s.focused ?? s.root,
    'hidden' => s.win['hidden'] ?? false,
    'visibilityState' => s.win['hidden'] == true ? 'hidden' : 'visible',
    'readyState' => 'complete',
    _ => null,
  };
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'getElementById':
        return s.byId(jsStr(a[0]));
      case 'createElement':
        return El(jsStr(a[0]).toLowerCase());
      case 'createElementNS':
        return El(jsStr(a[1]).toLowerCase());
      case 'createComment':
        return El('script'); // takes no room
      case 'createTextNode':
        return Tx(jsStr(a[0]));
      case 'addEventListener':
        final o = a.length > 2 ? a[2] : null;
        s.docListeners.add((
          jsStr(a[0]),
          a[1],
          o == true || o is Map && o['capture'] == true,
        ));
        return null;
      case 'removeEventListener':
        s.docListeners.removeWhere(
          (l) => l.$1 == a[0] && identical(l.$2, a[1]),
        );
        return null;
    }
    return s.root.call(name, a);
  }
}

class _Win with JsHost {
  _Win(this.s);
  final Stage s;
  @override
  dynamic get(String k) => s.win[k];
  @override
  void set(String k, dynamic v) => s.win[k] = v;
  @override
  dynamic call(String name, List<dynamic> a) {
    if (name == 'addEventListener') return s.document.call(name, a);
    final f = s.win[name];
    return f is Function ? jsCall(f, a) : null;
  }
}

class _Store with JsHost {
  _Store(this.s);
  final Stage s;
  @override
  dynamic get(String k) => s.storage[k];
  @override
  void set(String k, dynamic v) => call('setItem', [k, v]);
  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'getItem':
        return s.storage[jsStr(a[0])];
      case 'setItem':
        s.storage[jsStr(a[0])] = jsStr(a[1]);
        s.onStore();
      case 'removeItem':
        s.storage.remove(jsStr(a[0]));
        s.onStore();
    }
    return null;
  }
}

class _Computed with JsHost {
  _Computed(this.e);
  final El e;
  @override
  dynamic get(String k) {
    final cs = e.live ?? e.cs, b = e.box, p = El.kebab(k);
    if (cs == null) return '';
    String px(double v) => '${jsStr(v)}px';
    if (b != null) {
      if (p == 'width') return px(b.w);
      if (p == 'height') return px(b.h);
      if (p == 'left') return px(b.offsetInParent().dx);
      if (p == 'top') return px(b.offsetInParent().dy);
    }
    if (p == 'font-size') return px(cs.fontSize);
    if (p == 'transform') {
      final m = b == null ? Mx.id : cssTransform(cs, b.w, b.h);
      return m.isId
          ? 'none'
          : 'matrix(${m.a}, ${m.b}, ${m.c}, ${m.d}, ${m.e}, ${m.f})';
    }
    return cs.raw(p) ?? '';
  }

  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) => name == 'getPropertyValue'
      ? (jsStr(a[0]).startsWith('--')
            ? (e.cs?.raw(jsStr(a[0])) ?? '')
            : get(jsStr(a[0])))
      : null;
}
