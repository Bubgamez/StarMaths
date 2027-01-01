/// Draws the boxes, and finds which one a finger is on.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'canvas.dart';
import 'css.dart';
import 'dom.dart';
import 'images.dart';
import 'layout.dart';
import 'svg.dart';

class _Clip {
  _Clip(this.box, this.r);
  final Bx box;
  final ui.RRect r;
}

class _Item {
  _Item(this.b, this.at, this.clips, this.z, this.n);
  final Bx b;
  final ui.Offset at; // the top left corner of the box
  final List<_Clip> clips;
  final int z, n;
}

class Painter {
  Painter(this.images, double Function() now) : svg = SvgPainter(images, now);
  final ImageStore images;
  final SvgPainter svg;
  static final _q = ui.Paint()..filterQuality = ui.FilterQuality.medium;

  // ---------------------------------------------------------------- order
  static bool _late(Bx k) =>
      k.kind != Kind.text &&
      k.kind != Kind.br &&
      (k.cs.positioned || k.cs.context);

  /// Everything that is drawn after the normal flow, in the order it is drawn.
  (List<_Item>, List<_Item>) _layers(Bx ctx) {
    final l = <_Item>[];
    void walk(Bx b, ui.Offset o, List<_Clip> clips) {
      if (b.kids.isEmpty) return;
      var inner = clips;
      var at = o;
      if (b.kind != Kind.inline) {
        if (b.cs.clips && b != ctx) inner = [...clips, _Clip(b, _clipOf(b, o))];
        if (b.el != null && (b.cs.scrolls || b.cs.clips)) {
          at = o - ui.Offset(b.el!.scrollLeft, b.el!.scrollTop);
        }
      }
      for (final k in b.kids) {
        if (k.kind == Kind.text || k.kind == Kind.br) continue;
        final p = k.kind == Kind.inline ? at : at + ui.Offset(k.x, k.y);
        if (_late(k)) {
          // a hand-placed box is not cut by a box that does not hold it
          final c = k.cs.abs && inner.isNotEmpty
              ? [
                  for (final x in inner)
                    if (x.box.holds) x,
                ]
              : inner;
          final own = k.cs.context;
          l.add(_Item(k, p, c, own ? k.cs.zIndex ?? 0 : 0, l.length));
          if (!own) walk(k, p, c);
        } else {
          walk(k, p, inner);
        }
      }
    }

    walk(ctx, ui.Offset.zero, const []);
    if (l.length > 1) l.sort((a, b) => a.z != b.z ? a.z - b.z : a.n - b.n);
    final cut = l.indexWhere((i) => i.z >= 0);
    return cut <= 0 ? (const [], l) : (l.sublist(0, cut), l.sublist(cut));
  }

  ui.RRect _rr(Bx b, ui.Rect r) {
    ui.Radius q(int i) {
      final (x, y) = b.cs.radius(i, b.w, b.h);
      return ui.Radius.elliptical(x, y);
    }

    if (b.cs.raw('border-top-left-radius') == null &&
        b.cs.raw('border-top-right-radius') == null &&
        b.cs.raw('border-bottom-left-radius') == null &&
        b.cs.raw('border-bottom-right-radius') == null) {
      return ui.RRect.fromRectXY(r, 0, 0);
    }
    return ui.RRect.fromRectAndCorners(
      r,
      topLeft: q(0),
      topRight: q(1),
      bottomRight: q(2),
      bottomLeft: q(3),
    ).scaleRadii();
  }

  static ui.RRect _in(ui.RRect r, double t, double ri, double bo, double l) {
    ui.Radius q(ui.Radius x, double a, double b) =>
        ui.Radius.elliptical(math.max(0, x.x - a), math.max(0, x.y - b));
    return ui.RRect.fromLTRBAndCorners(
      r.left + l,
      r.top + t,
      math.max(r.left + l, r.right - ri),
      math.max(r.top + t, r.bottom - bo), //
      topLeft: q(r.tlRadius, l, t),
      topRight: q(r.trRadius, ri, t),
      bottomRight: q(r.brRadius, ri, bo),
      bottomLeft: q(r.blRadius, l, bo),
    );
  }

  ui.RRect _clipOf(Bx b, ui.Offset o) => _in(
    _rr(b, o & ui.Size(b.w, b.h)),
    b.cs.border(0),
    b.cs.border(1),
    b.cs.border(2),
    b.cs.border(3),
  );

  // ---------------------------------------------------------------- drawing
  void root(ui.Canvas c, Bx b) => _context(c, b, ui.Offset(b.x, b.y));

  ui.Offset _origin(CS cs, double w, double h) {
    final o = words(cs.raw('transform-origin') ?? '50% 50%');
    double one(String s, double base) => switch (s) {
      'center' => base / 2,
      'left' || 'top' => 0,
      'right' || 'bottom' => base,
      _ => parseLen(s, cs.fontSize).of(base),
    };
    var x = o[0], y = o.length > 1 ? o[1] : 'center';
    if (x == 'top' || x == 'bottom' || y == 'left' || y == 'right') {
      (x, y) = (y, x);
    }
    return ui.Offset(one(x, w), one(y, h));
  }

  Mx matrix(Bx b) {
    if (!b.cs.hasTransform) return Mx.id;
    final o = _origin(b.cs, b.w, b.h);
    return Mx.move(o.dx, o.dy) *
        cssTransform(b.cs, b.w, b.h) *
        Mx.move(-o.dx, -o.dy);
  }

  void _context(ui.Canvas c, Bx b, ui.Offset at) {
    final cs = b.cs, o = cs.opacity;
    if (o <= 0) return;
    final m = matrix(b);
    if (m.a == 0 && m.b == 0 || m.c == 0 && m.d == 0) return;
    c.save();
    c.translate(at.dx, at.dy);
    if (!m.isId) c.transform(m.m4);
    var layers = 0;
    final f = cs.raw('filter');
    if (o < 1) {
      c.saveLayer(
        null,
        ui.Paint()..color = ui.Color.from(alpha: o, red: 0, green: 0, blue: 0),
      );
      layers++;
    }
    final cp = cs.raw('clip-path'), mask = cs.raw('mask');
    void body() {
      if (cp != null && cp != 'none') {
        final p = _clipPath(cp, b);
        if (p != null) c.clipPath(p);
      }
      if (mask != null) c.saveLayer(null, ui.Paint());
      _inside(c, b);
      if (mask != null) {
        c.saveLayer(null, ui.Paint()..blendMode = ui.BlendMode.dstIn);
        final l = expand('background', mask);
        _layer(
          c,
          ui.RRect.fromRectXY(ui.Rect.fromLTWH(0, 0, b.w, b.h), 0, 0),
          ui.Rect.fromLTWH(0, 0, b.w, b.h),
          cs,
          l['background-image']!,
          l['background-position']!,
          l['background-size']!,
          l['background-repeat']!,
        );
        c.restore();
        c.restore();
      }
    }

    if (f != null && f != 'none') layers += filterLayers(c, cs, f, body);
    body();
    for (; layers > 0; layers--) {
      c.restore();
    }
    c.restore();
  }

  ui.Path? _clipPath(String s, Bx b) {
    final (n, a) = parseFns(s).first;
    double x(String v, double base) => parseLen(v, b.cs.fontSize).of(base);
    switch (n) {
      case 'inset':
        final v = a.first == '' ? <String>[] : a,
            t = x(v[0], b.h),
            r = v.length > 1 ? x(v[1], b.w) : x(v[0], b.w);
        return ui.Path()..addRect(
          ui.Rect.fromLTRB(
            v.length > 3 ? x(v[3], b.w) : r,
            t,
            math.max(0, b.w - r),
            math.max(0, b.h - (v.length > 2 ? x(v[2], b.h) : t)),
          ),
        );
      case 'circle':
        final r = x(a[0], math.sqrt(b.w * b.w + b.h * b.h) / math.sqrt2);
        return ui.Path()..addOval(
          ui.Rect.fromCircle(
            center: ui.Offset(
              a.length > 2 ? x(a[2], b.w) : b.w / 2,
              a.length > 3 ? x(a[3], b.h) : b.h / 2,
            ),
            radius: r,
          ),
        );
      case 'polygon':
        return ui.Path()..addPolygon([
          for (final p in a)
            () {
              final w = words(p);
              return ui.Offset(x(w[0], b.w), x(w[1], b.h));
            }(),
        ], true);
      case 'path':
        return parsePath(a.join(',').replaceAll(RegExp('["\']'), ''));
    }
    return null;
  }

  /// The box itself and everything in it, in the order css gives.
  void _inside(ui.Canvas c, Bx b) {
    _decor(c, b, ui.Offset.zero);
    final clip = b.cs.clips && b.kind != Kind.replaced;
    if (clip) {
      c.save();
      c.clipRRect(_clipOf(b, ui.Offset.zero));
    }
    final (neg, pos) = _layers(b);
    for (final i in neg) {
      _item(c, i);
    }
    _flow(c, b, ui.Offset.zero);
    for (final i in pos) {
      _item(c, i);
    }
    if (clip) c.restore();
  }

  void _item(ui.Canvas c, _Item i) {
    if (i.clips.isNotEmpty) c.save();
    for (final x in i.clips) {
      c.clipRRect(x.r);
    }
    if (i.b.cs.context) {
      _context(c, i.b, i.at);
    } else {
      _box(c, i.b, i.at);
    }
    if (i.clips.isNotEmpty) c.restore();
  }

  void _box(ui.Canvas c, Bx b, ui.Offset o) {
    _decor(c, b, o);
    final clip = b.cs.clips && b.kind != Kind.replaced && b.kind != Kind.inline;
    if (clip) {
      c.save();
      c.clipRRect(_clipOf(b, o));
    }
    _flow(c, b, o);
    if (clip) c.restore();
  }

  void _flow(ui.Canvas c, Bx b, ui.Offset o) {
    if (b.kind != Kind.inline &&
        b.el != null &&
        b.pseudo.isEmpty &&
        (b.cs.clips)) {
      o -= ui.Offset(b.el!.scrollLeft, b.el!.scrollTop);
    }
    if (b.para != null && !b.cs.hidden) {
      c.drawParagraph(b.para!.p, o + ui.Offset(b.para!.x, b.para!.y));
    }
    for (final k in b.kids) {
      if (k.kind == Kind.text || k.kind == Kind.br || _late(k)) continue;
      if (k.kind == Kind.inline) {
        _flow(c, k, o);
      } else {
        _box(c, k, o + ui.Offset(k.x, k.y));
      }
    }
  }

  // ---------------------------------------------------------------- one box
  void _decor(ui.Canvas c, Bx b, ui.Offset o) {
    if (b.kind == Kind.inline || b.cs.hidden) return;
    final cs = b.cs, r = o & ui.Size(b.w, b.h), rr = _rr(b, r);
    final bg = cs.col('background-color'), img = cs.raw('background-image');
    final sh = cs.raw('box-shadow');
    final shadows = sh == null || sh == 'none' ? null : _shadows(cs, sh);
    if (shadows != null) {
      for (final s in shadows.reversed) {
        if (!s.$6) _outer(c, rr, s, bg.a >= 1);
      }
    }
    if (bg.a > 0) c.drawRRect(rr, ui.Paint()..color = bg);
    if (img != null && img != 'none') {
      final im = splitTop(img, ','),
          ps = splitTop(cs.str('background-position', '0% 0%'), ','),
          sz = splitTop(cs.str('background-size', 'auto'), ','),
          re = splitTop(cs.str('background-repeat', 'repeat'), ',');
      final px = cs.raw('background-position-x');
      final inner = ui.Rect.fromLTRB(
        r.left + cs.border(3),
        r.top + cs.border(0),
        math.max(r.left, r.right - cs.border(1)),
        math.max(r.top, r.bottom - cs.border(2)),
      );
      final mul = cs.raw('background-blend-mode') == 'multiply';
      for (var i = im.length - 1; i >= 0; i--) {
        var p = ps[i % ps.length];
        if (px != null) p = '$px ${words(p).length > 1 ? words(p)[1] : '0%'}';
        _layer(
          c,
          rr,
          inner,
          cs,
          im[i],
          p,
          sz[i % sz.length],
          re[i % re.length],
          multiply: mul,
        );
      }
    }
    if (shadows != null) {
      for (final s in shadows.reversed) {
        if (s.$6) {
          _inner(
            c,
            _in(rr, cs.border(0), cs.border(1), cs.border(2), cs.border(3)),
            s,
          );
        }
      }
    }
    _border(c, cs, rr);
    if (cs.raw('outline-style') != null && cs.raw('outline-style') != 'none') {
      final w = cs.lenZ('outline-width').px,
          d = cs.lenZ('outline-offset').px + w / 2;
      _line(
        c,
        rr.inflate(d),
        w,
        cs.col('outline-color', cs.color),
        cs.raw('outline-style')!,
      );
    }
    if (b.kind == Kind.replaced) _replaced(c, b, o, rr);
    if (cs.display == 'list-item' && b.para != null) _marker(c, b, o);
  }

  void _marker(ui.Canvas c, Bx b, ui.Offset o) {
    final t = b.cs.str('list-style-type', 'disc');
    if (t == 'none') return;
    final l = b.el!.parent!.els.where((e) => e.tag == 'li').toList(),
        s = t == 'decimal' ? '${l.indexOf(b.el!) + 1}.' : '•';
    final pb =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
          )
          ..pushStyle(Layout.textStyle(b.cs))
          ..addText(s);
    final p = pb.build()..layout(const ui.ParagraphConstraints(width: 60));
    c.drawParagraph(p, o + ui.Offset(-p.maxIntrinsicWidth - 8, b.para!.y));
  }

  static final _shCache =
      <(String, int), List<(double, double, double, double, ui.Color, bool)>>{};
  List<(double, double, double, double, ui.Color, bool)> _shadows(
    CS cs,
    String s,
  ) {
    if (_shCache.length > 2000) _shCache.clear();
    return _shCache[(s, cs.color.toARGB32())] ??= [
      for (final one in splitTop(s, ','))
        () {
          final l = <double>[];
          var col = cs.color, inset = false;
          for (final w in words(one)) {
            if (w == 'inset') {
              inset = true;
            } else if (RegExp(r'^-?[\d.]').hasMatch(w)) {
              l.add(parseLen(w, cs.fontSize).px);
            } else {
              col = parseColor(w, cs.color);
            }
          }
          while (l.length < 4) {
            l.add(0);
          }
          return (l[0], l[1], l[2], l[3], col, inset);
        }(),
    ];
  }

  void _outer(
    ui.Canvas c,
    ui.RRect r,
    (double, double, double, double, ui.Color, bool) s,
    bool solid,
  ) {
    final (x, y, blur, spread, col, _) = s;
    if (col.a == 0) return;
    final p = ui.Paint()..color = col;
    if (blur > 0) {
      p.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur / 2);
    }
    final t = (spread == 0 ? r : r.inflate(spread)).shift(ui.Offset(x, y));
    if (solid) {
      c.drawRRect(t, p);
      return;
    }
    c.save();
    c.clipPath(
      ui.Path()
        ..fillType = ui.PathFillType.evenOdd
        ..addRect(
          t.outerRect.inflate(blur * 2 + 20).expandToInclude(r.outerRect),
        )
        ..addRRect(r),
    );
    c.drawRRect(t, p);
    c.restore();
  }

  void _inner(
    ui.Canvas c,
    ui.RRect r,
    (double, double, double, double, ui.Color, bool) s,
  ) {
    final (x, y, blur, spread, col, _) = s;
    final p = ui.Paint()..color = col;
    if (blur > 0) {
      p.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur / 2);
    }
    c.save();
    c.clipRRect(r);
    final hole = r.deflate(spread).shift(ui.Offset(x, y));
    c.drawPath(
      ui.Path()
        ..fillType = ui.PathFillType.evenOdd
        ..addRect(
          r.outerRect.inflate(blur * 2 + x.abs() + y.abs() + spread.abs() + 20),
        )
        ..addRRect(hole),
      p,
    );
    c.restore();
  }

  void _line(ui.Canvas c, ui.RRect r, double w, ui.Color col, String style) {
    if (w <= 0 || col.a == 0) return;
    final p = ui.Paint()
      ..color = col
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = w;
    if (style == 'solid' || style == 'double') {
      c.drawRRect(r, p);
      return;
    }
    final path = ui.Path()..addRRect(r);
    if (style == 'dotted') {
      c.drawPath(
        dashed(path, [.01, w * 2], 0),
        p..strokeCap = ui.StrokeCap.round,
      );
    } else {
      final len = path.computeMetrics().fold(0.0, (a, m) => a + m.length),
          n = math.max(1, (len / (w * 3.5)).round());
      c.drawPath(dashed(path, [len / n * .58, len / n * .42], 0), p);
    }
  }

  void _border(ui.Canvas c, CS cs, ui.RRect r) {
    final t = cs.border(0),
        ri = cs.border(1),
        b = cs.border(2),
        l = cs.border(3);
    if (t + ri + b + l <= 0) return;
    final ct = cs.borderColor(0),
        cr = cs.borderColor(1),
        cb = cs.borderColor(2),
        cl = cs.borderColor(3),
        st = cs.borderStyle(0);
    if (t == ri && t == b && t == l && ct == cr && ct == cb && ct == cl) {
      if (ct.a == 0) return;
      if (st == 'solid') {
        c.drawDRRect(r, _in(r, t, ri, b, l), ui.Paint()..color = ct);
      } else {
        _line(c, r.deflate(t / 2), t, ct, st);
      }
      return;
    }
    final o = r.outerRect,
        i = ui.Rect.fromLTRB(
          o.left + l,
          o.top + t,
          math.max(o.left + l, o.right - ri),
          math.max(o.top + t, o.bottom - b),
        );
    final round =
        r.tlRadiusX > 0 ||
        r.trRadiusX > 0 ||
        r.blRadiusX > 0 ||
        r.brRadiusX > 0;
    c.save();
    if (round) {
      c.clipPath(
        ui.Path()
          ..fillType = ui.PathFillType.evenOdd
          ..addRRect(r)
          ..addRRect(_in(r, t, ri, b, l)),
      );
    }
    void side(double w, ui.Color col, List<ui.Offset> p, String style) {
      if (w <= 0 || col.a == 0) return;
      if (style == 'dashed' || style == 'dotted') {
        final a = ui.Offset.lerp(p[0], p[3], .5)!,
            z = ui.Offset.lerp(p[1], p[2], .5)!;
        c.drawPath(
          dashed(ui.Path()..addPolygon([a, z], false), [w * 2, w * 1.5], 0),
          ui.Paint()
            ..color = col
            ..style = ui.PaintingStyle.stroke
            ..strokeWidth = w,
        );
        return;
      }
      c.drawPath(ui.Path()..addPolygon(p, true), ui.Paint()..color = col);
    }

    side(t, ct, [
      o.topLeft,
      o.topRight,
      i.topRight,
      i.topLeft,
    ], cs.borderStyle(0));
    side(ri, cr, [
      o.topRight,
      o.bottomRight,
      i.bottomRight,
      i.topRight,
    ], cs.borderStyle(1));
    side(b, cb, [
      o.bottomRight,
      o.bottomLeft,
      i.bottomLeft,
      i.bottomRight,
    ], cs.borderStyle(2));
    side(l, cl, [
      o.bottomLeft,
      o.topLeft,
      i.topLeft,
      i.bottomLeft,
    ], cs.borderStyle(3));
    c.restore();
  }

  // ---------------------------------------------------------------- pictures and colours behind
  static String urlOf(String s) {
    var u = s.substring(4, s.length - 1).trim();
    if (u.startsWith('"') || u.startsWith("'")) {
      u = u.substring(1, u.length - 1);
    }
    return u;
  }

  final Map<String, El> _drawings = {};
  El drawing(String src) => _drawings[src] ??= () {
    final e = parseHtml(images.svg(src)!).whereType<El>().first;
    styleAlone(e, null);
    return e;
  }();

  void _layer(
    ui.Canvas c,
    ui.RRect clip,
    ui.Rect area,
    CS cs,
    String image,
    String pos,
    String size,
    String repeat, {
    bool multiply = false,
  }) {
    if (image == 'none' || area.isEmpty) return;
    final grad = image.contains('gradient(');
    double iw = area.width, ih = area.height;
    ui.Image? pic;
    El? draw;
    if (!grad) {
      if (!image.startsWith('url(')) {
        throw StateError('background "$image" of ${cs.decl}');
      }
      final u = urlOf(image);
      if (images.svg(u) != null) {
        draw = drawing(u);
        final v =
            (draw.attrs['viewbox'] ??
                    '0 0 ${draw.attrs['width'] ?? 24} ${draw.attrs['height'] ?? 24}')
                .split(RegExp(r'[ ,]+'))
                .map(double.parse)
                .toList();
        iw = double.tryParse(draw.attrs['width'] ?? '') ?? v[2];
        ih = double.tryParse(draw.attrs['height'] ?? '') ?? v[3];
      } else {
        pic = images.get(u);
        if (pic == null) return;
        iw = pic.width.toDouble();
        ih = pic.height.toDouble();
      }
    }
    var w = iw, h = ih;
    if (size == 'cover' || size == 'contain') {
      final k = size == 'cover'
          ? math.max(area.width / iw, area.height / ih)
          : math.min(area.width / iw, area.height / ih);
      w = iw * k;
      h = ih * k;
    } else if (size != 'auto') {
      final p = words(size),
          a = parseLen(p[0], cs.fontSize),
          b = p.length > 1 ? parseLen(p[1], cs.fontSize) : const Len.auto();
      if (!a.auto) w = a.of(area.width);
      if (!b.auto) h = b.of(area.height);
      if (a.auto && !b.auto) w = grad ? area.width : h * iw / ih;
      if (b.auto && !a.auto) h = grad ? area.height : w * ih / iw;
    }
    if (w <= 0 || h <= 0) return;
    final p = words(pos);
    double at(String s, double room) => switch (s) {
      'center' => room / 2,
      'left' || 'top' => 0,
      'right' || 'bottom' => room,
      _ => parseLen(s, cs.fontSize).of(room),
    };
    var px = p[0], py = p.length > 1 ? p[1] : 'center';
    if (px == 'top' || px == 'bottom' || py == 'left' || py == 'right') {
      (px, py) = (py, px);
    }
    if (p.length == 1 &&
        (px == 'center' && (p[0] == 'top' || p[0] == 'bottom'))) {
      py = p[0];
    }
    double x, y;
    if (p.length == 4) {
      // right 10px top 5px
      final a = parseLen(p[1], cs.fontSize).of(area.width - w),
          b = parseLen(p[3], cs.fontSize).of(area.height - h);
      x = area.left + (p[0] == 'right' ? area.width - w - a : a);
      y = area.top + (p[2] == 'bottom' ? area.height - h - b : b);
    } else {
      x = area.left + at(px, area.width - w);
      y = area.top + at(py, area.height - h);
    }
    final blend = multiply ? ui.BlendMode.multiply : ui.BlendMode.srcOver;
    void tile(ui.Rect r) {
      if (pic != null) {
        c.drawImageRect(
          pic,
          ui.Rect.fromLTWH(0, 0, iw, ih),
          r,
          multiply
              ? (ui.Paint()
                  ..blendMode = blend
                  ..filterQuality = ui.FilterQuality.medium)
              : _q,
        );
      } else if (draw != null) {
        c.save();
        c.translate(r.left, r.top);
        svg.paint(c, draw, r.width, r.height);
        c.restore();
      } else {
        final s = gradient(image, r, cs);
        if (s != null) {
          c.drawRect(
            r,
            ui.Paint()
              ..shader = s
              ..blendMode = blend,
          );
        }
      }
    }

    c.save();
    c.clipRRect(clip);
    final rx = repeat == 'repeat' || repeat == 'repeat-x',
        ry = repeat == 'repeat' || repeat == 'repeat-y',
        o = clip.outerRect;
    if (!rx && !ry ||
        w >= o.width &&
            h >= o.height &&
            x <= o.left &&
            y <= o.top &&
            x + w >= o.right &&
            y + h >= o.bottom) {
      // a colour change that fills the box also lies under its border
      tile(grad && size == 'auto' ? o : ui.Rect.fromLTWH(x, y, w, h));
    } else {
      if (rx) x -= ((x - o.left) / w).ceil() * w;
      if (ry) y -= ((y - o.top) / h).ceil() * h;
      var n = 0;
      for (var ty = y; ty < o.bottom && n < 4000; ty += h) {
        for (var tx = x; tx < o.right && n < 4000; tx += w) {
          tile(ui.Rect.fromLTWH(tx, ty, w, h));
          n++;
          if (!rx) break;
        }
        if (!ry) break;
      }
    }
    c.restore();
  }

  ui.Shader? gradient(String s, ui.Rect r, CS cs) {
    final (name, args) = (
      s.substring(0, s.indexOf('(')),
      splitTop(s.substring(s.indexOf('(') + 1, s.length - 1), ','),
    );
    final repeating = name.startsWith('repeating-'),
        kind = repeating ? name.substring(10) : name,
        tm = repeating ? ui.TileMode.repeated : ui.TileMode.clamp;
    var a = args;
    final head = args[0], first = words(head).first;
    final isStop =
        first.startsWith('#') ||
        first.startsWith('rgb') ||
        first.startsWith('hsl') ||
        first.startsWith('color-mix') ||
        RegExp(
          r'^(transparent|white|black|red|gold|currentcolor|green|blue)$',
          caseSensitive: false,
        ).hasMatch(first);
    if (!isStop) a = args.sublist(1);
    (List<ui.Color>, List<double>) stops(double len) {
      final c = <ui.Color>[], p = <double?>[];
      for (final x in a) {
        final w = words(x);
        if (w.length == 1 && RegExp(r'^-?[\d.]').hasMatch(w[0])) continue;
        final col = parseColor(w[0], cs.color);
        double at(String v) => v.endsWith('deg')
            ? parseAngle(v) / (2 * math.pi)
            : len == 0
            ? 0
            : parseLen(v, cs.fontSize).of(len) / len;
        c.add(col);
        p.add(w.length > 1 ? at(w[1]) : null);
        if (w.length > 2) {
          c.add(col);
          p.add(at(w[2]));
        }
      }
      if (p.isEmpty) {
        return (
          const [ui.Color(0x00000000), ui.Color(0x00000000)],
          const [0, 1],
        );
      }
      p[0] ??= 0;
      p[p.length - 1] ??= 1;
      for (var i = 1; i < p.length; i++) {
        if (p[i] != null) {
          p[i] = math.max(
            p[i]!,
            p
                .sublist(0, i)
                .whereType<double>()
                .fold(double.negativeInfinity, math.max),
          );
          continue;
        }
        var j = i;
        while (p[j] == null) {
          j++;
        }
        final a0 = p[i - 1]!, step = (p[j]! - a0) / (j - i + 1);
        for (var k = i; k < j; k++) {
          p[k] = a0 + step * (k - i + 1);
        }
      }
      // fading to nothing keeps the colour of its neighbour
      final oc = <ui.Color>[], op = <double>[];
      for (var i = 0; i < c.length; i++) {
        if (c[i].a == 0) {
          if (i > 0) {
            oc.add(c[i - 1].withValues(alpha: 0));
            op.add(p[i]!);
          }
          if (i < c.length - 1) {
            oc.add(c[i + 1].withValues(alpha: 0));
            op.add(p[i]!);
          }
        } else {
          oc.add(c[i]);
          op.add(p[i]!);
        }
      }
      if (oc.length == 1) {
        oc.add(oc[0]);
        op.add(op[0]);
      }
      return (oc, op);
    }

    /// dart:ui wants stops between 0 and 1.
    (List<ui.Color>, List<double>, double, double) fit(
      (List<ui.Color>, List<double>) s,
    ) {
      final lo = math.min(0.0, s.$2.first),
          hi = repeating ? s.$2.last : math.max(1.0, s.$2.last),
          from = repeating ? s.$2.first : lo;
      return (
        s.$1,
        [
          for (final p in s.$2)
            hi == from ? 0 : ((p - from) / (hi - from)).clamp(0, 1),
        ],
        from,
        hi,
      );
    }

    if (kind == 'linear-gradient') {
      var ang = math.pi;
      if (!isStop) {
        if (head.startsWith('to ')) {
          final t = head.contains('top'),
              b = head.contains('bottom'),
              l = head.contains('left'),
              ri = head.contains('right');
          ang = t && ri
              ? math.atan2(r.height, r.width)
              : b && ri
              ? math.pi - math.atan2(r.height, r.width)
              : b && l
              ? math.pi + math.atan2(r.height, r.width)
              : t && l
              ? -math.atan2(r.height, r.width)
              : t
              ? 0
              : ri
              ? math.pi / 2
              : l
              ? -math.pi / 2
              : math.pi;
        } else {
          ang = parseAngle(head);
        }
      }
      final dx = math.sin(ang),
          dy = -math.cos(ang),
          len = (r.width * dx).abs() + (r.height * dy).abs();
      final (c, p, lo, hi) = fit(stops(len));
      final a0 = r.center + ui.Offset(dx, dy) * (len * (lo - .5)),
          a1 = r.center + ui.Offset(dx, dy) * (len * (hi - .5));
      return ui.Gradient.linear(a0, a1, c, p, tm);
    }
    var cx = r.center.dx, cy = r.center.dy;
    final at = isStop ? -1 : head.indexOf('at ');
    if (at >= 0) {
      final w = words(head.substring(at + 3));
      double q(String s, double base) => switch (s) {
        'center' => base / 2,
        'left' || 'top' => 0,
        'right' || 'bottom' => base,
        _ => parseLen(s, cs.fontSize).of(base),
      };
      cx = r.left + q(w[0], r.width);
      cy = r.top + (w.length > 1 ? q(w[1], r.height) : r.height / 2);
    }
    if (kind == 'conic-gradient') {
      final (c, p, _, hi) = fit(stops(0));
      final from = !isStop && head.startsWith('from ')
          ? parseAngle(words(head)[1])
          : 0.0;
      final m =
          Mx.move(cx, cy) * Mx.rot(from - math.pi / 2) * Mx.move(-cx, -cy);
      return ui.Gradient.sweep(
        ui.Offset(cx, cy),
        c,
        p,
        tm,
        0,
        2 * math.pi * (repeating ? hi : 1),
        m.m4,
      );
    }
    final shape = isStop ? '' : (at >= 0 ? head.substring(0, at) : head).trim();
    final sw = words(shape),
        nums = [
          for (final x in sw)
            if (RegExp(r'^[\d.]').hasMatch(x)) x,
        ];
    final fx = math.max((cx - r.left).abs(), (r.right - cx).abs()),
        fy = math.max((cy - r.top).abs(), (r.bottom - cy).abs());
    final nx = math.min((cx - r.left).abs(), (r.right - cx).abs()),
        ny = math.min((cy - r.top).abs(), (r.bottom - cy).abs());
    double rx, ry;
    if (nums.isNotEmpty) {
      rx = parseLen(nums[0], cs.fontSize).of(r.width);
      ry = nums.length > 1 ? parseLen(nums[1], cs.fontSize).of(r.height) : rx;
    } else if (shape.contains('circle')) {
      rx = ry = shape.contains('closest-side')
          ? math.min(nx, ny)
          : shape.contains('farthest-side')
          ? math.max(fx, fy)
          : math.sqrt(fx * fx + fy * fy);
    } else if (shape.contains('closest-side')) {
      (rx, ry) = (nx, ny);
    } else if (shape.contains('farthest-side')) {
      (rx, ry) = (fx, fy);
    } else {
      rx = fx * math.sqrt2;
      ry = fy * math.sqrt2;
    }
    if (rx <= 0 || ry <= 0) return null;
    final (c, p, _, hi) = fit(stops(rx));
    return ui.Gradient.radial(
      ui.Offset.zero,
      rx * hi,
      c,
      p,
      tm,
      Mx(1, 0, 0, ry / rx, cx, cy).m4,
    );
  }

  void _replaced(ui.Canvas c, Bx b, ui.Offset o, ui.RRect rr) {
    final e = b.el!, cs = b.cs;
    final r = ui.Rect.fromLTRB(
      o.dx + cs.border(3) + cs.pad(3).of(b.w),
      o.dy + cs.border(0) + cs.pad(0).of(b.w), //
      o.dx + b.w - cs.border(1) - cs.pad(1).of(b.w),
      o.dy + b.h - cs.border(2) - cs.pad(2).of(b.w),
    );
    if (r.width <= 0 || r.height <= 0) return;
    switch (e.tag) {
      case 'svg':
        c.save();
        c.translate(r.left, r.top);
        svg.paint(c, e, r.width, r.height, clip: cs.overflowX != 'visible');
        c.restore();
      case 'img' || 'canvas':
        final src = e.attrs['src'] ?? '';
        if (e.tag == 'img' && images.svg(src) != null) {
          c.save();
          c.translate(r.left, r.top);
          svg.paint(c, drawing(src), r.width, r.height);
          c.restore();
          return;
        }
        final i = e.tag == 'canvas'
            ? (e.props['ctx'] as Ctx2d?)?.image()
            : images.get(src);
        if (i == null) return;
        final iw = i.width.toDouble(),
            ih = i.height.toDouble(),
            fit = cs.str('object-fit', 'fill');
        var s = ui.Rect.fromLTWH(0, 0, iw, ih), d = r;
        if (fit == 'contain' || fit == 'scale-down') {
          final k = math.min(r.width / iw, r.height / ih);
          d = ui.Rect.fromCenter(
            center: r.center,
            width: iw * k,
            height: ih * k,
          );
        } else if (fit == 'cover') {
          final k = math.max(r.width / iw, r.height / ih);
          s = ui.Rect.fromCenter(
            center: ui.Offset(iw / 2, ih / 2),
            width: r.width / k,
            height: r.height / k,
          );
        }
        final round = cs.raw('border-top-left-radius') != null;
        if (round) {
          c.save();
          c.clipRRect(rr);
        }
        c.drawImageRect(i, s, d, _q);
        if (round) c.restore();
      case 'input' || 'select':
        if (e.attrs['type'] == 'checkbox') {
          if (e.get('checked') == true) {
            c.drawCircle(
              r.center,
              math.min(r.width, r.height) * .32,
              ui.Paint()..color = const ui.Color(0xFFFFC93C),
            );
          }
          return;
        }
        if (identical(e.stage?.focused, e)) {
          return; // the keyboard's own field is on top
        }
        var t = '${e.get('value')}';
        if (e.tag == 'select') {
          for (final x in e.all) {
            if (x.tag == 'option' && (x.attrs['value'] ?? x.text) == t) {
              t = x.text;
              break;
            }
          }
        }
        final empty = t.isEmpty;
        if (empty) t = e.attrs['placeholder'] ?? '';
        final pb =
            ui.ParagraphBuilder(
              ui.ParagraphStyle(
                textDirection: ui.TextDirection.ltr,
                maxLines: 1,
                textAlign: cs.raw('text-align') == 'center'
                    ? ui.TextAlign.center
                    : ui.TextAlign.left,
              ),
            )..pushStyle(
              Layout.textStyle(
                cs,
                color: empty ? cs.color.withValues(alpha: .55) : null,
              ),
            );
        pb.addText(t);
        final p = pb.build()..layout(ui.ParagraphConstraints(width: r.width));
        c.drawParagraph(
          p,
          ui.Offset(
            r.left + (e.tag == 'select' ? 4 : 0),
            r.center.dy - p.height / 2,
          ),
        );
        if (e.tag == 'select') {
          final x = r.right - 9, y = r.center.dy;
          c.drawPath(
            ui.Path()
              ..moveTo(x - 4, y - 2)
              ..lineTo(x, y + 2)
              ..lineTo(x + 4, y - 2),
            ui.Paint()
              ..color = cs.color
              ..style = ui.PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
    }
  }

  // ---------------------------------------------------------------- touch
  /// The element under a point given in the coordinates of [b]'s parent.
  El? hit(Bx b, double x, double y) =>
      _hitContext(b, ui.Offset(b.x, b.y), x, y);

  El? _hitContext(Bx b, ui.Offset at, double x, double y) {
    final (px, py) = matrix(b).inverse.at(x - at.dx, y - at.dy);
    if (b.cs.clips && !_clipOf(b, ui.Offset.zero).contains(ui.Offset(px, py))) {
      return null;
    }
    final (neg, pos) = _layers(b);
    El? item(_Item i) {
      if (i.clips.any((c) => !c.r.contains(ui.Offset(px, py)))) return null;
      return i.b.cs.context
          ? _hitContext(i.b, i.at, px, py)
          : _hitBox(i.b, i.at, px, py);
    }

    for (final i in pos.reversed) {
      final h = item(i);
      if (h != null) return h;
    }
    final f = _hitFlow(b, ui.Offset.zero, px, py);
    if (f != null) return f;
    for (final i in neg.reversed) {
      final h = item(i);
      if (h != null) return h;
    }
    return _self(b, ui.Offset.zero, px, py);
  }

  El? _self(Bx b, ui.Offset o, double x, double y) {
    if (b.el == null || b.cs.raw('pointer-events') == 'none' || b.cs.hidden) {
      return null;
    }
    if (!_rr(b, o & ui.Size(b.w, b.h)).contains(ui.Offset(x, y))) return null;
    if (b.isSvg && b.w > 0 && b.h > 0) {
      final (m, vw, vh) = svg.view(b.el!, b.w, b.h);
      final (px, py) = m.inverse.at(x - o.dx, y - o.dy);
      for (final k in b.el!.els.toList().reversed) {
        final h = svg.hit(k, px, py, vw, vh);
        if (h != null) return h;
      }
    }
    return b.el;
  }

  El? _hitBox(Bx b, ui.Offset o, double x, double y) {
    if (b.cs.clips &&
        b.kind != Kind.inline &&
        !_clipOf(b, o).contains(ui.Offset(x, y))) {
      return null;
    }
    return _hitFlow(b, o, x, y) ?? _self(b, o, x, y);
  }

  El? _hitFlow(Bx b, ui.Offset o, double x, double y) {
    if (b.kind != Kind.inline &&
        b.el != null &&
        b.pseudo.isEmpty &&
        b.cs.clips) {
      o -= ui.Offset(b.el!.scrollLeft, b.el!.scrollTop);
    }
    for (final k in b.kids.reversed) {
      if (k.kind == Kind.text || k.kind == Kind.br || _late(k)) continue;
      final h = k.kind == Kind.inline
          ? _hitFlow(k, o, x, y) ?? _self(k, o + ui.Offset(k.x, k.y), x, y)
          : _hitBox(k, o + ui.Offset(k.x, k.y), x, y);
      if (h != null) return h;
    }
    return null;
  }
}
