/// Loads the pictures in art/ and keeps them while they are in use.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

/// A picture, or a drawing written out in the style sheet.
class ImageStore {
  ImageStore(this.load, this.changed);

  /// Reads the file behind a name such as art/env_station.webp.
  final Future<Uint8List> Function(String src) load;

  /// Called with true when the size of a picture became known.
  final void Function(bool size) changed;
  final Map<String, ui.Image> _ready = {};
  final Map<String, (double, double)> _sizes = {};
  final Map<String, Future<ui.Image?>> _busy = {};
  final Map<String, String> _svg = {};
  final Map<String, int> _used = {};
  int _tick = 0, _bytes = 0;

  /// How much decoded picture is kept, in bytes.
  static const limit = 260 * 1024 * 1024;

  ui.Image? peek(String src) {
    final i = _ready[src];
    if (i != null) _used[src] = ++_tick;
    return i;
  }

  /// The svg text of a data: address.
  String? svg(String src) {
    if (!src.startsWith('data:image/svg+xml')) return null;
    return _svg[src] ??= () {
      final c = src.indexOf(','), body = src.substring(c + 1);
      if (src.substring(0, c).contains('base64')) {
        return utf8.decode(base64.decode(body));
      }
      try {
        return Uri.decodeComponent(body);
      } catch (_) {
        return body;
      }
    }();
  }

  ui.Image? get(String src) {
    final i = peek(src);
    if (i == null && src.isNotEmpty && !src.startsWith('data:image/svg')) {
      fetch(src);
    }
    return i;
  }

  (double, double)? size(String src) {
    final s = _sizes[src];
    if (s == null && src.isNotEmpty) get(src);
    return s;
  }

  Future<ui.Image?> fetch(String src) => _ready[src] != null
      ? Future.value(_ready[src])
      : _busy[src] ??= () async {
          try {
            final data = src.startsWith('data:')
                ? base64.decode(src.substring(src.indexOf(',') + 1))
                : await load(src);
            final c = await ui.instantiateImageCodec(data),
                f = await c.getNextFrame();
            c.dispose();
            final i = f.image, known = _sizes.containsKey(src);
            _ready[src] = i;
            _used[src] = ++_tick;
            _bytes += i.width * i.height * 4;
            _sizes[src] = (i.width.toDouble(), i.height.toDouble());
            _trim();
            changed(!known);
            return i;
          } catch (e) {
            missing.add(src);
            return null;
          } finally {
            // kept when it failed, so that it is not asked for every frame
            if (_ready[src] != null) unawaited(_busy.remove(src));
          }
        }();

  final Set<String> missing = {};

  /// Waits until every picture asked for so far is here, or known to be missing.
  Future<void> settled() => Future.wait(_busy.values.toList());

  void _trim() {
    if (_bytes < limit) return;
    final l = _used.entries.toList()..sort((a, b) => a.value - b.value);
    for (final e in l) {
      if (_bytes < limit * .7 || e.value > _tick - 40) break;
      final i = _ready.remove(e.key);
      _used.remove(e.key);
      if (i == null) continue;
      _bytes -= i.width * i.height * 4;
      i.dispose();
    }
  }
}
