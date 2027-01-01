/// Draws the simulation's svg pictures.
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'css.dart';
import 'dom.dart';
import 'images.dart';
import 'layout.dart';

const svgHints = {
  'fill',
  'stroke',
  'stroke-width',
  'stroke-linecap',
  'stroke-linejoin',
  'stroke-dasharray',
  'stroke-dashoffset',
  'opacity', //
  'font-size',
  'font-family',
  'font-weight',
  'text-anchor',
  'fill-opacity',
  'stroke-opacity',
  'fill-rule',
  'display',
  'visibility',
  'color',
  'stop-color',
  'stop-opacity',
  'letter-spacing',
  'paint-order',
  'clip-path',
  'filter',
};

Map<String, String> svgAttrs(El e) => {
  for (final a in e.attrs.entries)
    if (svgHints.contains(a.key)) a.key: a.value,
};

/// Gives a drawing that is not part of the page its styles.
void styleAlone(El e, CS? up) {
  final d = {...?tagDefaults[e.tag], ...svgAttrs(e)};
  for (final x in e.style.entries) {
    d.addAll(expand(x.key, x.value));
  }
  e.cs = e.live = CS(d, up);
  for (final c in e.els) {
    styleAlone(c, e.cs);
  }
}

final _paths = <String, ui.Path>{};
final _num = RegExp(r'[+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?');

ui.Path parsePath(String d) {
  final hit = _paths[d];
  if (hit != null) return hit;
  if (_paths.length > 3000) _paths.clear();
  final p = ui.Path();
  var i = 0;
  double x = 0, y = 0, sx = 0, sy = 0, cx = 0, cy = 0;
  var last = '';
  void skip() {
    while (i < d.length && ' ,\n\t\r'.contains(d[i])) {
      i++;
    }
  }

  bool more() {
    skip();
    return i < d.length && '+-.0123456789'.contains(d[i]);
  }

  double n() {
    skip();
    final m = _num.matchAsPrefix(d, i);
    if (m == null) {
      i++;
      return 0;
    }
    i = m.end;
    final s = m[0]!;
    return double.parse(s.endsWith('.') ? '${s}0' : s);
  }

  bool flag() {
    skip();
    return d[i++] == '1';
  }

  while (true) {
    skip();
    if (i >= d.length) break;
    var c = d[i];
    if (RegExp('[a-zA-Z]').hasMatch(c)) {
      i++;
    } else {
      c = last == 'M'
          ? 'L'
          : last == 'm'
          ? 'l'
          : last;
      if (c.isEmpty) break;
    }
    final rel = c == c.toLowerCase(), bx = rel ? x : 0, by = rel ? y : 0;
    switch (c.toUpperCase()) {
      case 'M':
        x = bx + n();
        y = by + n();
        p.moveTo(x, y);
        sx = x;
        sy = y;
      case 'L':
        x = bx + n();
        y = by + n();
        p.lineTo(x, y);
      case 'H':
        x = bx + n();
        p.lineTo(x, y);
      case 'V':
        y = by + n();
        p.lineTo(x, y);
      case 'C':
        final a = bx + n(), b = by + n();
        cx = bx + n();
        cy = by + n();
        x = bx + n();
        y = by + n();
        p.cubicTo(a, b, cx, cy, x, y);
      case 'S':
        final l = last.toUpperCase(),
            a = l == 'C' || l == 'S' ? 2 * x - cx : x,
            b = l == 'C' || l == 'S' ? 2 * y - cy : y;
        cx = bx + n();
        cy = by + n();
        x = bx + n();
        y = by + n();
        p.cubicTo(a, b, cx, cy, x, y);
      case 'Q':
        cx = bx + n();
        cy = by + n();
        x = bx + n();
        y = by + n();
        p.quadraticBezierTo(cx, cy, x, y);
      case 'T':
        final l = last.toUpperCase();
        cx = l == 'Q' || l == 'T' ? 2 * x - cx : x;
        cy = l == 'Q' || l == 'T' ? 2 * y - cy : y;
        x = bx + n();
        y = by + n();
        p.quadraticBezierTo(cx, cy, x, y);
      case 'A':
        final rx = n().abs(),
            ry = n().abs(),
            rot = n(),
            large = flag(),
            sweep = flag();
        x = bx + n();
        y = by + n();
        p.arcToPoint(
          ui.Offset(x, y),
          radius: ui.Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
      case 'Z':
        p.close();
        x = sx;
        y = sy;
    }
    last = c;
    if (c.toUpperCase() == 'Z' && more()) break;
  }
  return _paths[d] = p;
}

ui.Path dashed(ui.Path p, List<double> dash, double off) {
  final sum = dash.fold(0.0, (a, b) => a + b);
  if (sum <= 0) return p;
  if (dash.length.isOdd) dash = [...dash, ...dash];
  final out = ui.Path(), total = dash.fold(0.0, (a, b) => a + b);
  for (final m in p.computeMetrics()) {
    var at = -((off % total + total) % total), i = 0;
    while (at < m.length) {
      final e = at + dash[i % dash.length];
      if (i.isEven && e > 0) {
        out.addPath(
          m.extractPath(math.max(0, at), math.min(e, m.length)),
          ui.Offset.zero,
        );
      }
      at = e;
      i++;
    }
  }
  return out;
}

class SvgPainter {
  SvgPainter(this.images, this.now);
  final ImageStore images;

  /// Milliseconds, for pictures that move by themselves.
  final double Function() now;

  double _a(El e, String k, double base, [double or = 0]) {
    final v = e.attrs[k];
    if (v == null) return or;
    return parseLen(v, 16).of(base);
  }

  (Mx, double, double) view(El e, double w, double h) {
    final v = (e.attrs['viewbox'] ?? '')
        .split(RegExp(r'[ ,]+'))
        .map(double.tryParse)
        .toList();
    if (v.length != 4 || v.any((x) => x == null) || v[2] == 0 || v[3] == 0) {
      return (Mx.id, w, h);
    }
    final par = e.attrs['preserveaspectratio'] ?? 'xMidYMid meet';
    var kx = w / v[2]!, ky = h / v[3]!;
    if (par != 'none') {
      kx = ky = par.contains('slice') ? math.max(kx, ky) : math.min(kx, ky);
    }
    final fx = par.contains('xMin')
            ? 0.0
            : par.contains('xMax')
            ? 1.0
            : .5,
        fy = par.contains('YMin')
            ? 0.0
            : par.contains('YMax')
            ? 1.0
            : .5;
    final dx = par == 'none' ? 0.0 : (w - v[2]! * kx) * fx,
        dy = par == 'none' ? 0.0 : (h - v[3]! * ky) * fy;
    return (Mx(kx, 0, 0, ky, dx - v[0]! * kx, dy - v[1]! * ky), v[2]!, v[3]!);
  }

  void paint(ui.Canvas c, El svg, double w, double h, {bool clip = true}) {
    if (w <= 0 || h <= 0) return;
    final (m, vw, vh) = view(svg, w, h);
    c.save();
    if (clip) c.clipRect(ui.Rect.fromLTWH(0, 0, w, h));
    c.transform(m.m4);
    for (final e in svg.els) {
      node(c, e, vw, vh, svg);
    }
    c.restore();
  }

  ui.Path? shape(El e, double vw, double vh) {
    final a = _a;
    switch (e.tag) {
      case 'path':
        return parsePath(e.attrs['d'] ?? '');
      case 'circle':
        final r = a(e, 'r', vw);
        return r <= 0
            ? null
            : (ui.Path()..addOval(
                ui.Rect.fromCircle(
                  center: ui.Offset(a(e, 'cx', vw), a(e, 'cy', vh)),
                  radius: r,
                ),
              ));
      case 'ellipse':
        return ui.Path()..addOval(
          ui.Rect.fromCenter(
            center: ui.Offset(a(e, 'cx', vw), a(e, 'cy', vh)),
            width: 2 * a(e, 'rx', vw),
            height: 2 * a(e, 'ry', vh),
          ),
        );
      case 'rect':
        final w = a(e, 'width', vw), h = a(e, 'height', vh);
        if (w <= 0 || h <= 0) return null;
        final rx = a(e, 'rx', vw, a(e, 'ry', vh)), ry = a(e, 'ry', vh, rx);
        return ui.Path()..addRRect(
          ui.RRect.fromRectXY(
            ui.Rect.fromLTWH(a(e, 'x', vw), a(e, 'y', vh), w, h),
            math.min(rx, w / 2),
            math.min(ry, h / 2),
          ),
        );
      case 'line':
        return ui.Path()
          ..moveTo(a(e, 'x1', vw), a(e, 'y1', vh))
          ..lineTo(a(e, 'x2', vw), a(e, 'y2', vh));
      case 'polygon' || 'polyline':
        final l = _num
            .allMatches(e.attrs['points'] ?? '')
            .map((m) => double.parse(m[0]!))
            .toList();
        if (l.length < 4) return null;
        return ui.Path()..addPolygon([
          for (var i = 0; i + 1 < l.length; i += 2) ui.Offset(l[i], l[i + 1]),
        ], e.tag == 'polygon');
    }
    return null;
  }

  El? _byId(El from, String ref) {
    final id = ref
        .substring(ref.indexOf('#') + 1)
        .replaceAll(RegExp('[)"\']'), '');
    El? svg = from;
    while (svg?.parent != null && svg!.parent is! RootEl) {
      svg = svg.parent;
    }
    // a picture looks in itself first, then in the rest of the page
    for (El? p = from; p != null; p = p.parent) {
      if (p.tag == 'svg') {
        for (final x in p.all) {
          if (x.id == id) return x;
        }
      }
    }
    final st = from.stage;
    return st?.byId(id);
  }

  ui.Paint? _paint(El e, CS cs, String what, ui.Rect Function() box) {
    final v = cs.raw(what) ?? (what == 'fill' ? '#000' : 'none');
    if (v == 'none' || v == 'transparent') return null;
    final o = cs.dbl('$what-opacity', 1);
    final p = ui.Paint()..isAntiAlias = true;
    if (v.startsWith('url(')) {
      final g = _byId(e, v);
      if (g == null) return null;
      p.shader = _gradient(g, box());
      if (o < 1) p.color = ui.Color.from(alpha: o, red: 0, green: 0, blue: 0);
      return p;
    }
    final c = parseColor(v, cs.color);
    if (c.a * o == 0) return null;
    p.color = c.withValues(alpha: c.a * o);
    return p;
  }

  ui.Shader _gradient(El g, ui.Rect b) {
    final user = g.attrs['gradientunits'] == 'userSpaceOnUse';
    double v(String k, double or) {
      final s = g.attrs[k];
      if (s == null) return or;
      return s.endsWith('%')
          ? double.parse(s.substring(0, s.length - 1)) / 100
          : double.parse(s);
    }

    final cols = <ui.Color>[], pos = <double>[];
    for (final s in g.els) {
      final cs = s.live ?? s.cs,
          c = parseColor(
            cs?.raw('stop-color') ?? s.attrs['stop-color'] ?? '#000',
          );
      cols.add(c.withValues(alpha: c.a * (cs?.dbl('stop-opacity', 1) ?? 1)));
      final o = s.attrs['offset'] ?? '0',
          t = o.endsWith('%')
              ? double.parse(o.substring(0, o.length - 1)) / 100
              : double.parse(o);
      pos.add(pos.isEmpty ? t : math.max(pos.last, t));
    }
    if (cols.isEmpty) {
      return ui.Gradient.linear(ui.Offset.zero, const ui.Offset(1, 0), const [
        ui.Color(0x00000000),
        ui.Color(0x00000000),
      ]);
    }
    if (cols.length == 1) {
      cols.add(cols[0]);
      pos.add(1);
    }
    var m = user
        ? Mx.id
        : Mx(
            b.width == 0 ? 1e-6 : b.width,
            0,
            0,
            b.height == 0 ? 1e-6 : b.height,
            b.left,
            b.top,
          );
    final gt = g.attrs['gradienttransform'];
    if (gt != null) m = m * parseTransform(gt, 1, 1, 16);
    if (g.tag == 'radialgradient') {
      return ui.Gradient.radial(
        ui.Offset(v('cx', .5), v('cy', .5)),
        math.max(1e-6, v('r', .5)),
        cols,
        pos,
        ui.TileMode.clamp,
        m.m4,
      );
    }
    return ui.Gradient.linear(
      ui.Offset(v('x1', 0), v('y1', 0)),
      ui.Offset(v('x2', 1), v('y2', 0)),
      cols,
      pos,
      ui.TileMode.clamp,
      m.m4,
    );
  }

  Mx transformOf(El e, CS cs, double vw, double vh) {
    var m = Mx.id;
    final css = cs.hasTransform;
    final at = e.attrs['transform'];
    if (at != null && !css) m = parseTransform(at, 0, 0, 16);
    if (css) {
      final org = words(cs.raw('transform-origin') ?? '');
      var b = ui.Rect.fromLTWH(0, 0, vw, vh);
      if (cs.raw('transform-box') == 'fill-box') b = bounds(e, vw, vh);
      double o(int i, double base, double from) {
        if (org.length <= i) {
          return org.length == 1 && i == 1 ? from + base / 2 : 0;
        }
        final s = org[i];
        return s == 'center'
            ? from + base / 2
            : s == 'left' || s == 'top'
            ? from
            : s == 'right' || s == 'bottom'
            ? from + base
            : from + parseLen(s, cs.fontSize).of(base);
      }

      final ox = o(0, b.width, b.left), oy = o(1, b.height, b.top);
      m =
          Mx.move(ox, oy) *
          cssTransform(cs, b.width, b.height) *
          Mx.move(-ox, -oy);
    }
    for (final k in e.els) {
      if (k.tag != 'animatemotion') continue;
      final d = k.attrs['dur'] ?? '1s',
          dur = double.parse(d.replaceAll('s', '')) * 1000;
      final t = now() % dur / dur,
          l = parsePath(k.attrs['path'] ?? '').computeMetrics().toList();
      if (l.isEmpty) continue;
      final at = l[0].getTangentForOffset(l[0].length * t);
      if (at != null) m = m * Mx.move(at.position.dx, at.position.dy);
    }
    return m;
  }

  ui.Rect bounds(El e, double vw, double vh) {
    final s = shape(e, vw, vh);
    if (s != null) return s.getBounds();
    if (e.tag == 'image') {
      return ui.Rect.fromLTWH(
        _a(e, 'x', vw),
        _a(e, 'y', vh),
        _a(e, 'width', vw),
        _a(e, 'height', vh),
      );
    }
    ui.Rect? r;
    for (final k in e.els) {
      if (k.tag == 'defs') continue;
      var b = bounds(k, vw, vh);
      final cs = k.live;
      if (cs != null && k.attrs['transform'] != null && !cs.hasTransform) {
        final m = parseTransform(k.attrs['transform']!, 0, 0, 16);
        final p = [
          m.at(b.left, b.top),
          m.at(b.right, b.top),
          m.at(b.left, b.bottom),
          m.at(b.right, b.bottom),
        ];
        b = ui.Rect.fromLTRB(
          p.map((x) => x.$1).reduce(math.min),
          p.map((x) => x.$2).reduce(math.min),
          p.map((x) => x.$1).reduce(math.max),
          p.map((x) => x.$2).reduce(math.max),
        );
      }
      r = r == null ? b : r.expandToInclude(b);
    }
    return r ?? ui.Rect.zero;
  }

  void node(ui.Canvas c, El e, double vw, double vh, El svg) {
    final cs = e.live ?? e.cs;
    if (cs == null ||
        e.tag == 'defs' ||
        e.tag.endsWith('gradient') ||
        e.tag == 'clippath' ||
        e.tag == 'filter') {
      return;
    }
    if (cs.raw('display') == 'none') return;
    final m = transformOf(e, cs, vw, vh), o = cs.opacity;
    if (o == 0) return;
    c.save();
    if (!m.isId) c.transform(m.m4);
    final cp = cs.raw('clip-path') ?? '';
    if (cp.startsWith('url(')) {
      final d = _byId(e, cp);
      if (d != null) {
        final u = ui.Path();
        for (final k in d.els) {
          final s = shape(k, vw, vh);
          if (s != null) u.addPath(s, ui.Offset.zero);
        }
        c.clipPath(u);
      }
    }
    var layers = 0;
    final fl = cs.raw('filter') ?? '';
    if (fl.startsWith('url(')) {
      final f = _byId(e, fl), g = f?.els.firstOrNull;
      final sd =
          double.tryParse((g?.attrs['stddeviation'] ?? '0').split(' ').first) ??
          0;
      c.saveLayer(
        null,
        ui.Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sd,
            sigmaY: sd,
            tileMode: ui.TileMode.decal,
          ),
      );
      layers++;
    } else if (fl.isNotEmpty && fl != 'none') {
      layers += filterLayers(c, cs, fl, () => _inside(c, e, cs, vw, vh, svg));
    }
    if (o < 1) {
      c.saveLayer(
        null,
        ui.Paint()..color = ui.Color.from(alpha: o, red: 0, green: 0, blue: 0),
      );
      layers++;
    }
    _inside(c, e, cs, vw, vh, svg);
    for (; layers > 0; layers--) {
      c.restore();
    }
    c.restore();
  }

  void _inside(ui.Canvas c, El e, CS cs, double vw, double vh, El svg) {
    switch (e.tag) {
      case 'g' || 'a' || 'symbol':
        for (final k in e.els) {
          node(c, k, vw, vh, svg);
        }
        return;
      case 'svg':
        final w = _a(e, 'width', vw, vw), h = _a(e, 'height', vh, vh);
        c.save();
        c.translate(_a(e, 'x', vw), _a(e, 'y', vh));
        paint(c, e, w, h, clip: cs.overflowX != 'visible');
        c.restore();
        return;
      case 'image':
        final src = e.attrs['href'] ?? e.attrs['xlink:href'] ?? '',
            i = images.get(src);
        if (i == null) return;
        final r = ui.Rect.fromLTWH(
          _a(e, 'x', vw),
          _a(e, 'y', vh),
          _a(e, 'width', vw, i.width.toDouble()),
          _a(e, 'height', vh, i.height.toDouble()),
        );
        final par = e.attrs['preserveaspectratio'] ?? 'xMidYMid meet',
            iw = i.width.toDouble(),
            ih = i.height.toDouble();
        var d = r, s = ui.Rect.fromLTWH(0, 0, iw, ih);
        if (par != 'none') {
          if (par.contains('slice')) {
            final k = math.max(r.width / iw, r.height / ih);
            s = ui.Rect.fromCenter(
              center: ui.Offset(iw / 2, ih / 2),
              width: r.width / k,
              height: r.height / k,
            );
          } else {
            final k = math.min(r.width / iw, r.height / ih);
            d = ui.Rect.fromCenter(
              center: r.center,
              width: iw * k,
              height: ih * k,
            );
          }
        }
        c.drawImageRect(
          i,
          s,
          d,
          ui.Paint()..filterQuality = ui.FilterQuality.medium,
        );
        return;
      case 'text':
        _text(c, e, cs, vw, vh);
        return;
    }
    final s = shape(e, vw, vh);
    if (s == null) return;
    s.fillType = cs.raw('fill-rule') == 'evenodd'
        ? ui.PathFillType.evenOdd
        : ui.PathFillType.nonZero;
    final sw = cs.raw('stroke-width') == null
        ? 1.0
        : parseLen(cs.raw('stroke-width')!, cs.fontSize).of(vw);
    void stroke() {
      if (sw <= 0) return;
      final p = _paint(e, cs, 'stroke', s.getBounds);
      if (p == null) return;
      p
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = switch (cs.raw('stroke-linecap')) {
          'round' => ui.StrokeCap.round,
          'square' => ui.StrokeCap.square,
          _ => ui.StrokeCap.butt,
        }
        ..strokeJoin = switch (cs.raw('stroke-linejoin')) {
          'round' => ui.StrokeJoin.round,
          'bevel' => ui.StrokeJoin.bevel,
          _ => ui.StrokeJoin.miter,
        };
      final da = cs.raw('stroke-dasharray');
      if (da == null || da == 'none') {
        c.drawPath(s, p);
      } else {
        final l = _num.allMatches(da).map((m) => double.parse(m[0]!)).toList();
        final off = cs.raw('stroke-dashoffset');
        c.drawPath(dashed(s, l, off == null ? 0 : parseLen(off, 16).of(vw)), p);
      }
    }

    final first = (cs.raw('paint-order') ?? '').startsWith('stroke');
    if (first) stroke();
    if (e.tag != 'line') {
      final p = _paint(e, cs, 'fill', s.getBounds);
      if (p != null) c.drawPath(s, p);
    }
    if (!first) stroke();
  }

  void _text(ui.Canvas c, El e, CS cs, double vw, double vh) {
    final t = e.text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (t.isEmpty || cs.fontSize <= 0) return;
    void draw(ui.Paint paint) {
      final b =
          ui.ParagraphBuilder(
              ui.ParagraphStyle(textDirection: ui.TextDirection.ltr),
            )
            ..pushStyle(
              ui.TextStyle(
                foreground: paint,
                fontFamily: cs.family,
                fontFamilyFallback: const ['Nunito', 'Symbols'],
                fontSize: cs.fontSize,
                fontWeight:
                    ui.FontWeight.values[(cs.weight ~/ 100 - 1).clamp(0, 8)],
              ),
            )
            ..addText(t);
      final p = b.build()
        ..layout(const ui.ParagraphConstraints(width: double.infinity));
      final w = p.maxIntrinsicWidth, an = cs.raw('text-anchor');
      var y = _a(e, 'y', vh) - p.alphabeticBaseline;
      if (e.attrs['dominant-baseline'] == 'central' ||
          e.attrs['dominant-baseline'] == 'middle') {
        y += cs.fontSize * .33;
      }
      p.layout(ui.ParagraphConstraints(width: w + 1));
      c.drawParagraph(
        p,
        ui.Offset(
          _a(e, 'x', vw) -
              (an == 'middle'
                  ? w / 2
                  : an == 'end'
                  ? w
                  : 0),
          y,
        ),
      );
    }

    ui.Rect box() => ui.Rect.fromLTWH(
      _a(e, 'x', vw),
      _a(e, 'y', vh) - cs.fontSize,
      t.length * cs.fontSize * .6,
      cs.fontSize,
    );
    final st = _paint(e, cs, 'stroke', box);
    void stroke() {
      if (st == null) return;
      draw(
        st
          ..style = ui.PaintingStyle.stroke
          ..strokeJoin = ui.StrokeJoin.round
          ..strokeWidth = cs.raw('stroke-width') == null
              ? 1
              : parseLen(cs.raw('stroke-width')!, 16).px,
      );
    }

    final first = (cs.raw('paint-order') ?? '').startsWith('stroke');
    if (first) stroke();
    final f = _paint(e, cs, 'fill', box);
    if (f != null) draw(f);
    if (!first) stroke();
  }

  /// The element under a point, which is in the coordinates of [e]'s parent.
  El? hit(El e, double x, double y, double vw, double vh) {
    final cs = e.live ?? e.cs;
    if (cs == null || e.tag == 'defs' || cs.raw('display') == 'none') {
      return null;
    }
    final (px, py) = transformOf(e, cs, vw, vh).inverse.at(x, y);
    if (e.tag == 'g') {
      for (final k in e.els.toList().reversed) {
        final h = hit(k, px, py, vw, vh);
        if (h != null) return h;
      }
      return null;
    }
    if (cs.raw('pointer-events') == 'none') return null;
    if (e.tag == 'image' || e.tag == 'text') {
      return bounds(e, vw, vh).contains(ui.Offset(px, py)) ? e : null;
    }
    final s = shape(e, vw, vh);
    if (s == null) return null;
    if (cs.raw('fill') != 'none' && s.contains(ui.Offset(px, py))) return e;
    if (cs.raw('stroke') != null &&
        cs.raw('stroke') != 'none' &&
        s.getBounds().inflate(4).contains(ui.Offset(px, py)) &&
        cs.raw('fill') == 'none') {
      for (final m in s.computeMetrics()) {
        final r = math.max(
          4.0,
          parseLen(cs.raw('stroke-width') ?? '1', 16).px / 2,
        );
        for (var d = 0.0; d < m.length; d += r) {
          final p = m.getTangentForOffset(d)!.position;
          if ((p - ui.Offset(px, py)).distance <= r) return e;
        }
      }
    }
    return null;
  }
}

/// transform, translate, rotate, scale and offset-path together.
Mx cssTransform(CS cs, double w, double h) {
  var m = Mx.id;
  final tr = cs.raw('translate'),
      ro = cs.raw('rotate'),
      sc = cs.raw('scale'),
      t = cs.raw('transform'),
      op = cs.raw('offset-path');
  if (tr != null && tr != 'none') {
    final p = words(tr);
    m =
        m *
        Mx.move(
          parseLen(p[0], cs.fontSize).of(w),
          p.length > 1 ? parseLen(p[1], cs.fontSize).of(h) : 0,
        );
  }
  if (ro != null && ro != 'none') m = m * Mx.rot(parseAngle(ro));
  if (sc != null && sc != 'none') {
    final p = words(sc), x = double.parse(p[0]);
    m = m * Mx(x, 0, 0, p.length > 1 ? double.parse(p[1]) : x, 0, 0);
  }
  if (op != null && op.startsWith('path(')) {
    final d = op.substring(6, op.length - 2),
        l = parsePath(d).computeMetrics().toList();
    if (l.isNotEmpty) {
      final k = parseLen(
        cs.raw('offset-distance') ?? '0',
        cs.fontSize,
      ).of(l[0].length);
      final g = l[0].getTangentForOffset(k.clamp(0, l[0].length));
      if (g != null) {
        m = m * Mx.move(g.position.dx - w / 2, g.position.dy - h / 2);
        final r = cs.raw('offset-rotate') ?? 'auto';
        if (r.contains('auto')) m = m * Mx.rot(-g.angle);
        if (r.contains('deg')) {
          m =
              m *
              Mx.rot(parseAngle(words(r).firstWhere((x) => x.contains('deg'))));
        }
      }
    }
  }
  if (t != null && t != 'none') m = m * parseTransform(t, w, h, cs.fontSize);
  return m;
}

List<double> _mul(List<double> a, List<double> b) {
  // 4x5 colour matrices, b first
  final o = List.filled(20, 0.0);
  for (var r = 0; r < 4; r++) {
    for (var c = 0; c < 5; c++) {
      var s = c == 4 ? a[r * 5 + 4] : 0.0;
      for (var k = 0; k < 4; k++) {
        s += a[r * 5 + k] * b[k * 5 + c];
      }
      o[r * 5 + c] = s;
    }
  }
  return o;
}

List<double>? _colorMatrix(String n, double v, double angle) {
  List<double> sat(double s) => [
    .2126 + .7874 * s, .7152 - .7152 * s, .0722 - .0722 * s, 0, 0, //
    .2126 - .2126 * s, .7152 + .2848 * s, .0722 - .0722 * s, 0, 0, //
    .2126 - .2126 * s,
    .7152 - .7152 * s,
    .0722 + .9278 * s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
  switch (n) {
    case 'brightness':
      return [v, 0, 0, 0, 0, 0, v, 0, 0, 0, 0, 0, v, 0, 0, 0, 0, 0, 1, 0];
    case 'contrast':
      final t = 127.5 * (1 - v);
      return [v, 0, 0, 0, t, 0, v, 0, 0, t, 0, 0, v, 0, t, 0, 0, 0, 1, 0];
    case 'saturate':
      return sat(v);
    case 'grayscale':
      return sat(1 - v.clamp(0, 1));
    case 'invert':
      final k = 1 - 2 * v;
      return [
        k,
        0,
        0,
        0,
        255 * v,
        0,
        k,
        0,
        0,
        255 * v,
        0,
        0,
        k,
        0,
        255 * v,
        0,
        0,
        0,
        1,
        0,
      ];
    case 'opacity':
      return [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, v, 0];
    case 'sepia':
      final k = 1 - v.clamp(0, 1);
      return [
        .393 + .607 * k,
        .769 - .769 * k,
        .189 - .189 * k,
        0,
        0,
        .349 - .349 * k,
        .686 + .314 * k,
        .168 - .168 * k,
        0,
        0, //
        .272 - .272 * k, .534 - .534 * k, .131 + .869 * k, 0, 0, 0, 0, 0, 1, 0,
      ];
    case 'hue-rotate':
      final c = math.cos(angle), s = math.sin(angle);
      return [
        .213 + c * .787 - s * .213,
        .715 - c * .715 - s * .715,
        .072 - c * .072 + s * .928,
        0,
        0, //
        .213 - c * .213 + s * .143,
        .715 + c * .285 + s * .140,
        .072 - c * .072 - s * .283,
        0,
        0, //
        .213 - c * .213 - s * .787,
        .715 - c * .715 + s * .715,
        .072 + c * .928 + s * .072,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
      ];
  }
  return null;
}

/// Opens the layers that a css filter needs, after drawing any shadows with
/// [draw]. Gives how many layers to close.
int filterLayers(ui.Canvas c, CS cs, String f, void Function() draw) {
  List<double>? m;
  var blur = 0.0;
  final shadows = <(double, double, double, ui.Color)>[];
  for (final (n, a) in parseFns(f)) {
    if (n == 'drop-shadow') {
      final l = <double>[];
      var col = cs.color;
      for (final w in a.expand(words)) {
        if (RegExp(r'^-?[\d.]').hasMatch(w)) {
          l.add(parseLen(w, cs.fontSize).px);
        } else {
          col = parseColor(w, cs.color);
        }
      }
      if (l.length > 1 && col.a > 0) {
        shadows.add((l[0], l[1], l.length > 2 ? l[2] : 0, col));
      }
    } else if (n == 'blur') {
      blur = a.isEmpty ? 0 : parseLen(a[0], cs.fontSize).px;
    } else {
      final s = a.isEmpty ? '1' : a[0];
      final v = s.endsWith('%')
          ? double.parse(s.substring(0, s.length - 1)) / 100
          : double.tryParse(s) ?? 0;
      final x = _colorMatrix(n, v, parseAngle(s));
      if (x != null) m = m == null ? x : _mul(x, m);
    }
  }
  for (final (x, y, r, col) in shadows) {
    final p = ui.Paint()
      ..colorFilter = ui.ColorFilter.mode(col, ui.BlendMode.srcIn);
    if (r > 0) {
      p.imageFilter = ui.ImageFilter.blur(
        sigmaX: r,
        sigmaY: r,
        tileMode: ui.TileMode.decal,
      );
    }
    c.save();
    c.translate(x, y);
    c.saveLayer(null, p);
    draw();
    c.restore();
    c.restore();
  }
  if (m == null && blur == 0) return 0;
  final p = ui.Paint();
  if (m != null) p.colorFilter = ui.ColorFilter.matrix(m);
  if (blur > 0) {
    p.imageFilter = ui.ImageFilter.blur(
      sigmaX: blur,
      sigmaY: blur,
      tileMode: ui.TileMode.decal,
    );
  }
  c.saveLayer(null, p);
  return 1;
}

extension SvgBox on Bx {
  bool get isSvg => el?.tag == 'svg' && kind == Kind.replaced;
}
