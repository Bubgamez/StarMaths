// Plays the app by pressing whatever there is to press, for many screens and
// ages, and fails when the script or the page engine throws.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:sim_core/js.dart' as js;
import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_stage/sim_stage.dart';

import 'fake_voice.dart';

const _can =
    'button, [data-act], [data-ans], [data-go], [data-mission], [data-cap], '
    'input, select, #gvp, #wv';

void main() {
  final steps = int.parse(Platform.environment['STEPS'] ?? '250');
  final seeds = (Platform.environment['SEEDS'] ?? '1,2,3,4,5,6').split(',');
  final found = <String, int>{};
  for (final seed in seeds.map(int.parse)) {
    testWidgets('random play $seed', (t) async {
      final rnd = Random(seed);
      var ms = 1000;
      js.jsNow = () => ms;
      sim.jsRandom = rnd.nextDouble;
      final save = jsonDecode(
        File('test/save.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      save['age'] = 5 + seed % 5;
      T pick<T>(List<T> l) => l[rnd.nextInt(l.length)];
      final trail = <String>[];
      final errors = <String>[];
      final g = Game(
        voice: FakeVoice(),
        load: (_) async => throw StateError('no pictures here'),
        saved: seed.isEven ? {} : {'starRescueSim.v2': jsonEncode(save)},
      );
      g.stage.onError = (e, s) {
        final l = '$s'.split('\n').where((l) => l.contains('sim_')).take(7);
        final k = '$e\n${l.join('\n')}';
        found[k] = (found[k] ?? 0) + 1;
        if (found[k] == 1) {
          errors.add('$k\n  after ${trail.reversed.take(5).join(' < ')}');
        }
      };
      Future<void> wait(int n) async {
        for (final end = ms + n; ms < end;) {
          ms += 50;
          await t.pump(const Duration(milliseconds: 50));
          g.stage.tick();
        }
        final r = ui.PictureRecorder();
        g.stage.paint(ui.Canvas(r));
        r.endRecording().dispose();
      }

      g.start();
      await wait(1500);
      for (var i = 0; i < steps; i++) {
        // now and then straight to somewhere else, so that all of it is seen
        if (seed.isOdd && i % 15 == 0) {
          final p = pick(const [
            'add', 'sub', 'mul', 'div', 'cnt', 'pat', 'clk', 'rob', 'kom', //
            'myn', 'dub', 'lik', 'spg', 'tiv', 'geo', 'frac', 'bag',
          ]);
          final to = rnd.nextInt(8);
          trail.add('jump:$to#"$p"');
          g.stage.guard(() {
            sim.close([]);
            js.jsSet(sim.S, 'planet', p);
            js.jsSet(sim.S, 'at', p);
            switch (to) {
              case 0:
                sim.startGame([
                  pick(const ['met', 'mem', 'tow', 'trn', 'klo', 'bub']),
                ]);
              case 1:
                sim.go(['surface']);
              case 2:
                sim.go(['parent']);
              case 3:
                sim.startMission([5]);
              case 4:
                final ms = js.jsGet(sim.S, 'ms');
                if (ms != null) {
                  js.jsSet(ms, 'p', pick(const ['intro', 'clear']));
                }
                sim.go(['galaxy']);
              default:
                sim.startMission([rnd.nextInt(5)]);
            }
          });
          await wait(600);
        }
        final over = g.stage.byId('sheet')!;
        final top = '${over.get('className')}'.contains('on')
            ? over
            : g.stage.byId('phone')!;
        final all = (top.call('querySelectorAll', [_can]) as Iterable)
            .cast<El>()
            .where((e) {
              final r = g.stage.rectOf(e);
              return (r['width'] as num) > 0 &&
                  (r['top'] as num) < 844 &&
                  (r['bottom'] as num) > 0 &&
                  (e.attrs['data-act'] != 'obback' || rnd.nextInt(5) == 0);
            })
            .toList();
        if (all.isEmpty) {
          await wait(800);
          continue;
        }
        final e = all[rnd.nextInt(all.length)], r = g.stage.rectOf(e);
        final x = (r['left'] as num) + rnd.nextDouble() * (r['width'] as num);
        final y = (r['top'] as num) + rnd.nextDouble() * (r['height'] as num);
        trail.add(
          '${js.jsGet(sim.S, 'screen')}:${e.tag}#${e.get('id')}'
          '${jsonEncode(e.attrs.entries.where((a) => a.key.startsWith('data-')).map((a) => '${a.key}=${a.value}').toList())}',
        );
        g.stage.pointerDown(x.toDouble(), y.toDouble(), 1);
        if (rnd.nextInt(4) == 0) {
          for (var k = 1; k <= 4; k++) {
            g.stage.pointerMove(
              x + k * (rnd.nextDouble() * 40 - 20),
              y + k * (rnd.nextDouble() * 40 - 20),
              1,
            );
            await wait(50);
          }
        }
        g.stage.pointerUp(x.toDouble(), y.toDouble(), 1);
        if (g.stage.focused != null) {
          g.stage.typed('Moa');
          g.stage.blur(g.stage.focused!);
        }
        await wait(rnd.nextInt(5) == 0 ? 4000 : 400);
      }
      if (Platform.environment['TRAIL'] != null) {
        final n = <String, int>{};
        for (final x in trail) {
          final k = x.split(RegExp('[=#]')).first + x.split('"').skip(1).join();
          n[k] = (n[k] ?? 0) + 1;
        }
        // ignore: avoid_print
        print(n);
      }
      g.stage.dispose();
      await t.pump(const Duration(seconds: 30));
      expect(errors, isEmpty, reason: errors.join('\n\n'));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}

// keeps the import of Uint8List in use for the loader's type
typedef Load = Future<Uint8List> Function(String);
