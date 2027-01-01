/// Starts the simulation's script on a [Stage].
library;

import 'dart:typed_data';

import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_core/js.dart';
import 'package:sim_core/voice.dart' as orbi;

import 'images.dart';
import 'stage.dart';

class Game {
  Game({
    required Future<Uint8List> Function(String src) load,
    Map<String, String> saved = const {},
    double height = 844,
    this.voice,
  }) {
    images = ImageStore(load, (size) => stage.pictureReady(size));
    stage = Stage(
      '${sim.simCss}${voice == null ? '' : orbi.voiceCss}#stage{height:${height}px}${height < 844 ? low : ''}',
      images: images,
      height: height,
    );
    stage.storage.addAll(saved);
    stage.root.innerHTML = '<body class="bare">${sim.simBody}</body>';
    jsHost = stage.host;
    jsHostNew = stage.hostNew;
    jsHook = hook;
  }

  /// A phone with a notch has less room than the simulation's 844: the fullest
  /// questions are drawn a little closer together there.
  static const low =
      '.qtop{flex-shrink:0}.tight{gap:5px!important;padding-top:10px!important;padding-bottom:8px!important}.tight .trow .btn{min-height:42px;padding-top:0;padding-bottom:0}';

  /// What plays the sounds: StarApp to the script. Without it the game is silent.
  final JsHost? voice;
  late final ImageStore images;
  late final Stage stage;

  /// Answers the names that the app does in its own way. The parents' printed
  /// sheets come later, and nothing about the play is sent anywhere.
  final Map<String, Fn> hooks = {};
  dynamic hook(String name, List<dynamic> a) => hooks[name]?.call(a);

  void start() {
    sim.simInit();
    sim.start([null]);
    if (voice == null) return;
    stage.win['StarApp'] = voice;
    orbi.voiceInit();
    stage.win['StarAudio'] = orbi.API;
  }
}
