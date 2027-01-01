/// The few drawing calls that the script makes on a canvas (the fog on the
/// star map and the mask that colours the pilot).
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:sim_core/js.dart';

import 'css.dart';
import 'dom.dart';

class _Fill with JsHost {
  _Fill.radial(this.x, this.y, this.r) : image = null;
  _Fill.pattern(this.image) : x = 0, y = 0, r = 0;
  final double x, y, r;
  final ui.Image? image;
  final List<(double, ui.Color)> stops = [];
  double k = 1;
  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    if (name == 'addColorStop') {
      stops.add((jsNum(a[0]).toDouble(), parseColor(jsStr(a[1]))));
    }
    if (name == 'setTransform' && a[0] is DomMatrix) {
      k = (a[0] as DomMatrix).m.a;
    }
    return null;
  }

  ui.Shader get shader => image != null
      ? ui.ImageShader(
          image!,
          ui.TileMode.repeated,
          ui.TileMode.repeated,
          Mx(k, 0, 0, k, 0, 0).m4,
        )
      : ui.Gradient.radial(
          ui.Offset(x, y),
          r,
          [for (final s in stops) s.$2],
          [for (final s in stops) s.$1],
        );
}

class DomMatrix with JsHost {
  DomMatrix(this.m);
  final Mx m;
  @override
  dynamic get(String k) => switch (k) {
    'a' || 'm11' => m.a,
    'b' || 'm12' => m.b,
    'c' || 'm21' => m.c,
    'd' || 'm22' => m.d,
    'e' || 'm41' => m.e,
    'f' || 'm42' => m.f,
    _ => null,
  };
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    double n(int i, double or) => i < a.length ? jsNum(a[i]).toDouble() : or;
    return switch (name) {
      'scale' => DomMatrix(m * Mx(n(0, 1), 0, 0, n(1, n(0, 1)), 0, 0)),
      'translate' => DomMatrix(m * Mx.move(n(0, 0), n(1, 0))),
      _ => this,
    };
  }
}

class Ctx2d with JsHost {
  Ctx2d(this.e);
  final El e;
  dynamic fill = '#000';
  double alpha = 1;
  String op = 'source-over';
  ui.Image? _base;
  final List<void Function(ui.Canvas)> _ops = [];

  int get w => jsNum(e.get('width')).toInt();
  int get h => jsNum(e.get('height')).toInt();

  @override
  dynamic get(String k) => switch (k) {
    'canvas' => e,
    'fillStyle' => fill,
    'globalAlpha' => alpha,
    'globalCompositeOperation' => op,
    _ => null,
  };
  @override
  void set(String k, dynamic v) {
    if (k == 'fillStyle') fill = v;
    if (k == 'globalAlpha') alpha = jsNum(v).toDouble();
    if (k == 'globalCompositeOperation') op = jsStr(v);
  }

  ui.Paint _paint() {
    final p = ui.Paint()
      ..blendMode = switch (op) {
        'destination-out' => ui.BlendMode.dstOut,
        'source-in' => ui.BlendMode.srcIn,
        'source-atop' => ui.BlendMode.srcATop,
        'multiply' => ui.BlendMode.multiply,
        _ => ui.BlendMode.srcOver,
      };
    final f = fill;
    if (f is _Fill) {
      p.shader = f.shader;
      p.color = ui.Color.from(alpha: alpha, red: 0, green: 0, blue: 0);
    } else {
      final c = parseColor(jsStr(f));
      p.color = c.withValues(alpha: c.a * alpha);
    }
    return p;
  }

  void _add(void Function(ui.Canvas) f) {
    _ops.add(f);
    e.stage?.repaint();
  }

  /// What has been drawn so far, as one picture.
  ui.Image? image() {
    if (_ops.isEmpty || w <= 0 || h <= 0) return _base;
    final r = ui.PictureRecorder(), c = ui.Canvas(r);
    c.saveLayer(null, ui.Paint());
    if (_base != null) c.drawImage(_base!, ui.Offset.zero, ui.Paint());
    for (final f in _ops) {
      f(c);
    }
    c.restore();
    _ops.clear();
    final p = r.endRecording(), old = _base;
    _base = p.toImageSync(w, h);
    p.dispose();
    old?.dispose();
    return _base;
  }

  @override
  dynamic call(String name, List<dynamic> a) {
    double n(int i) => jsNum(a[i]).toDouble();
    switch (name) {
      case 'fillRect':
        final p = _paint(), r = ui.Rect.fromLTWH(n(0), n(1), n(2), n(3));
        _add((c) => c.drawRect(r, p));
      case 'clearRect':
        final r = ui.Rect.fromLTWH(n(0), n(1), n(2), n(3));
        if (r.left <= 0 && r.top <= 0 && r.width >= w && r.height >= h) {
          _ops.clear();
          _base?.dispose();
          _base = null;
        }
        _add((c) => c.drawRect(r, ui.Paint()..blendMode = ui.BlendMode.clear));
      case 'createRadialGradient':
        return _Fill.radial(n(3), n(4), n(5));
      case 'createPattern':
        return _Fill.pattern(e.stage?.images.peek(jsStr(jsGet(a[0], 'src'))));
      case 'drawImage':
        final s = a[0],
            i = s is El && s.tag == 'canvas'
                ? (s.call('getContext', ['2d']) as Ctx2d).image()
                : e.stage?.images.peek(jsStr(jsGet(s, 'src'))) ??
                      (s is PicObj ? s.image : null);
        if (i == null) return null;
        final p = _paint()..filterQuality = ui.FilterQuality.medium;
        final src = a.length == 9
            ? ui.Rect.fromLTWH(n(1), n(2), n(3), n(4))
            : ui.Rect.fromLTWH(0, 0, i.width.toDouble(), i.height.toDouble());
        final dst = a.length == 9
            ? ui.Rect.fromLTWH(n(5), n(6), n(7), n(8))
            : a.length == 5
            ? ui.Rect.fromLTWH(n(1), n(2), n(3), n(4))
            : ui.Rect.fromLTWH(
                n(1),
                n(2),
                i.width.toDouble(),
                i.height.toDouble(),
              );
        _add((c) => c.drawImageRect(i, src, dst, p));
      case 'getImageData':
        // pixels take time to read: the caller gets them through [pixels]
        return <String, dynamic>{'data': <dynamic>[], 'width': w, 'height': h};
    }
    return null;
  }

  Future<Uint8List?> pixels() async =>
      (await image()?.toByteData())?.buffer.asUint8List();
}

/// new Image()
class PicObj with JsHost {
  PicObj(this._load);
  final Future<ui.Image?> Function(String src) _load;
  final Map<String, dynamic> p = {};
  ui.Image? image;
  @override
  dynamic get(String k) => switch (k) {
    'width' || 'naturalWidth' => image?.width ?? 0,
    'height' || 'naturalHeight' => image?.height ?? 0,
    'complete' => image != null,
    _ => p[k],
  };
  @override
  void set(String k, dynamic v) {
    p[k] = v;
    if (k != 'src') return;
    _load(jsStr(v)).then((i) {
      image = i;
      final f = p[i == null ? 'onerror' : 'onload'];
      if (f != null) jsCall(f, [<String, dynamic>{}]);
    });
  }

  @override
  dynamic call(String name, List<dynamic> a) {
    if (name == 'addEventListener') p['on${a[0]}'] = a[1];
    if (name == 'decode') return _load(jsStr(p['src']));
    return null;
  }
}
