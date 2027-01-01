import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:sim_core/js.dart';
import 'package:sim_core/sim_core.dart' as sim;

/// One recorded line: which file it is in, and where.
@immutable
class Clip {
  const Clip(this.pack, this.at, this.length);
  final int pack, at, length;
  @override
  bool operator ==(Object other) =>
      other is Clip && other.pack == pack && other.at == at;
  @override
  int get hashCode => Object.hash(pack, at);
}

/// Every line that Orbi has recorded (made by tool/sim_port/voice.py).
class VoiceIndex {
  VoiceIndex(Map<String, dynamic> lines) {
    lines.forEach((k, v) {
      final l = v as List;
      final c = Clip(l[0] as int, l[1] as int, l[2] as int);
      _exact[k] = c;
      _loose.putIfAbsent(_bare(k), () => c);
    });
  }

  final _exact = <String, Clip>{}, _loose = <String, Clip>{};

  static Future<VoiceIndex> load() async => VoiceIndex(
    jsonDecode(await rootBundle.loadString('assets/voice/index.json'))
        as Map<String, dynamic>,
  );

  static String _bare(String t) =>
      t.trim().replaceFirst(RegExp(r'[.!:…]+$'), '').toLowerCase();

  /// The simulation's rule: the line itself, or else the same words with
  /// another sign at the end.
  Clip? find(String t) =>
      _exact[t.trim().replaceFirst(RegExp(r'\.$'), '')] ?? _loose[_bare(t)];
}

/// What the ported script calls StarApp: plays what it asks for.
///
/// Nothing is recorded, and nothing leaves the phone.
class Sound with JsHost {
  Sound(this.index);

  final VoiceIndex index;
  final _sol = SoLoud.instance;
  final _tts = FlutterTts();
  final _effects = <String, AudioSource>{};
  final _clips = <Clip, Future<AudioSource?>>{};
  final _packs = <int, Future<ByteData>>{};
  List<Map<String, String>> _voices = [];
  SoundHandle? _music, _line;
  Completer<bool>? _lineDone;
  double _loud = .5, _musicAt = 0;
  bool _on = false;
  final _opened = Completer<void>();

  /// The effects and the music were saved with the simulation's own volume of
  /// 0.8 in them, and the music with its loudest level, 0.8.
  static const _effectGain = 1 / .8, _musicGain = 1 / .64, _clipGain = 1.3;

  Future<void> open() async {
    try {
      await _sol.init(automaticCleanup: false);
      _sol.setGlobalVolume(_loud);
      _on = true;
      _opened.complete();
      final music = await _sol.loadAsset(
        'assets/sfx/music.ogg',
        mode: LoadMode.disk,
      );
      _music = _sol.play(music, looping: true, volume: 0);
      musicTo(_musicAt);
      final all = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final a in all.listAssets()) {
        if (!a.startsWith('assets/sfx/') || a.endsWith('music.ogg')) continue;
        _effects[a.split('/').last.split('.').first] = await _sol.loadAsset(a);
      }
    } catch (e) {
      debugPrint('no sound: $e');
    }
    if (!_opened.isCompleted) _opened.complete();
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.ambient,
          const [],
        );
      }
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage('sv-SE');
      // 0.5 is the normal speed of an iPhone's voice
      await _tts.setSpeechRate(
        defaultTargetPlatform == TargetPlatform.iOS && !kIsWeb ? .475 : .95,
      );
      await _tts.setPitch(1.05);
      _voices = [
        for (final v in (await _tts.getVoices as List?) ?? [])
          if ('${(v as Map)['locale']}'.toLowerCase().startsWith('sv'))
            {'name': '${v['name']}', 'locale': '${v['locale']}'},
      ];
    } catch (e) {
      debugPrint('no device voice: $e');
    }
  }

  Future<void> close() async {
    if (!_on) return;
    _on = false;
    _sol.deinit();
  }

  // ------------------------------------------------------------ what the script asks for
  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}

  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'save':
        return sim.S;
      case 'effect':
        effect(jsStr(a[0]));
      case 'loud':
        _loud = jsNum(a[0]).toDouble();
        if (_on) _sol.setGlobalVolume(_loud);
      case 'music':
        musicTo(jsNum(a[0]).toDouble());
      case 'clip':
        return index.find(jsStr(a[0]));
      case 'ready':
        // read ahead, so that there is no pause between two lines
        return _clip(a[0] as Clip);
      case 'play':
        return play(a[0] as Clip, () => jsT(jsCall(a[1], const [])));
      case 'speak':
        return speak(jsStr(a[0]), jsStr(a[1]));
      case 'stop':
        stop();
      case 'voices':
        return <dynamic>[for (final v in _voices) _seen(v)];
      case 'voice':
        final v = _voice(jsStr(a[0]));
        return v == null ? null : _seen(v);
      default:
        throw UnsupportedError('StarApp.$name');
    }
    return null;
  }

  Map<String, dynamic> _seen(Map<String, String> v) => {
    'name': v['name'],
    'lang': v['locale'],
  };

  void effect(String name) {
    final s = _effects[name];
    if (_on && s != null) _sol.play(s, volume: _effectGain);
  }

  void musicTo(double level) {
    _musicAt = level;
    final m = _music;
    if (!_on || m == null) return;
    _sol.fadeVolume(m, level * _musicGain, const Duration(milliseconds: 900));
  }

  Future<ByteData> _pack(int n) {
    final p =
        _packs.remove(n) ??
        rootBundle.load('assets/voice/v${'$n'.padLeft(3, '0')}.bin');
    _packs[n] = p; // the last one used is kept the longest
    if (_packs.length > 6) _packs.remove(_packs.keys.first);
    return p;
  }

  Future<AudioSource?> _clip(Clip c) {
    final old = _clips.remove(c);
    final s =
        old ??
        () async {
          try {
            await _opened.future; // the first line comes before the sound is on
            if (!_on) return null;
            final d = await _pack(c.pack);
            return await _sol.loadMem(
              'v${c.pack}-${c.at}.ogg',
              Uint8List.sublistView(d, c.at, c.at + c.length),
            );
          } catch (e) {
            debugPrint('no clip: $e');
            return null;
          }
        }();
    _clips[c] = s;
    if (_clips.length > 60) {
      final gone = _clips.remove(_clips.keys.first)!;
      unawaited(
        gone.then((g) async {
          if (g != null && _on) await _sol.disposeSource(g);
        }),
      );
    }
    return s;
  }

  /// Gives true when the line was played or stopped, false when it is missing.
  Future<bool> play(Clip c, bool Function() wanted) async {
    final s = await _clip(c);
    if (s == null) return false;
    if (!wanted()) return true;
    final done = _lineDone = Completer<bool>();
    final h = _line = _sol.play(s, volume: _clipGain);
    // one that never reports its end must not silence Orbi for good
    final late = _sol.getLength(s) + const Duration(seconds: 2);
    unawaited(
      s.allInstancesFinished.first
          .timeout(late, onTimeout: () {})
          .catchError((_) {})
          .whenComplete(() {
            if (!done.isCompleted) done.complete(true);
          }),
    );
    await done.future;
    if (_line == h) _line = null;
    return true;
  }

  static final _good = [
    RegExp('alva.*(premium|enhanced|förbättrad)', caseSensitive: false),
    RegExp('klara', caseSensitive: false),
    RegExp('alva', caseSensitive: false),
  ];
  static final _men = RegExp(
    r'mattias|bengt|oskar|erik|male\b',
    caseSensitive: false,
  );

  Map<String, String>? _voice(String chosen) {
    for (final v in _voices) {
      if (v['name'] == chosen) return v;
    }
    final women = _voices.where((v) => !_men.hasMatch(v['name']!)).toList();
    for (final g in _good) {
      for (final v in women) {
        if (g.hasMatch(v['name']!)) return v;
      }
    }
    return women.firstOrNull ?? _voices.firstOrNull;
  }

  Future<void> speak(String text, String chosen) async {
    final v = _voice(chosen);
    if (v == null) return;
    try {
      await _tts.setVoice(v);
      await _tts.setVolume(_loud.clamp(0, 1));
      await _tts
          .speak(text)
          .timeout(Duration(milliseconds: 3000 + text.length * 130));
    } catch (_) {}
  }

  void stop() {
    final h = _line;
    _line = null;
    if (h != null && _on) unawaited(_sol.stop(h));
    final d = _lineDone;
    if (d != null && !d.isCompleted) d.complete(true);
    unawaited(_tts.stop().catchError((_) => null));
  }
}
