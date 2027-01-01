import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:sim_stage/sim_stage.dart';

import 'fit.dart';

/// Draws the page, and around it the page's own edges, out of focus, so that the
/// picture fills the screen.
class PagePainter extends CustomPainter {
  PagePainter(this.stage, this.fit, this.backdrop, Listenable frame)
    : super(repaint: frame);

  final Stage stage;
  final PageFit fit;
  final Backdrop backdrop;

  static const space = Color(0xFF0E1433);

  @override
  void paint(Canvas canvas, Size size) {
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.clipRect(Rect.fromLTWH(0, 0, PageFit.width, fit.pageHeight));
    stage.paint(c);
    final page = rec.endRecording();
    backdrop.paint(canvas, size, fit, page);
    canvas.save();
    canvas.translate(fit.offset.dx, fit.offset.dy);
    canvas.scale(fit.scale);
    canvas.drawPicture(page);
    canvas.restore();
    page.dispose();
  }

  @override
  bool shouldRepaint(PagePainter oldDelegate) =>
      oldDelegate.stage != stage || oldDelegate.fit != fit;

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final s in stage.spoken())
          CustomPainterSemantics(
            rect: fit.toScreen(s.rect),
            properties: SemanticsProperties(
              label: s.text,
              textDirection: TextDirection.ltr,
              button: s.button,
              enabled: s.button ? !s.disabled : null,
              onTap: s.button && !s.disabled ? () => stage.click(s.el) : null,
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(PagePainter oldDelegate) => true;
}

/// The page in very few pixels: drawn big again it is out of focus by itself.
class Backdrop {
  static const _w = 39, _every = 8;
  ui.Image? _small;
  int _age = 0;

  void paint(Canvas canvas, Size size, PageFit fit, ui.Picture page) {
    canvas.drawRect(Offset.zero & size, Paint()..color = PagePainter.space);
    final r = fit.rect;
    if (r.top < 1 && r.left < 1 && size.height - r.bottom < 1) return;
    final k = _w / PageFit.width, h = (fit.pageHeight * k).round();
    if (_small == null || ++_age >= _every) {
      _age = 0;
      final rec = ui.PictureRecorder();
      Canvas(rec)
        ..scale(k)
        ..drawPicture(page);
      final p = rec.endRecording();
      _small?.dispose();
      _small = p.toImageSync(_w, h);
      p.dispose();
    }
    // the outermost pixels, pulled out to the edge of the screen: the page has
    // no buttons that far out, so nothing is seen twice
    final paint = Paint()..filterQuality = FilterQuality.medium;
    final w = _w.toDouble(), low = h.toDouble(), i = _small!;
    final xs = [0.0, r.left, r.right, size.width];
    final ys = [0.0, r.top, r.bottom, size.height];
    final us = [0.0, .0, w, w], vs = [0.0, .0, low, low];
    for (var y = 0; y < 3; y++) {
      for (var x = 0; x < 3; x++) {
        if (x == 1 && y == 1) continue;
        // a little under the page too, so that no line is seen between them
        final to = Rect.fromLTRB(
          xs[x] - (x == 2 ? 1 : 0),
          ys[y] - (y == 2 ? 1 : 0),
          xs[x + 1] + (x == 0 ? 1 : 0),
          ys[y + 1] + (y == 0 ? 1 : 0),
        );
        if (to.width <= 1 || to.height <= 1) continue;
        canvas.drawImageRect(
          i,
          Rect.fromLTRB(
            x == 2 ? w - .6 : us[x] + (x == 0 ? .4 : 0),
            y == 2 ? low - .6 : vs[y] + (y == 0 ? .4 : 0),
            x == 0 ? .6 : (x == 2 ? w - .4 : w),
            y == 0 ? .6 : (y == 2 ? low - .4 : low),
          ),
          to,
          paint,
        );
      }
    }
  }

  void dispose() => _small?.dispose();
}
