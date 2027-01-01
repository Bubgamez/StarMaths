// Plays steps from a file and saves a picture after each, to compare with the
// simulation in a browser. Run through tool/sim_port/compare.mjs.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sim_core/js.dart' as js;
import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_core/voice.dart' as orbi;
import 'package:sim_stage/sim_stage.dart';

import 'fake_voice.dart';

int _seed = 7;
double _random() {
  int imul(int a, int b) =>
      (a.toSigned(32) * (b.toUnsigned(32) & 0xffff) +
              ((a.toSigned(32) * (b.toUnsigned(32) >> 16)) << 16))
          .toSigned(32);
  int u(int v, int n) => v.toUnsigned(32) >> n;
  _seed = (_seed + 0x6D2B79F5).toSigned(32);
  var t = imul(_seed ^ u(_seed, 15), 1 | _seed);
  t = ((t + imul(t ^ u(t, 7), 61 | t)).toSigned(32) ^ t).toSigned(32);
  return (t ^ u(t, 14)).toUnsigned(32) / 4294967296;
}

void main() {
  final plan = jsonDecode(
    File(Platform.environment['PLAN']!).readAsStringSync(),
  ) as Map<String, dynamic>;
  testWidgets('shots', (t) async {
    await t.runAsync(() async {
      for (final (fam, dir) in [
        ('Baloo 2', 'Baloo2'),
        ('Nunito', 'Nunito'),
        ('Symbols', 'Symbols'),
      ]) {
        final l = FontLoader(fam);
        for (final f in Directory(
          '${plan['fonts']}',
        ).listSync().whereType<File>()) {
          if (f.path.contains(dir)) {
            l.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
          }
        }
        await l.load();
      }
      sim.jsRandom = _random;
      final log = <String>[];
      void oops(Object e, StackTrace s) =>
          log.add('$e\n${'$s'.split('\n').take(8).join('\n')}');
      final voice = plan['voice'] == null ? null : FakeVoice();
      final g = Game(
        voice: voice,
        height: double.parse(Platform.environment['HEIGHT'] ?? '844'),
        load: (s) =>
            File('${plan['art']}/${s.replaceFirst('art/', '')}').readAsBytes(),
        saved: plan['save'] == null
            ? {}
            : {plan['key'] as String: jsonEncode(plan['save'])},
      );
      g.stage.onError = oops;
      g.start();
      var slow = 0, worst = 0, frames = 0;
      Future<void> wait(num ms) async {
        final w = Stopwatch()..start();
        do {
          final f = Stopwatch()..start();
          g.stage.tick();
          final us = f.elapsedMicroseconds;
          slow += us;
          frames++;
          if (us > worst) worst = us;
          if (frames % 6 == 0) {
            final r = ui.PictureRecorder();
            g.stage.paint(ui.Canvas(r));
            r.endRecording().dispose();
          }
          await Future<void>.delayed(const Duration(milliseconds: 16));
        } while (w.elapsedMilliseconds < ms);
      }

      El? find(dynamic s) => g.stage.document.call('querySelector', [s]) as El?;
      for (final s in (plan['steps'] as List).cast<Map<String, dynamic>>()) {
        try {
          if (s['answer'] != null) {
            final right = '${js.jsGet(js.jsGet(sim.T, 'p'), 'ans')}';
            final l = g.stage.document.call('querySelectorAll', [
              '.ans[data-ans]',
            ]);
            for (final e in (l as Iterable).cast<El>()) {
              if (('${js.jsGet(e.get('dataset'), 'ans')}' == right) ==
                  (s['answer'] == 'right')) {
                e.call('setAttribute', ['id', 'theAnswer']);
                break;
              }
            }
            s['click'] = '#theAnswer';
          }
          if (s['click'] != null) {
            final e = find(s['click']);
            if (e == null) {
              log.add('nothing matches ${s['click']}');
            } else {
              final r = g.stage.rectOf(e);
              final x = (r['left'] as num) + (r['width'] as num) / 2;
              final y = (r['top'] as num) + (r['height'] as num) / 2;
              g.stage.pointerDown(x.toDouble(), y.toDouble(), 1);
              g.stage.pointerUp(x.toDouble(), y.toDouble(), 1);
            }
          }
          if (s['type'] != null) {
            g.stage.focus(find(s['into'])!);
            g.stage.typed(s['type'] as String);
            g.stage.blur(g.stage.focused!);
          }
          final set = s['set'];
          if (set is Map) {
            set.forEach((k, v) {
              dynamic o = sim.S;
              final l = '$k'.split('.');
              for (final n in l.take(l.length - 1)) {
                o = js.jsGet(o, n);
              }
              js.jsSet(o, l.last, v);
            });
          }
          if (s['html'] != null) find('#view')!.set('innerHTML', s['html']);
          final act = s['act'];
          if (act != null) {
            _seed = 7;
            final b = g.stage.document.call('createElement', ['button']) as El;
            (act as Map).forEach((k, v) => b.call('setAttribute', [k, '$v']));
            find('#view')!.call('appendChild', [b]);
            b.call('click', []);
            b.call('remove', []);
          }
          final fn = s['fn'];
          if (fn is List) {
            _seed = 7;
            final f = <String, dynamic>{
              'go': sim.go,
              'render': sim.render,
              'startMission': sim.startMission,
              'startGame': sim.startGame,
            }[fn[0]];
            (f as Function)([...fn.skip(1)]);
          }
          if (s['rect'] != null) {
            final l = g.stage.document.call('querySelectorAll', [s['rect']]);
            for (final e in (l as Iterable).take(s['n'] as int? ?? 6)) {
              final r = g.stage.rectOf(e as El);
              log.add(
                'app rect ${s['rect']} ${e.tag}.${e.get('className')} '
                '${[
                  for (final k in ['left', 'top', 'width', 'height']) (r[k] as num).toStringAsFixed(1),
                ].join(' ')} '
                'scroll ${e.get('scrollWidth')}/${e.get('clientWidth')} ${e.get('scrollHeight')}/${e.get('clientHeight')}',
              );
            }
          }
          if (s['scroll'] != null) find(s['scroll'])!.set('scrollTop', s['to']);
        } catch (e, st) {
          oops(e, st);
        }
        await wait((s['wait'] as num?) ?? 300);
        if (s['shot'] == null) continue;
        final r = ui.PictureRecorder(), c = ui.Canvas(r);
        final pw = Stopwatch()..start();
        try {
          g.stage.paint(c);
        } catch (e, st) {
          oops(e, st);
        }
        final us = pw.elapsedMicroseconds;
        final i = await r.endRecording().toImage(390, 844);
        final png = await i.toByteData(format: ui.ImageByteFormat.png);
        File('${plan['out']}/${s['shot']}.app.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
        log.add(
          '~ ${s['shot']}: paint ${us}us, $frames frames, '
          'average ${slow ~/ frames}us, worst ${worst}us',
        );
        slow = worst = frames = 0;
      }
      if (voice != null) {
        for (final l in js.jsIter(js.jsGet(orbi.API, 'log'))) {
          log.add('app says $l');
        }
        log.add('app plays ${voice.effects.join(' ')}');
      }
      log.add(
        'S.date ${js.jsGet(sim.S, 'date')} day ${js.jsGet(sim.S, 'dayNo')}',
      );
      File('${plan['out']}/log.txt').writeAsStringSync(
        [...log, for (final m in g.images.missing) 'missing $m'].join('\n'),
      );
      g.stage.dispose();
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}
