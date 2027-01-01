import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Where the game's page is put on the screen.
///
/// The simulation is drawn for a phone of 390 x 844 without a notch. Here the
/// page is made lower, never under [lowest], so that nothing ends up under the
/// notch or the line at the bottom. Around it the picture's edges carry on.
@immutable
class PageFit {
  const PageFit(this.pageHeight, this.scale, this.offset);

  factory PageFit.of(Size screen, EdgeInsets safe, {double? pageHeight}) {
    // the notch ends a little above the safe area, and the line at the bottom
    // needs less room than iOS keeps for it
    final top = math.max(0.0, safe.top - 5), bottom = safe.bottom * .5;
    final w = math.max(1.0, screen.width);
    final h = math.max(1.0, screen.height - top - bottom);
    final page = pageHeight ?? (h / w * width).clamp(lowest, tallest);
    final scale = math.min(w / width, h / page);
    return PageFit(
      page,
      scale,
      Offset((w - width * scale) / 2, top + (h - page * scale) / 2),
    );
  }

  static const double width = 390, lowest = 780, tallest = 844;

  final double pageHeight, scale;
  final Offset offset;

  Rect get rect => offset & Size(width * scale, pageHeight * scale);
  Offset toPage(Offset p) => (p - offset) / scale;
  Rect toScreen(Rect r) => Rect.fromLTWH(
    offset.dx + r.left * scale,
    offset.dy + r.top * scale,
    r.width * scale,
    r.height * scale,
  );

  @override
  bool operator ==(Object other) =>
      other is PageFit &&
      other.pageHeight == pageHeight &&
      other.scale == scale &&
      other.offset == offset;
  @override
  int get hashCode => Object.hash(pageHeight, scale, offset);
}
