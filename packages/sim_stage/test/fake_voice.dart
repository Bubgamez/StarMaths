import 'package:sim_core/js.dart';
import 'package:sim_core/sim_core.dart' as sim;

/// Stands in for the app's sounds: every line has a clip, which is over soon.
class FakeVoice with JsHost {
  final effects = <String>[];

  @override
  dynamic get(String k) => null;
  @override
  void set(String k, dynamic v) {}
  @override
  dynamic call(String name, List<dynamic> a) {
    switch (name) {
      case 'save':
        return sim.S;
      case 'clip':
        return 1;
      case 'effect':
        effects.add('${a[0]}');
      case 'ready':
        return Future.value(1);
      case 'play':
        return Future.value(true);
      case 'speak':
        return Future<void>.value();
      case 'voices':
        return <dynamic>[
          {'name': 'Alva', 'lang': 'sv-SE'},
        ];
      case 'voice':
        return {'name': 'Alva', 'lang': 'sv-SE'};
      case 'loud' || 'music' || 'stop':
        break;
      default:
        throw UnsupportedError('StarApp.$name');
    }
    return null;
  }
}
