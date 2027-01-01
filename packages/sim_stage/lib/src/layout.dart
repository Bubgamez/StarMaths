/// Places the elements: blocks, text, flex boxes, grids and things that are
/// positioned by hand. Sizes are border boxes, as in the simulation's own css.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'css.dart';
import 'dom.dart';
import 'images.dart';

enum Kind { block, inline, text, flex, grid, table, replaced, br }

class Bx {
  Bx(this.el, this.cs, this.kind, {this.pseudo = '', this.text = ''});
  final El? el;
  CS cs;
  final Kind kind;
  final String pseudo;
  String text;
  List<Bx> kids = [];
  Bx? up;

  /// Hand-placed boxes inside this one, and those that belong further out.
  List<Bx> absKids = [], absOut = [];
  double x = 0, y = 0, w = 0, h = 0, sx = 0, sy = 0;

  /// A hand-placed box's position in the box that holds it.
  double ox = 0, oy = 0;
  double scrollW = 0, scrollH = 0;
  Para? para;
  bool inlineLevel = false, dirty = true;
  (double, double?, double?, double?, bool)? _key;
  double? _maxC, _minC;

  double get clientW => w - cs.border(1) - cs.border(3);
  double get clientH => h - cs.border(0) - cs.border(2);
  double get maxScrollX => math.max(0, scrollW - clientW);
  double get maxScrollY => math.max(0, scrollH - clientH);

  Iterable<Bx> get flow => kids.where((k) => !k.cs.abs || k.kind == Kind.text);

  /// The nearest positioned box around this one.
  Bx? get holder {
    for (var p = up; p != null; p = p.up) {
      if (p.holds) return p;
    }
    return null;
  }

  bool get holds =>
      kind != Kind.text &&
      (cs.positioned ||
          cs.hasTransform ||
          cs.raw('filter') != null && cs.raw('filter') != 'none' ||
          cs.raw('will-change') == 'transform' ||
          up == null);

  ui.Offset offsetInParent() {
    var dx = x, dy = y;
    final o = holder;
    for (var p = up; p != null && p != o; p = p.up) {
      if (p.kind == Kind.inline) continue;
      dx += p.x;
      dy += p.y;
    }
    return ui.Offset(dx - (o?.cs.border(3) ?? 0), dy - (o?.cs.border(0) ?? 0));
  }
}

/// A piece of text with the small boxes that sit in it.
class Para {
  Para(this.text, this.p, this.spans, this.atoms, this.minW, this.maxW);
  final String text;
  final ui.Paragraph p;
  final List<(Bx, int, int)> spans;
  final List<Bx> atoms;
  final double minW, maxW;
  double x = 0, y = 0;
}

class Layout {
  Layout(this.images, this.vh);
  final ImageStore images;
  final double vh;

  double _pb(Bx b, double cbW, int a, int c) =>
      b.cs.pad(a).of(cbW) +
      b.cs.pad(c).of(cbW) +
      b.cs.border(a) +
      b.cs.border(c);
  double _mg(Bx b, int side, double cbW) {
    final m = b.cs.margin(side);
    return m.auto ? 0 : m.of(cbW);
  }

  double _clampW(Bx b, double w, double cbW) {
    final mx = b.cs.len('max-width'), mn = b.cs.len('min-width');
    if (!mx.auto) w = math.min(w, mx.of(cbW));
    if (!mn.auto) w = math.max(w, mn.of(cbW));
    return math.max(0, w);
  }

  double _clampH(Bx b, double h, double? cbH) {
    final mx = b.cs.len('max-height'), mn = b.cs.len('min-height');
    if (!mx.auto && (!mx.rel || cbH != null)) h = math.min(h, mx.of(cbH ?? 0));
    if (!mn.auto && (!mn.rel || cbH != null)) h = math.max(h, mn.of(cbH ?? 0));
    return math.max(0, h);
  }

  double? _specW(Bx b, double cbW) {
    final l = b.cs.len('width');
    if (!l.auto) return l.of(cbW) + (b.cs.borderBox ? 0 : _pb(b, cbW, 1, 3));
    return null;
  }

  double? _specH(Bx b, double cbW, double? cbH) {
    final l = b.cs.len('height');
    if (l.auto || l.rel && cbH == null) return null;
    return l.of(cbH ?? 0) + (b.cs.borderBox ? 0 : _pb(b, cbW, 0, 2));
  }

  double? _ratio(Bx b) {
    final a = b.cs.raw('aspect-ratio');
    if (a != null && a != 'auto') {
      final p = a.split('/');
      return double.parse(p[0].trim()) /
          (p.length > 1 ? double.parse(p[1].trim()) : 1);
    }
    if (b.kind != Kind.replaced) return null;
    final n = natural(b);
    return n == null || n.$2 == 0 ? null : n.$1 / n.$2;
  }

  /// The size of a picture before the style changes it.
  (double, double)? natural(Bx b) {
    final e = b.el!;
    double? a(String k) =>
        double.tryParse((e.attrs[k] ?? '').replaceAll('px', ''));
    switch (e.tag) {
      case 'img':
        final i = images.size(e.attrs['src'] ?? '');
        final w = a('width'), h = a('height');
        if (w != null && h != null) return (w, h);
        if (i == null) return null;
        return w != null
            ? (w, w * i.$2 / i.$1)
            : h != null
            ? (h * i.$1 / i.$2, h)
            : i;
      case 'svg':
        final w = a('width'), h = a('height');
        if (w != null && h != null) return (w, h);
        final v = (e.attrs['viewbox'] ?? '')
            .split(RegExp(r'[ ,]+'))
            .map(double.tryParse)
            .toList();
        if (v.length == 4 && v[2] != null) {
          final r = v[2]! / v[3]!;
          if (w != null) return (w, w / r);
          if (h != null) return (h * r, h);
          return (-v[2]!, -v[3]!);
        }
        return (w ?? 300, h ?? 150);
      case 'canvas':
        return (a('width') ?? 300, a('height') ?? 150);
    }
    return null;
  }

  /// How wide a field for text or a list to choose from is by itself.
  double? _field(Bx b) {
    final e = b.el!;
    if (e.tag == 'input') return e.attrs['type'] == 'checkbox' ? 13 : 150;
    if (e.tag != 'select') return null;
    var w = 0.0;
    for (final o in e.all.where((x) => x.tag == 'option')) {
      final t = ui.ParagraphBuilder(ui.ParagraphStyle(maxLines: 1))
        ..pushStyle(textStyle(b.cs));
      t.addText(o.text);
      w = math.max(
        w,
        (t.build()..layout(const ui.ParagraphConstraints(width: 1000)))
            .maxIntrinsicWidth,
      );
    }
    return w + 24;
  }

  // ---------------------------------------------------------------- natural widths
  double maxContent(Bx b) => b._maxC ??= _intrinsic(b, true);
  double minContent(Bx b) => b._minC ??= _intrinsic(b, false);

  /// The width with margins that [b] asks for inside a parent.
  double _ask(Bx b, bool mx) {
    final m =
        (b.cs.margin(1).rel ? 0 : _mg(b, 1, 0)) +
        (b.cs.margin(3).rel ? 0 : _mg(b, 3, 0));
    return (mx ? maxContent(b) : minContent(b)) + m;
  }

  double _intrinsic(Bx b, bool mx) {
    final wl = b.cs.len('width'), pb = _pb(b, 0, 1, 3);
    double lim(double w) {
      final mxl = b.cs.len('max-width'), mnl = b.cs.len('min-width');
      if (!mxl.auto && !mxl.rel) w = math.min(w, mxl.px);
      if (!mnl.auto && !mnl.rel) w = math.max(w, mnl.px);
      return w;
    }

    if (!wl.auto && !wl.rel) return lim(wl.px + (b.cs.borderBox ? 0 : pb));
    if (b.kind == Kind.replaced) {
      if (wl.rel && !mx) return 0;
      final hl = b.cs.len('height'), r = _ratio(b);
      if (!hl.auto && !hl.rel && r != null) return lim(hl.px * r + pb);
      final n = natural(b);
      if (n == null) return lim((_field(b) ?? 0) + pb);
      return lim(n.$1.abs() + pb);
    }
    final ar = b.cs.raw('aspect-ratio'), hl = b.cs.len('height');
    if (ar != null && !hl.auto && !hl.rel) return lim(hl.px * (_ratio(b) ?? 1));
    double c = 0;
    final items = b.flow
        .where((k) => k.kind != Kind.text || k.text.trim().isNotEmpty)
        .toList();
    switch (b.kind) {
      case Kind.flex:
        final row = !b.cs.str('flex-direction', 'row').startsWith('col'),
            gap = b.cs.lenZ('column-gap').px;
        final wrap = b.cs.str('flex-wrap', 'nowrap') != 'nowrap';
        for (final k in items) {
          final bl = k.cs.len('flex-basis');
          var a = _ask(k, mx);
          if (row && !bl.auto && !bl.rel && bl.px > 0) a = math.max(a, bl.px);
          c = row && (mx || !wrap) ? c + a : math.max(c, a);
        }
        if (row && (mx || !wrap) && items.length > 1) {
          c += gap * (items.length - 1);
        }
      case Kind.grid:
        final g = _Grid(this, b, items, null, 0);
        c = g.intrinsic(mx);
      case Kind.table:
        final g = _tableCols(b);
        c = (mx ? g.$2 : g.$1).fold(0, (x, y) => x + y);
      default:
        if (_isInline(b)) {
          final p = _para(b, mx ? double.infinity : 0, mx);
          c = mx ? p.maxW : p.minW;
          // the boxes in the text were laid out to be measured
          if (p.atoms.isNotEmpty) b._key = null;
        } else {
          for (final k in items) {
            c = math.max(c, _ask(k, mx));
          }
        }
    }
    return lim(c + pb);
  }

  bool _isInline(Bx b) =>
      b.kids.any((k) => k.inlineLevel && !k.cs.abs || k.kind == Kind.text);

  // ---------------------------------------------------------------- one box
  void run(
    Bx b,
    double cbW,
    double? cbH, {
    double? w,
    double? h,
    bool fit = false,
  }) {
    final key = (cbW, cbH, w, h, fit);
    if (!b.dirty && b._key == key) return;
    if (b.dirty) b._maxC = b._minC = null;
    b._key = key;
    b.dirty = false;
    final cs = b.cs, pbW = _pb(b, cbW, 1, 3), pbH = _pb(b, cbW, 0, 2);
    final r = _ratio(b), hasAr = cs.raw('aspect-ratio') != null;
    var specH = h ?? _specH(b, cbW, cbH);
    final specW = w ?? _specW(b, cbW);
    if (specH != null && h == null) specH = _clampH(b, specH, cbH);
    double ww;
    if (b.kind == Kind.replaced) {
      final n = natural(b);
      if (specW != null) {
        ww = w ?? _clampW(b, specW, cbW);
      } else if (specH != null && r != null) {
        ww = _clampW(b, (specH - pbH) * r + pbW, cbW);
      } else {
        ww = n == null ? (_field(b) ?? 0) + pbW : (n.$1 < 0 ? cbW : n.$1 + pbW);
        ww = _clampW(b, ww, cbW);
      }
      b.w = ww;
      b.h =
          specH ??
          _clampH(
            b,
            r != null
                ? (ww - pbW) / r + pbH
                : (n?.$2.abs() ?? cs.fontSize * 1.4) + pbH,
            cbH,
          );
      // a limited height also narrows a picture that has no width of its own
      if (specW == null && specH == null && r != null && n != null) {
        final want = (ww - pbW) / r + pbH;
        if (b.h < want - .01) b.w = _clampW(b, (b.h - pbH) * r + pbW, cbW);
      }
      b.scrollW = b.clientW;
      b.scrollH = b.clientH;
      _abs(b);
      return;
    }
    if (specW != null) {
      ww = w ?? _clampW(b, specW, cbW);
    } else if (hasAr && specH != null && r != null) {
      ww = _clampW(b, specH * r, cbW);
    } else if (fit) {
      final mg = _mg(b, 1, cbW) + _mg(b, 3, cbW),
          avail = cbW - mg,
          mc = maxContent(b) + _pctPad(b, cbW);
      ww = mc <= avail ? mc : math.max(minContent(b) + _pctPad(b, cbW), avail);
      ww = _clampW(b, (ww * 64).ceil() / 64, cbW);
    } else {
      ww = _clampW(b, cbW - _mg(b, 1, cbW) - _mg(b, 3, cbW), cbW);
    }
    if (specH == null && hasAr && r != null) specH = _clampH(b, ww / r, cbH);
    b.w = ww;
    final cw = math.max(0.0, ww - pbW);
    double inner(double? hh) {
      final ch = hh == null ? null : math.max(0.0, hh - pbH);
      return switch (b.kind) {
        Kind.flex => _flex(b, cw, ch),
        Kind.grid => _grid(b, cw, ch),
        Kind.table => _table(b, cw),
        _ => _block(b, cw, ch),
      };
    }

    final ch = inner(specH);
    var hh = specH ?? _clampH(b, ch + pbH, cbH);
    if (specH == null &&
        (hh - ch - pbH).abs() > .01 &&
        (b.kind == Kind.flex || b.kind == Kind.grid)) {
      inner(hh);
    }
    b.h = hh;
    // what is written on a button sits in its middle
    if (b.el?.tag == 'button' &&
        b.kind == Kind.block &&
        b.pseudo.isEmpty &&
        hh - pbH - ch > .01) {
      final d = (hh - pbH - ch) / 2;
      b.para?.y += d;
      for (final k in b.flow) {
        k.y += d;
      }
    }
    _extent(b, cbW);
    _abs(b);
  }

  double _pctPad(Bx b, double cbW) {
    final c = b.cs;
    return (c.pad(1).rel ? c.pad(1).of(cbW) - c.pad(1).of(0) : 0) +
        (c.pad(3).rel ? c.pad(3).of(cbW) - c.pad(3).of(0) : 0);
  }

  static final _glyphs = <String, double>{};

  /// How tall the letters of a font are, which can be more than the line.
  static double glyphs(CS c) =>
      c.fontSize *
      (_glyphs[c.family] ??= () {
        final b = ui.ParagraphBuilder(
          ui.ParagraphStyle(fontFamily: c.family, fontSize: 100),
        )..addText('H');
        final p = b.build()..layout(const ui.ParagraphConstraints(width: 1000));
        return p.height / 100;
      }());

  void _extent(Bx b, double cbW) {
    var r = 0.0, d = 0.0;
    void look(Bx p, double ox, double oy) {
      if (p.para != null) {
        r = math.max(
          r,
          ox +
              p.para!.x +
              (p.para!.p.longestLine.isFinite ? p.para!.p.longestLine : 0),
        );
        final lh = p.cs.lineHeight;
        d = math.max(
          d,
          oy +
              p.para!.y +
              p.para!.p.height +
              (lh == null ? 0 : math.max(0, (glyphs(p.cs) - lh) / 2)),
        );
      }
      for (final k in p.kids) {
        if (k.kind == Kind.text || k.kind == Kind.br) continue;
        if (k.kind == Kind.inline) {
          look(k, ox, oy);
          continue;
        }
        if (k.cs.abs) continue;
        r = math.max(r, ox + k.x + k.w + _mg(k, 1, 0));
        d = math.max(d, oy + k.y + k.h + _mg(k, 2, 0));
        if (!k.cs.clips && k.kind != Kind.replaced) look(k, ox + k.x, oy + k.y);
      }
    }

    look(b, 0, 0);
    b.scrollW = math.max(
      b.clientW,
      r - b.cs.border(3) + (b.cs.scrolls ? b.cs.pad(1).of(cbW) : 0),
    );
    b.scrollH = math.max(
      b.clientH,
      d - b.cs.border(0) + (b.cs.scrolls ? b.cs.pad(2).of(cbW) : 0),
    );
  }

  /// Places everything that is positioned by hand inside [b].
  void _abs(Bx b) {
    if (b.absKids.isEmpty) return;
    final l = b.cs.border(3),
        t = b.cs.border(0),
        cw = b.clientW,
        ch = b.clientH;
    for (final a in b.absKids) {
      placeAbs(b, a, l, t, cw, ch);
      if (b.cs.scrolls || b.cs.clips) {
        b.scrollW = math.max(b.scrollW, a.ox - l + a.w);
        b.scrollH = math.max(b.scrollH, a.oy - t + a.h);
      }
    }
  }

  void placeAbs(Bx b, Bx a, double l, double t, double cw, double ch) {
    final cs = a.cs,
        left = cs.inset(3),
        right = cs.inset(1),
        top = cs.inset(0),
        bottom = cs.inset(2);
    final ml = _mg(a, 3, cw),
        mr = _mg(a, 1, cw),
        mt = _mg(a, 0, cw),
        mb = _mg(a, 2, cw);
    double? w = _specW(a, cw), h = _specH(a, cw, ch);
    final lr = !left.auto && !right.auto, tb = !top.auto && !bottom.auto;
    final ar = cs.raw('aspect-ratio') != null;
    if (w == null && lr && a.kind != Kind.replaced && !(ar && h != null)) {
      w = math.max(0, cw - left.of(cw) - right.of(cw) - ml - mr);
    }
    if (h == null && tb && a.kind != Kind.replaced && !ar) {
      h = math.max(0, ch - top.of(ch) - bottom.of(ch) - mt - mb);
    }
    if (w != null) w = _clampW(a, w, cw);
    if (h != null) h = _clampH(a, h, ch);
    final avail =
        cw - (left.auto ? 0 : left.of(cw)) - (right.auto ? 0 : right.of(cw));
    if (w == null) {
      // shrink to fit in the room that is left
      if (a.kind == Kind.replaced) {
        run(a, cw, ch, h: h);
      } else {
        if (a.dirty) a._maxC = a._minC = null;
        final keep = avail - ml - mr, mc = maxContent(a);
        final ww = mc <= keep ? mc : math.max(minContent(a), keep);
        run(a, cw, ch, w: _clampW(a, (ww * 64).ceil() / 64, cw), h: h);
      }
    } else {
      run(a, cw, ch, w: w, h: h);
    }
    // where it would have been without a position of its own
    var ox = 0.0, oy = 0.0;
    for (var p = a.up; p != null && p != b; p = p.up) {
      if (p.kind == Kind.inline) continue;
      ox += p.x;
      oy += p.y;
    }
    double x, y;
    if (!left.auto) {
      x = l + left.of(cw) + ml;
      if (lr && cs.margin(3).auto && cs.margin(1).auto) {
        x = l + left.of(cw) + (cw - left.of(cw) - right.of(cw) - a.w) / 2;
      }
    } else if (!right.auto) {
      x = l + cw - right.of(cw) - a.w - mr;
    } else {
      x = ox + a.sx + ml;
    }
    if (!top.auto) {
      y = t + top.of(ch) + mt;
      if (tb && cs.margin(0).auto && cs.margin(2).auto) {
        y = t + top.of(ch) + (ch - top.of(ch) - bottom.of(ch) - a.h) / 2;
      }
    } else if (!bottom.auto) {
      y = t + ch - bottom.of(ch) - a.h - mb;
    } else {
      y = oy + a.sy + mt;
    }
    a
      ..ox = x
      ..oy = y
      ..x = x - ox
      ..y = y - oy;
  }

  // ---------------------------------------------------------------- blocks and text
  double _block(Bx b, double cw, double? ch) {
    final pl = b.cs.pad(3).of(b.w) + b.cs.border(3),
        pt = b.cs.pad(0).of(b.w) + b.cs.border(0);
    b.para = null;
    for (final k in b.kids) {
      if (k.cs.abs && k.kind != Kind.text) {
        k.sx = pl;
        k.sy = pt;
      }
    }
    if (_isInline(b)) {
      final p = _para(b, cw, false);
      p.x = pl;
      p.y = pt;
      b.para = p;
      _placeAtoms(b, p);
      return p.p.height;
    }
    var y = 0.0, last = 0.0;
    for (final k in b.kids) {
      if (k.cs.abs) {
        k.sx = pl;
        k.sy = pt + y + last;
        continue;
      }
      run(k, cw, ch);
      final mt = _mg(k, 0, cw), mb = _mg(k, 2, cw);
      y +=
          math.max(last, mt) +
          (mt < 0 ? math.min(0, mt) + (last > 0 ? 0 : 0) : 0);
      final ml = k.cs.margin(3),
          mr = k.cs.margin(1),
          free = cw - k.w - _mg(k, 3, cw) - _mg(k, 1, cw);
      var x = _mg(k, 3, cw);
      if (ml.auto && mr.auto) {
        x = math.max(0, free / 2);
      } else if (ml.auto) {
        x = free;
      }
      k.x = pl + x;
      k.y = pt + y;
      _rel(k, cw, ch);
      y += k.h;
      last = mb;
    }
    return y + last;
  }

  /// position: relative moves a box without moving the others.
  void _rel(Bx k, double cw, double? ch) {
    if (k.cs.position != 'relative' || k.kind == Kind.text) return;
    final l = k.cs.inset(3),
        r = k.cs.inset(1),
        t = k.cs.inset(0),
        b = k.cs.inset(2);
    k.x += !l.auto
        ? l.of(cw)
        : !r.auto
        ? -r.of(cw)
        : 0;
    k.y += !t.auto
        ? t.of(ch ?? 0)
        : !b.auto
        ? -b.of(ch ?? 0)
        : 0;
  }

  static const _wt = {
    400: ui.FontWeight.w400,
    500: ui.FontWeight.w500,
    600: ui.FontWeight.w600,
    700: ui.FontWeight.w700,
    800: ui.FontWeight.w800,
    900: ui.FontWeight.w900,
  };

  static ui.TextStyle textStyle(CS c, {ui.Color? color}) {
    final lh = c.lineHeight,
        sh = c.raw('text-shadow'),
        dec = <ui.TextDecoration>[];
    for (CS? p = c; p != null; p = p.parent) {
      final d = p.decl['text-decoration'] ?? '';
      if (d.contains('underline')) dec.add(ui.TextDecoration.underline);
      if (d.contains('line-through')) dec.add(ui.TextDecoration.lineThrough);
      if (const {
        'block',
        'flex',
        'grid',
        'inline-block',
        'inline-flex',
      }.contains(p.display)) {
        break;
      }
    }
    return ui.TextStyle(
      color: color ?? c.color,
      fontFamily: c.family,
      fontFamilyFallback: const ['Nunito', 'Symbols'],
      fontSize: math.max(c.fontSize, .01),
      fontWeight: _wt[c.weight] ?? ui.FontWeight.w400,
      fontStyle: c.raw('font-style') == 'italic'
          ? ui.FontStyle.italic
          : ui.FontStyle.normal,
      height: lh == null || c.fontSize <= 0 ? null : lh / c.fontSize,
      leadingDistribution: ui.TextLeadingDistribution.even,
      letterSpacing: c.lenZ('letter-spacing').px,
      decoration: dec.isEmpty ? null : ui.TextDecoration.combine(dec),
      fontFeatures: c.raw('font-variant-numeric') == 'tabular-nums'
          ? const [ui.FontFeature.tabularFigures()]
          : null,
      shadows: sh == null || sh == 'none' ? null : shadowsOf(sh, c),
    );
  }

  static List<ui.Shadow> shadowsOf(String s, CS c) => c.memo(('tsh', s), () {
    return [
      for (final one in splitTop(s, ',').reversed)
        () {
          final l = <double>[];
          var col = c.color;
          for (final w in words(one)) {
            if (RegExp(r'^-?[\d.]').hasMatch(w)) {
              l.add(parseLen(w, c.fontSize).px);
            } else {
              col = parseColor(w, c.color);
            }
          }
          return ui.Shadow(
            offset: ui.Offset(l[0], l[1]),
            blurRadius: l.length > 2 ? l[2] * 1.15 : 0,
            color: col,
          );
        }(),
    ];
  });

  Para _para(Bx b, double width, bool natural) {
    final cs = b.cs, lh = cs.lineHeight;
    final over = cs.raw('text-overflow') == 'ellipsis';
    final pb = ui.ParagraphBuilder(
      ui.ParagraphStyle(
        textAlign: switch (cs.str('text-align', 'left')) {
          'center' => ui.TextAlign.center,
          'right' || 'end' => ui.TextAlign.right,
          _ => ui.TextAlign.left,
        },
        textDirection: ui.TextDirection.ltr,
        fontFamily: cs.family,
        fontSize: math.max(cs.fontSize, .01),
        height: lh == null || cs.fontSize <= 0 ? null : lh / cs.fontSize,
        strutStyle: cs.fontSize <= 0
            ? null
            : ui.StrutStyle(
                fontFamily: cs.family,
                fontFamilyFallback: const ['Nunito'],
                fontSize: cs.fontSize,
                height: lh == null ? null : lh / cs.fontSize,
                leadingDistribution: ui.TextLeadingDistribution.even,
                fontWeight: _wt[cs.weight],
              ),
        maxLines: over ? 1 : null,
        ellipsis: over ? '…' : null,
      ),
    );
    final text = StringBuffer(), spans = <(Bx, int, int)>[], atoms = <Bx>[];
    var space = true, pending = false; // spaces at the start of a line vanish
    final anywhere = const {
      'anywhere',
      'break-word',
    }.contains(cs.raw('overflow-wrap'));
    var atomMax = 0.0;
    void flush(CS c) {
      if (!pending) return;
      pb.pushStyle(textStyle(c));
      pb.addText(' ');
      pb.pop();
      text.write(' ');
      pending = false;
    }

    void walk(Bx k, CS c) {
      for (final n in k.kids) {
        if (n.cs.abs && n.kind != Kind.text) continue;
        switch (n.kind) {
          case Kind.text:
            final pre = (c.raw('white-space') ?? '').startsWith('pre');
            var t = n.text;
            final up = c.raw('text-transform');
            if (up == 'uppercase') t = t.toUpperCase();
            if (pre) {
              flush(c);
              pb.pushStyle(textStyle(c));
              pb.addText(t);
              pb.pop();
              text.write(t);
              space = t.endsWith('\n');
              break;
            }
            final sb = StringBuffer();
            for (final w in t.split(RegExp(r'[ \n\t\r]')).indexed) {
              if (w.$1 > 0 && !space) {
                pending = true;
                space = true;
              }
              if (w.$2.isEmpty) continue;
              if (pending) {
                if (sb.isEmpty) {
                  flush(c);
                } else {
                  sb.write(' ');
                  pending = false;
                }
              }
              sb.write(w.$2);
              space = false;
            }
            if (sb.isNotEmpty) {
              pb.pushStyle(textStyle(c));
              pb.addText(sb.toString());
              pb.pop();
              text.write(sb);
            }
          case Kind.br:
            pending = false;
            pb.pushStyle(textStyle(c));
            pb.addText('\n');
            pb.pop();
            text.write('\n');
            space = true;
          case Kind.inline:
            final s = text.length + (pending ? 1 : 0);
            walk(n, n.cs);
            spans.add((n, s, text.length));
          default:
            flush(c);
            if (natural || width == 0) {
              final ask = width == 0 ? minContent(n) : maxContent(n);
              run(n, ask, null, w: ask);
            } else {
              run(n, width, null, fit: true);
            }
            final ml = _mg(n, 3, n.w),
                mr = _mg(n, 1, n.w),
                mt = _mg(n, 0, n.w),
                mb = _mg(n, 2, n.w);
            final fw = n.w + ml + mr, fh = n.h + mt + mb;
            atomMax = math.max(atomMax, fw);
            final va = n.cs.raw('vertical-align') ?? 'baseline';
            var al = ui.PlaceholderAlignment.baseline;
            var base = mt + (lastBaseline(n) ?? n.h + mb);
            if (va == 'middle') {
              base = fh / 2 + cs.fontSize * .245;
            } else if (va == 'top' || va == 'text-top') {
              al = ui.PlaceholderAlignment.top;
            } else if (va == 'bottom' || va == 'text-bottom') {
              al = ui.PlaceholderAlignment.bottom;
            } else if (va == 'super') {
              base += cs.fontSize * .33;
            } else if (va == 'sub') {
              base -= cs.fontSize * .2;
            } else if (va != 'baseline') {
              final v = parseLen(va, n.cs.fontSize);
              base += v.of(n.cs.lineHeight ?? n.cs.fontSize * 1.2);
            }
            // a box that is pushed up or down still has to keep its height
            pb.addPlaceholder(
              math.max(0, fw),
              math.max(0, fh),
              al,
              baseline: ui.TextBaseline.alphabetic,
              baselineOffset: base,
            );
            atoms.add(n);
            text.write('\uFFFC');
            space = false;
        }
      }
    }

    walk(b, cs);
    final p = pb.build();
    p.layout(const ui.ParagraphConstraints(width: double.infinity));
    final maxW = p.maxIntrinsicWidth;
    final minW = cs.nowrap
        ? maxW
        : math.max(anywhere ? atomMax : p.minIntrinsicWidth, atomMax);
    if (!natural && width.isFinite) {
      final want = over
          ? width
          : cs.nowrap
          ? math.max(width, maxW + .5)
          : math.max(width, anywhere ? 0 : minW);
      p.layout(ui.ParagraphConstraints(width: want + .02));
    } else if (!natural) {
      p.layout(ui.ParagraphConstraints(width: maxW + 1));
    }
    return Para(text.toString(), p, spans, atoms, minW, maxW);
  }

  void _placeAtoms(Bx b, Para p) {
    final boxes = p.p.getBoxesForPlaceholders();
    // centred text that is wider than its box starts at the left edge
    for (var i = 0; i < p.atoms.length && i < boxes.length; i++) {
      final a = p.atoms[i], r = boxes[i];
      a.x = p.x + r.left + _mg(a, 3, a.w);
      a.y = p.y + r.top + _mg(a, 0, a.w);
      _rel(a, b.w, b.h);
    }
    for (final (s, from, to) in p.spans) {
      final l = to > from
          ? p.p.getBoxesForRange(from, to)
          : const <ui.TextBox>[];
      if (l.isEmpty) {
        s
          ..x = p.x
          ..y = p.y
          ..w = 0
          ..h = 0;
        continue;
      }
      var r = l[0].toRect();
      for (final x in l.skip(1)) {
        r = r.expandToInclude(x.toRect());
      }
      s
        ..x = p.x + r.left
        ..y = p.y + r.top
        ..w = r.width
        ..h = r.height;
    }
  }

  /// Where the last line of text in [b] stands, from its top.
  double? lastBaseline(Bx b) {
    if (b.kind == Kind.replaced || b.cs.clips && b.kind == Kind.block) {
      return null;
    }
    if (b.para != null) {
      final m = b.para!.p.computeLineMetrics();
      if (m.isEmpty || b.para!.text.isEmpty) return null;
      return b.para!.y + m.last.baseline;
    }
    final l = b.flow.where((k) => k.kind != Kind.text).toList();
    for (final k in b.kind == Kind.flex ? l : l.reversed) {
      final x = lastBaseline(k);
      if (x != null) return k.y + x;
    }
    return null;
  }

  double? firstBaseline(Bx b) {
    if (b.kind == Kind.replaced) return null;
    if (b.para != null) {
      final m = b.para!.p.computeLineMetrics();
      return m.isEmpty ? null : b.para!.y + m.first.baseline;
    }
    for (final k in b.flow) {
      final x = firstBaseline(k);
      if (x != null) return k.y + x;
    }
    return null;
  }

  // ---------------------------------------------------------------- flex
  double _flex(Bx b, double cw, double? ch) {
    final cs = b.cs,
        dir = cs.str('flex-direction', 'row'),
        row = !dir.startsWith('col'),
        rev = dir.endsWith('reverse');
    final gapM = (row ? cs.lenZ('column-gap') : cs.lenZ('row-gap')).of(
      row ? cw : ch ?? 0,
    );
    final gapC = (row ? cs.lenZ('row-gap') : cs.lenZ('column-gap')).of(
      row ? ch ?? 0 : cw,
    );
    final wrap = cs.str('flex-wrap', 'nowrap').startsWith('wrap');
    final ai = cs.str('align-items', 'stretch'),
        jc = cs.str('justify-content', 'flex-start');
    final pl = cs.pad(3).of(b.w) + cs.border(3),
        pt = cs.pad(0).of(b.w) + cs.border(0);
    final items = [for (final k in b.flow) _Flex(k)];
    if (items.any((i) => i.b.cs.raw('order') != null)) {
      final o = items.indexed.toList()
        ..sort((p, q) {
          final d = p.$2.b.cs
              .dbl('order', 0)
              .compareTo(q.$2.b.cs.dbl('order', 0));
          return d != 0 ? d : p.$1 - q.$1;
        });
      items.setAll(0, [for (final x in o) x.$2]);
    }
    final main = row ? cw : ch;
    String alignOf(Bx k) {
      final s = k.cs.raw('align-self');
      return s == null || s == 'auto' ? ai : s;
    }

    for (final i in items) {
      final k = i.b, c = k.cs;
      i
        ..m0 = _mg(k, row ? 3 : 0, cw)
        ..m1 = _mg(k, row ? 1 : 2, cw)
        ..c0 = _mg(k, row ? 0 : 3, cw)
        ..c1 = _mg(k, row ? 2 : 1, cw)
        ..a0 = c.margin(row ? 3 : 0).auto
        ..a1 = c.margin(row ? 1 : 2).auto
        ..grow = c.dbl('flex-grow', 0)
        ..shrink = c.dbl('flex-shrink', 1)
        ..align = alignOf(k);
      final fb = c.len('flex-basis');
      double? basis;
      if (!fb.auto && (!fb.rel || main != null)) {
        basis = math.max(
          fb.of(main ?? 0),
          _pb(k, cw, row ? 1 : 0, row ? 3 : 2),
        );
      }
      if (row) {
        basis ??= _specW(k, cw);
        if (basis == null && k.kind == Kind.replaced ||
            basis == null && c.raw('aspect-ratio') != null) {
          final sh =
              ch != null &&
                  i.align == 'stretch' &&
                  c.len('height').auto &&
                  k.kind != Kind.replaced
              ? ch - i.c0 - i.c1
              : null;
          run(k, cw, ch, h: sh);
          if (k.kind == Kind.replaced ||
              _specH(k, cw, ch) != null ||
              sh != null) {
            basis = k.w;
          }
        }
        if (basis == null) {
          if (k.dirty) k._maxC = k._minC = null;
          basis = maxContent(k) + _pctPad(k, cw);
        }
        if (c.len('min-width').auto && !c.clips) {
          // what does not fit on a line is the least it can shrink to
          i.min = math.min(
            minContent(k) + _pctPad(k, cw),
            _specW(k, cw) ?? double.infinity,
          );
        }
        i.base = basis;
        i.hyp = _clampW(k, basis, cw);
      } else {
        final st =
            i.align == 'stretch' &&
            !c.margin(1).auto &&
            !c.margin(3).auto &&
            c.len('width').auto;
        i.w =
            st && k.kind != Kind.replaced ||
                st &&
                    k.kind == Kind.replaced &&
                    c.len('height').auto == false &&
                    false
            ? _clampW(k, cw - i.c0 - i.c1, cw)
            : null;
        basis ??= _specH(k, cw, ch);
        if (basis == null || c.len('min-height').auto && !c.clips) {
          // the height of its content, which is also the least it can shrink to
          run(k, cw, ch, w: i.w, fit: i.w == null);
          final own = _specH(k, cw, ch);
          final content = own == null ? k.h : math.min(own, k.h);
          basis ??= k.h;
          if (!c.clips) {
            i.min = own != null && k.kind != Kind.replaced
                ? math.min(own, content)
                : content;
          }
          if (k.kind == Kind.replaced) i.min = own ?? 0;
          if (!c.len('min-height').auto) i.min = 0;
        }
        i.base = basis;
        i.hyp = math.max(i.min, _clampH(k, basis, ch));
      }
    }
    // lines
    final lines = <List<_Flex>>[];
    if (!wrap || main == null) {
      if (items.isNotEmpty) lines.add(items);
    } else {
      var cur = <_Flex>[], sum = 0.0;
      for (final i in items) {
        final s = i.hyp + i.m0 + i.m1;
        if (cur.isNotEmpty && sum + gapM + s > main + .01) {
          lines.add(cur);
          cur = [];
          sum = 0;
        }
        sum += s + (cur.isEmpty ? 0 : gapM);
        cur.add(i);
      }
      if (cur.isNotEmpty) lines.add(cur);
    }
    final cross = <double>[];
    var mainUsed = 0.0;
    for (final l in lines) {
      if (main != null) {
        _resolve(l, main - gapM * (l.length - 1), row, cw, ch);
      } else {
        for (final i in l) {
          i.size = i.hyp;
        }
      }
      var c = 0.0, up = 0.0, down = 0.0;
      for (final i in l) {
        final k = i.b;
        if (row) {
          run(k, cw, ch, w: i.size);
          i.cross = k.h;
          if (i.align == 'baseline') {
            final bl = firstBaseline(k) ?? k.h;
            i.bl = bl + i.c0;
            up = math.max(up, i.bl);
            down = math.max(down, k.h + i.c1 - bl);
          }
        } else {
          run(k, cw, ch, w: i.w, h: i.size, fit: i.w == null);
          i.cross = k.w;
        }
        c = math.max(c, i.cross + i.c0 + i.c1);
      }
      c = math.max(c, up + down);
      cross.add(c);
      mainUsed = math.max(
        mainUsed,
        l.fold(0.0, (s, i) => s + i.size + i.m0 + i.m1) + gapM * (l.length - 1),
      );
    }
    final crossAvail = row ? ch : cw;
    var used =
            cross.fold(0.0, (s, c) => s + c) +
            gapC * math.max(0, lines.length - 1),
        at = 0.0,
        between = gapC;
    if (lines.length == 1 && !wrap && crossAvail != null) {
      cross[0] = crossAvail;
    } else if (crossAvail != null && lines.isNotEmpty) {
      final free = crossAvail - used, ac = cs.str('align-content', 'stretch');
      if (ac == 'stretch' || ac == 'normal') {
        if (free > 0) {
          for (var i = 0; i < cross.length; i++) {
            cross[i] += free / cross.length;
          }
        }
      } else {
        (at, between) = _spread(ac, free, lines.length, gapC);
      }
    }
    for (final (li, l) in lines.indexed) {
      final c = cross[li], m = main ?? mainUsed;
      var free =
          m -
          l.fold(0.0, (s, i) => s + i.size + i.m0 + i.m1) -
          gapM * (l.length - 1);
      final autos = l.fold(0, (s, i) => s + (i.a0 ? 1 : 0) + (i.a1 ? 1 : 0));
      var p = 0.0, g = gapM;
      if (autos > 0 && free > 0) {
        final e = free / autos;
        for (final i in l) {
          if (i.a0) i.m0 += e;
          if (i.a1) i.m1 += e;
        }
      } else {
        (p, g) = _spread(
          rev && jc == 'flex-start' ? 'flex-start' : jc,
          free,
          l.length,
          gapM,
        );
      }
      var base = 0.0;
      for (final i in l) {
        if (i.align == 'baseline') base = math.max(base, i.bl);
      }
      for (final i in l) {
        final k = i.b, kc = k.cs;
        p += i.m0;
        final mc0 = kc.margin(row ? 0 : 3).auto,
            mc1 = kc.margin(row ? 2 : 1).auto;
        if (row &&
            i.align == 'stretch' &&
            kc.len('height').auto &&
            !mc0 &&
            !mc1 &&
            !(k.kind == Kind.replaced && kc.raw('aspect-ratio') != null)) {
          final want = _clampH(k, c - i.c0 - i.c1, ch);
          if ((want - k.h).abs() > .01) run(k, cw, ch, w: i.size, h: want);
          i.cross = k.h;
        }
        final room = c - i.cross - i.c0 - i.c1;
        var q = i.c0;
        if (mc0 && mc1) {
          q += room / 2;
        } else if (mc0) {
          q += room;
        } else {
          q += switch (i.align) {
            'center' => room / 2,
            'flex-end' || 'end' => room,
            'baseline' => base - i.bl,
            _ => 0,
          };
        }
        final pos = rev ? m - p - i.size : p;
        k.x = pl + (row ? pos : at + q);
        k.y = pt + (row ? at + q : pos);
        _rel(k, cw, ch);
        p += i.size + i.m1 + g;
      }
      at += c + between;
    }
    // boxes placed by hand that have no position of their own
    for (final k in b.kids) {
      if (!k.cs.abs || k.kind == Kind.text) continue;
      run(k, cw, ch, fit: true);
      final mx = row ? jc : alignOf(k),
          my = row ? alignOf(k) : jc,
          hh = ch ?? used;
      double f(String s, double room) => switch (s) {
        'center' || 'space-around' || 'space-evenly' => room / 2,
        'flex-end' || 'end' => room,
        _ => 0,
      };
      k.sx = pl + f(mx, cw - k.w - _mg(k, 1, cw) - _mg(k, 3, cw));
      k.sy = pt + f(my, hh - k.h - _mg(k, 0, cw) - _mg(k, 2, cw));
    }
    return row ? (lines.isEmpty ? 0 : used) : mainUsed;
  }

  (double, double) _spread(String how, double free, int n, double gap) {
    switch (how) {
      case 'center':
        return (free / 2, gap);
      case 'flex-end' || 'end' || 'right':
        return (free, gap);
      case 'space-between':
        return n > 1 && free > 0 ? (0, gap + free / (n - 1)) : (0, gap);
      case 'space-around':
        return free > 0 ? (free / n / 2, gap + free / n) : (free / 2, gap);
      case 'space-evenly':
        return free > 0
            ? (free / (n + 1), gap + free / (n + 1))
            : (free / 2, gap);
    }
    return (0, gap);
  }

  void _resolve(List<_Flex> l, double room, bool row, double cw, double? ch) {
    final total = l.fold(0.0, (s, i) => s + i.hyp + i.m0 + i.m1),
        grow = total < room;
    for (final i in l) {
      i.frozen =
          (grow ? i.grow : i.shrink) == 0 ||
          (grow ? i.base > i.hyp : i.base < i.hyp);
      i.size = i.hyp;
    }
    while (l.any((i) => !i.frozen)) {
      var free = room, sum = 0.0, scaled = 0.0;
      for (final i in l) {
        free -= i.m0 + i.m1 + (i.frozen ? i.size : i.base);
        if (!i.frozen) {
          sum += grow ? i.grow : i.shrink;
          scaled += i.shrink * i.base;
        }
      }
      if (sum < 1 && sum > 0) free *= sum;
      var viol = 0.0;
      for (final i in l.where((i) => !i.frozen)) {
        var s = i.base;
        if (free != 0) {
          s += grow
              ? free * i.grow / sum
              : (scaled == 0 ? 0 : free * i.shrink * i.base / scaled);
        }
        final c = math.max(
          i.min,
          row ? _clampW(i.b, s, cw) : _clampH(i.b, s, ch),
        );
        i.viol = c - s;
        viol += i.viol;
        i.size = c;
      }
      for (final i in l.where((i) => !i.frozen)) {
        if (viol.abs() < 1e-6 ||
            viol > 0 && i.viol > 0 ||
            viol < 0 && i.viol < 0) {
          i.frozen = true;
        }
      }
    }
  }

  // ---------------------------------------------------------------- grid
  double _grid(Bx b, double cw, double? ch) {
    final g = _Grid(
      this,
      b,
      b.flow
          .where((k) => k.kind != Kind.text || k.text.trim().isNotEmpty)
          .toList(),
      cw,
      cw,
    );
    return g.place(ch);
  }

  // ---------------------------------------------------------------- tables
  List<List<Bx>> _rows(Bx b) => [
    for (final k in b.kids)
      if (k.cs.display == 'table-row')
        k.kids.where((c) => c.kind != Kind.text).toList()
      else if (k.cs.display == 'table-row-group')
        ..._rows(k),
  ];
  Iterable<Bx> _rowBoxes(Bx b) sync* {
    for (final k in b.kids) {
      if (k.cs.display == 'table-row') {
        yield k;
      } else if (k.cs.display == 'table-row-group') {
        yield* _rowBoxes(k);
      }
    }
  }

  (List<double>, List<double>) _tableCols(Bx b) {
    final rows = _rows(b), n = rows.fold(0, (m, r) => math.max(m, r.length));
    final mn = List.filled(n, 0.0), mx = List.filled(n, 0.0);
    for (final r in rows) {
      for (final (i, c) in r.indexed) {
        mn[i] = math.max(mn[i], minContent(c));
        mx[i] = math.max(mx[i], maxContent(c));
      }
    }
    return (mn, mx);
  }

  double _table(Bx b, double cw) {
    final (mn, mx) = _tableCols(b);
    final sumMax = mx.fold(0.0, (a, c) => a + c),
        sumMin = mn.fold(0.0, (a, c) => a + c);
    final w = [
      for (var i = 0; i < mn.length; i++)
        sumMax <= cw
            ? mx[i] + (sumMax == 0 ? 0 : (cw - sumMax) * mx[i] / sumMax)
            : mn[i] +
                  (sumMax == sumMin
                      ? 0
                      : (cw - sumMin) * (mx[i] - mn[i]) / (sumMax - sumMin)),
    ];
    final pl = b.cs.pad(3).of(b.w) + b.cs.border(3),
        pt = b.cs.pad(0).of(b.w) + b.cs.border(0);
    var y = pt;
    for (final r in _rowBoxes(b)) {
      final cells = r.kids.where((c) => c.kind != Kind.text).toList();
      var x = 0.0, h = 0.0;
      for (final (i, c) in cells.indexed) {
        run(c, w[i], null, w: w[i]);
        c
          ..x = x
          ..y = 0;
        x += w[i];
        h = math.max(h, c.h);
      }
      for (final (i, c) in cells.indexed) {
        final d = h - c.h;
        if (d > 0) {
          run(c, w[i], null, w: w[i], h: h);
          c.para?.y += d / 2;
          for (final k in c.flow) {
            k.y += d / 2;
          }
        }
      }
      // rows sit straight on the table, whatever group they are in
      for (var p = r.up; p != null && p != b; p = p.up) {
        p
          ..x = 0
          ..y = 0
          ..w = cw
          ..h = 0;
      }
      r
        ..x = pl
        ..y = y
        ..w = x
        ..h = h
        ..dirty = false;
      y += h;
    }
    return y - pt;
  }
}

class _Flex {
  _Flex(this.b);
  final Bx b;
  double m0 = 0,
      m1 = 0,
      c0 = 0,
      c1 = 0,
      grow = 0,
      shrink = 1,
      min = 0,
      base = 0,
      hyp = 0,
      size = 0,
      cross = 0,
      viol = 0,
      bl = 0;
  double? w;
  bool a0 = false, a1 = false, frozen = false;
  String align = '';
}

class _Track {
  _Track(this.min, this.max, this.fr);
  final Len? min, max; // null: as big as the content
  final double fr;
  double size = 0, lo = 0, hi = 0;
}

class _Grid {
  _Grid(this.l, this.b, this.items, double? cw, this.w) {
    final cs = b.cs;
    gx = cs.lenZ('column-gap').of(cw ?? 0);
    gy = cs.lenZ('row-gap').of(0);
    column = cs.str('grid-auto-flow', 'row').contains('column');
    cols = _tracks(cs.raw('grid-template-columns'), cw, gx, cs);
    rows = _tracks(cs.raw('grid-template-rows'), null, gy, cs);
    if (!column && cols.isEmpty) cols.add(_Track(null, null, 0));
    if (column && rows.isEmpty) rows.add(_Track(null, null, 0));
    _placeCells();
  }
  final Layout l;
  final Bx b;
  final List<Bx> items;
  final double w;
  late final double gx, gy;
  late final bool column;
  late final List<_Track> cols, rows;
  final cells = <(Bx, int, int, int, int)>[]; // box, column, row, columns, rows

  static List<_Track> _tracks(String? t, double? cw, double gap, CS cs) {
    if (t == null || t == 'none') return [];
    final out = <_Track>[];
    _Track one(String s) {
      if (s.startsWith('minmax(')) {
        final p = splitTop(s.substring(7, s.length - 1), ',');
        final a = one(p[0]), z = one(p[1]);
        return _Track(a.max ?? Len.zero, z.max, z.fr);
      }
      if (s.endsWith('fr')) {
        return _Track(
          Len.zero,
          null,
          double.parse(s.substring(0, s.length - 2)),
        );
      }
      if (s == 'auto' || s.endsWith('-content')) return _Track(null, null, 0);
      final x = parseLen(s, cs.fontSize);
      return _Track(x, x, 0);
    }

    for (final s in words(t)) {
      if (s.startsWith('repeat(')) {
        final p = splitTop(s.substring(7, s.length - 1), ','),
            what = words(p.sublist(1).join(','));
        var n = int.tryParse(p[0]);
        if (n == null) {
          final tr = one(what[0]), m = (tr.min ?? Len.zero).of(cw ?? 0);
          n = cw == null || m <= 0
              ? 1
              : math.max(1, ((cw + gap) / (m + gap)).floor());
        }
        for (var i = 0; i < n; i++) {
          out.addAll(what.map(one));
        }
      } else {
        out.add(one(s));
      }
    }
    return out;
  }

  void _placeCells() {
    final used = <(int, int)>{};
    (int?, int) span(String? v, int n) {
      if (v == null || v == 'auto') return (null, 1);
      final p = v.split('/').map((s) => s.trim()).toList();
      if (p[0].startsWith('span')) {
        return (null, int.parse(p[0].substring(4).trim()));
      }
      final a = int.parse(p[0]), s = a < 0 ? n + 1 + a : a - 1;
      if (p.length < 2) return (s, 1);
      if (p[1].startsWith('span')) {
        return (s, int.parse(p[1].substring(4).trim()));
      }
      final z = int.parse(p[1]), e = z < 0 ? n + 1 + z : z - 1;
      return (s, math.max(1, e - s));
    }

    var at = 0;
    final n = column ? rows.length : cols.length;
    for (final k in items) {
      final (c, cs) = span(k.cs.raw('grid-column'), cols.length);
      final (r, rs) = span(k.cs.raw('grid-row'), rows.length);
      bool free(int x, int y) {
        for (var i = 0; i < cs; i++) {
          for (var j = 0; j < rs; j++) {
            if (used.contains((x + i, y + j))) return false;
          }
        }
        return true;
      }

      late int x, y;
      if (c != null && r != null) {
        (x, y) = (c, r);
      } else {
        for (var i = at; ; i++) {
          final m = i % n, o = i ~/ n;
          (x, y) = column ? (o, m) : (m, o);
          if (c != null && x != c || r != null && y != r) continue;
          final over = column ? y + rs > n && rs <= n : x + cs > n && cs <= n;
          if (!over && free(x, y)) {
            at = i;
            break;
          }
        }
      }
      for (var i = 0; i < cs; i++) {
        for (var j = 0; j < rs; j++) {
          used.add((x + i, y + j));
        }
      }
      cells.add((k, x, y, cs, rs));
      final ac = _tracks(
            b.cs.raw('grid-auto-columns') ?? 'auto',
            null,
            0,
            b.cs,
          ),
          ar = _tracks(b.cs.raw('grid-auto-rows') ?? 'auto', null, 0, b.cs);
      while (cols.length < x + cs) {
        cols.add(_Track(ac[0].min, ac[0].max, ac[0].fr));
      }
      while (rows.length < y + rs) {
        rows.add(_Track(ar[0].min, ar[0].max, ar[0].fr));
      }
    }
  }

  double _askW(Bx k, bool mx) {
    if (k.dirty) k._maxC = k._minC = null;
    return l._ask(k, mx);
  }

  double intrinsic(bool mx) {
    var s = 0.0;
    for (final (i, t) in cols.indexed) {
      var c = 0.0;
      if (t.min != null && identical(t.min, t.max) && !t.min!.rel) {
        c = t.min!.px;
      } else {
        for (final (k, x, _, cs, _) in cells) {
          if (x == i && cs == 1) c = math.max(c, _askW(k, mx));
        }
        if (t.min != null && !t.min!.rel) c = math.max(c, t.min!.px);
      }
      s += c;
      t.size = c;
    }
    // things over several columns
    for (final (k, x, _, cs, _) in cells) {
      if (cs == 1) continue;
      final have =
          [for (var i = x; i < x + cs; i++) cols[i].size]
              .fold(0.0, (a, c) => a + c) +
          gx * (cs - 1);
      s += math.max(0, _askW(k, mx) - have);
    }
    final fr = cols.fold(0.0, (a, t) => a + t.fr);
    if (fr > 0 && cols.length > 1) {
      final u = cols.fold(
        0.0,
        (a, t) => t.fr > 0 ? math.max(a, t.size / t.fr) : a,
      );
      s = cols.fold(0.0, (a, t) => a + (t.fr > 0 ? u * t.fr : t.size));
    }
    return s + gx * math.max(0, cols.length - 1);
  }

  void _size(
    List<_Track> t,
    double? room,
    double gap,
    double Function(int i, bool mx) ask,
    bool stretch,
  ) {
    for (final (i, x) in t.indexed) {
      final fixed = x.max != null && (!x.max!.rel || room != null);
      if (x.fr > 0) {
        x.size = (x.min ?? Len.zero).of(room ?? 0);
        x.lo = x.size;
      } else if (fixed && x.min != null) {
        x.size = math.max(x.min!.of(room ?? 0), x.max!.of(room ?? 0));
        x.lo = x.size;
      } else {
        x.hi = ask(i, true);
        x.lo = room == null ? x.hi : ask(i, false);
        x.size = x.hi;
      }
    }
    final gaps = gap * math.max(0, t.length - 1);
    if (room == null) {
      final u = t.indexed.fold(
        0.0,
        (a, e) => e.$2.fr > 0 ? math.max(a, ask(e.$1, true) / e.$2.fr) : a,
      );
      for (final x in t) {
        if (x.fr > 0) x.size = math.max(x.size, u * x.fr);
      }
      return;
    }
    var free = room - gaps - t.fold(0.0, (a, x) => a + x.size);
    if (free < 0) {
      final soft = t.fold(0.0, (a, x) => a + (x.fr > 0 ? 0 : x.size - x.lo));
      if (soft > 0) {
        final k = math.min(1, -free / soft);
        for (final x in t) {
          if (x.fr == 0) x.size -= (x.size - x.lo) * k;
        }
      }
      free = 0;
    }
    var fr = t.fold(0.0, (a, x) => a + x.fr);
    if (fr > 0) {
      final open = t.where((x) => x.fr > 0).toList();
      var share = free + open.fold(0.0, (a, x) => a + x.size);
      for (var again = true; again && open.isNotEmpty;) {
        again = false;
        for (final x in List.of(open)) {
          if (x.lo > share * x.fr / math.max(fr, 1)) {
            x.size = x.lo;
            share -= x.lo;
            fr -= x.fr;
            open.remove(x);
            again = true;
          }
        }
      }
      for (final x in open) {
        x.size = share * x.fr / math.max(fr, 1);
      }
    } else if (stretch && free > 0) {
      final a = t.where((x) => x.max == null && x.fr == 0).toList();
      for (final x in a) {
        x.size += free / a.length;
      }
    }
  }

  double place(double? ch) {
    final cs = b.cs,
        pl = cs.pad(3).of(b.w) + cs.border(3),
        pt = cs.pad(0).of(b.w) + cs.border(0);
    final jc = cs.str('justify-content', 'normal'),
        ac = cs.str('align-content', 'normal');
    double widest(int i, bool mx) {
      var c = 0.0;
      for (final (k, x, _, s, _) in cells) {
        if (x == i && s == 1) c = math.max(c, _askW(k, mx));
      }
      return c;
    }

    _size(cols, w, gx, widest, jc == 'normal' || jc == 'stretch');
    final usedW =
        cols.fold(0.0, (a, t) => a + t.size) +
        gx * math.max(0, cols.length - 1);
    final (x0, hx) = l._spread(jc, w - usedW, cols.length, gx);
    final cx = <double>[];
    var p = x0;
    for (final t in cols) {
      cx.add(p);
      p += t.size + hx;
    }
    double wOf(int x, int s) => cx[x + s - 1] + cols[x + s - 1].size - cx[x];
    String al(Bx k) {
      final s = k.cs.raw('align-self');
      return s == null || s == 'auto' ? cs.str('align-items', 'stretch') : s;
    }

    String ju(Bx k) {
      final s = k.cs.raw('justify-self');
      return s == null || s == 'auto' ? cs.str('justify-items', 'stretch') : s;
    }

    final nat = <Bx, double>{};
    for (final (k, x, _, s, _) in cells) {
      final cwid = wOf(x, s), auto = k.cs.len('width').auto;
      final st =
          auto &&
          (ju(k) == 'stretch' || ju(k) == 'normal') &&
          k.kind != Kind.replaced &&
          !k.cs.margin(1).auto &&
          !k.cs.margin(3).auto;
      final ww = st
          ? l._clampW(k, cwid - l._mg(k, 1, cwid) - l._mg(k, 3, cwid), cwid)
          : null;
      l.run(k, cwid, null, w: ww, fit: ww == null);
      nat[k] = k.h + l._mg(k, 0, cwid) + l._mg(k, 2, cwid);
    }
    double tall(int i, bool mx) {
      var c = 0.0;
      for (final (k, _, y, _, s) in cells) {
        if (y == i && s == 1) c = math.max(c, nat[k]!);
      }
      return c;
    }

    _size(rows, ch, gy, tall, ac == 'normal' || ac == 'stretch');
    // no row gets lower than what is in it
    for (final (i, t) in rows.indexed) {
      if (t.fr > 0 && ch != null) {
        t.size = math.max(
          t.size,
          rows.length == 1 ? 0 : math.min(tall(i, true), t.size),
        );
      }
    }
    for (final (k, _, y, _, s) in cells) {
      if (s == 1) continue;
      final have =
          [for (var i = y; i < y + s; i++) rows[i].size]
              .fold(0.0, (a, c) => a + c) +
          gy * (s - 1);
      if (nat[k]! > have) rows[y + s - 1].size += nat[k]! - have;
    }
    final usedH =
        rows.fold(0.0, (a, t) => a + t.size) +
        gy * math.max(0, rows.length - 1);
    final (y0, hy) = ch == null
        ? (0.0, gy)
        : l._spread(ac, ch - usedH, rows.length, gy);
    final cy = <double>[];
    p = y0;
    for (final t in rows) {
      cy.add(p);
      p += t.size + hy;
    }
    for (final (k, x, y, sx, sy) in cells) {
      final cwid = wOf(x, sx),
          chei = cy[y + sy - 1] + rows[y + sy - 1].size - cy[y];
      final mt = l._mg(k, 0, cwid),
          mb = l._mg(k, 2, cwid),
          ml = l._mg(k, 3, cwid),
          mr = l._mg(k, 1, cwid);
      final a = al(k),
          auto = k.cs.len('height').auto,
          pct = k.cs.len('height').rel;
      if (auto &&
          (a == 'stretch' || a == 'normal') &&
          k.kind != Kind.replaced &&
          k.cs.raw('aspect-ratio') == null) {
        final hh = l._clampH(k, chei - mt - mb, chei);
        if ((hh - k.h).abs() > .01) l.run(k, cwid, chei, w: k.w, h: hh);
      } else if (pct || k.cs.len('max-height').rel) {
        l.run(k, cwid, chei, w: k.kind == Kind.replaced ? null : k.w);
      }
      double f(String s, double room, bool m0, bool m1) =>
          m0 && m1 || s == 'center'
          ? room / 2
          : m0 || s == 'end' || s == 'flex-end'
          ? room
          : 0;
      k.x =
          pl +
          cx[x] +
          ml +
          f(
            ju(k),
            cwid - k.w - ml - mr,
            k.cs.margin(3).auto,
            k.cs.margin(1).auto,
          );
      k.y =
          pt +
          cy[y] +
          mt +
          f(a, chei - k.h - mt - mb, k.cs.margin(0).auto, k.cs.margin(2).auto);
      l._rel(k, cwid, chei);
    }
    for (final k in b.kids) {
      if (k.cs.abs && k.kind != Kind.text) {
        l.run(k, w, ch, fit: true);
        double f(String s, double room) => s == 'center'
            ? room / 2
            : s == 'end'
            ? room
            : 0;
        k.sx = pl + f(ju(k), w - k.w);
        k.sy = pt + f(al(k), (ch ?? usedH) - k.h);
      }
    }
    return usedH;
  }
}
