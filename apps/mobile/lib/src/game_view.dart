import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_core/js.dart';
import 'package:sim_stage/sim_stage.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'fit.dart';
import 'page_painter.dart';
import 'text_entry.dart';
import 'worksheet_pdf.dart';

/// The whole game: runs the simulation's script and shows its page.
class GameView extends StatefulWidget {
  const GameView({super.key, required this.store, this.sound, this.onReady});

  final SharedPreferences store;

  /// What plays the voice, the effects and the music. Null is a silent game.
  final JsHost? sound;

  /// Gives the running game to a test.
  final void Function(Game game)? onReady;

  /// What the phone keeps between visits starts with this.
  static const kept = 'page:';

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Game? _game;
  PageFit? _fit;
  late final Ticker _ticker = createTicker(_onTick);
  final _frame = _Frame();
  final _backdrop = Backdrop();
  final _written = <String, String>{};
  Timer? _save;
  int? _finger;
  El? _select;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  static Future<Uint8List> _load(String src) async =>
      Uint8List.sublistView(await rootBundle.load('assets/$src'));

  void _start(double height) {
    for (final k in widget.store.getKeys()) {
      if (k.startsWith(GameView.kept)) {
        _written[k.substring(GameView.kept.length)] =
            widget.store.getString(k) ?? '';
      }
    }
    final g = _game = Game(
      load: _load,
      saved: _written,
      height: height,
      voice: widget.sound,
    );
    g.stage
      ..onDirty = _wake
      ..onStore = _saveSoon
      ..onFocus = _focusChanged
      ..onSelect = ((e) => setState(() => _select = e))
      ..onError = ((e, s) => debugPrint('$e\n$s'));
    g.hooks['filmAwake'] = (a) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(
          WakelockPlus.toggle(enable: a.first == true).catchError((_) {}),
        ),
      );
    };
    g.hooks['pkSave'] = (_) => saveWorksheets(_load);
    g.start();
    widget.onReady?.call(g);
    _wake();
  }

  // ------------------------------------------------------------ frames
  void _wake() {
    if (_ticker.isActive || !mounted) return;
    unawaited(_ticker.start());
  }

  void _onTick(Duration _) {
    _quiet++;
    if (_game!.stage.tick()) _quiet = 0;
    _frame.next();
    // stop when nothing has moved for a while, to save the battery
    if (_quiet > 20) {
      _quiet = 0;
      _ticker.stop();
    }
  }

  int _quiet = 0;

  // ------------------------------------------------------------ saving
  void _saveSoon() =>
      _save ??= Timer(const Duration(milliseconds: 400), _saveNow);

  void _saveNow() {
    _save?.cancel();
    _save = null;
    final now = _game?.stage.storage;
    if (now == null) return;
    for (final k in _written.keys.toList()) {
      if (now.containsKey(k)) continue;
      _written.remove(k);
      unawaited(widget.store.remove('${GameView.kept}$k'));
    }
    now.forEach((k, v) {
      if (_written[k] == v) return;
      _written[k] = v;
      unawaited(widget.store.setString('${GameView.kept}$k', v));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final g = _game;
    if (g == null) return;
    final hidden =
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
    if (hidden) _saveNow();
    if (g.stage.win['hidden'] == hidden) return;
    g.stage.win['hidden'] = hidden;
    g.stage.dispatch(null, 'visibilitychange', {});
    if (!hidden) _wake();
  }

  void _focusChanged() {
    // may come in the middle of a frame
    scheduleMicrotask(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _saveNow();
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _game?.stage.dispose();
    _backdrop.dispose();
    _frame.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ touch
  void _down(PointerDownEvent e) {
    if (_finger != null) return; // one finger at a time, like the simulation
    _finger = e.pointer;
    final p = _fit!.toPage(e.localPosition);
    _game!.stage.pointerDown(p.dx, p.dy, 1);
  }

  void _move(PointerMoveEvent e) {
    if (_finger != e.pointer) return;
    final p = _fit!.toPage(e.localPosition);
    _game!.stage.pointerMove(p.dx, p.dy, 1);
  }

  void _up(PointerEvent e) {
    if (_finger != e.pointer) return;
    _finger = null;
    final p = _fit!.toPage(e.localPosition);
    _game!.stage.pointerUp(p.dx, p.dy, 1, cancel: e is PointerCancelEvent);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        if (size.isEmpty) return const SizedBox();
        final fit = _fit = PageFit.of(
          size,
          media.viewPadding,
          pageHeight: _game?.stage.height,
        );
        if (_game == null) _start(fit.pageHeight);
        final stage = _game!.stage, look = stage.inputLook();
        // the keyboard must not cover the field that is written in
        var lift = 0.0;
        if (look != null && media.viewInsets.bottom > 0) {
          final low = fit.toScreen(look.rect).bottom + 24;
          final free = size.height - media.viewInsets.bottom;
          if (low > free) lift = low - free;
        }
        return Transform.translate(
          offset: Offset(0, -lift),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: _down,
                onPointerMove: _move,
                onPointerUp: _up,
                onPointerCancel: _up,
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: size,
                    painter: PagePainter(stage, fit, _backdrop, _frame),
                    isComplex: true,
                    willChange: true,
                  ),
                ),
              ),
              if (look != null)
                TextEntry(
                  key: ObjectKey(look.el),
                  look: look,
                  fit: fit,
                  stage: stage,
                  frame: _frame,
                ),
              if (_select case final s?)
                SelectList(
                  select: s,
                  onPick: (v) {
                    setState(() => _select = null);
                    if (v != null) stage.picked(s, v);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Frame extends ChangeNotifier {
  void next() => notifyListeners();
}
