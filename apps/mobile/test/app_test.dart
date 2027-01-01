import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_core/js.dart';
import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_core/voice.dart' as orbi;
import 'package:sim_stage/sim_stage.dart';
import 'package:star_rescue/src/fit.dart';
import 'package:star_rescue/src/game_view.dart';
import 'package:star_rescue/src/sound.dart';
import 'package:star_rescue/src/worksheet_pdf.dart';

/// iPhone 15 and iPhone SE, with the room that iOS keeps free, and a small iPad.
const phones = {
  'iphone15': (Size(393, 852), EdgeInsets.only(top: 59, bottom: 34)),
  'iphonese': (Size(375, 667), EdgeInsets.zero),
  'ipad': (Size(744, 1133), EdgeInsets.only(top: 24, bottom: 20)),
};

Future<Uint8List> asset(String src) => File('assets/$src').readAsBytes();

Future<void> fonts() async {
  for (final (family, start) in const [
    ('Baloo 2', 'Baloo2_'),
    ('Nunito', 'Nunito_'),
    ('Symbols', 'Symbols_'),
  ]) {
    final l = FontLoader(family);
    for (final f in Directory('assets/fonts').listSync().whereType<File>()) {
      if (f.uri.pathSegments.last.startsWith(start)) {
        l.addFont(f.readAsBytes().then(ByteData.sublistView));
      }
    }
    await l.load();
  }
}

/// Set SHOTS to a folder to keep a picture of each screen.
Future<void> shot(WidgetTester t, String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final o = t.renderObject<RenderRepaintBoundary>(find.byKey(screen));
  final i = await o.toImage(pixelRatio: 2);
  final b = await i.toByteData(format: ui.ImageByteFormat.png);
  File('$dir/$name.png').writeAsBytesSync(b!.buffer.asUint8List());
}

const screen = ValueKey('screen');

Future<Game> open(WidgetTester t, String phone, SharedPreferences store) async {
  final (size, pad) = phones[phone]!;
  t.view
    ..devicePixelRatio = 2
    ..physicalSize = size * 2;
  addTearDown(t.view.reset);
  late Game game;
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: size, viewPadding: pad, padding: pad),
        child: RepaintBoundary(
          key: screen,
          child: GameView(store: store, onReady: (g) => game = g),
        ),
      ),
    ),
  );
  return game;
}

/// Lets the game run for real, since its pictures are read from the disk.
Future<void> play(WidgetTester t, [int ms = 600]) async {
  for (var i = 0; i < ms / 50; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 25));
    await t.pump(const Duration(milliseconds: 25));
  }
}

Future<void> tap(WidgetTester t, Game g, String css) async {
  final e = g.stage.document.call('querySelector', [css]) as El;
  final r = g.stage.rectOf(e);
  double v(String k) => (r[k] as num).toDouble();
  final view = t.view.physicalSize / 2;
  final pad = phones.values.firstWhere((p) => p.$1 == view).$2;
  final fit = PageFit.of(view, pad, pageHeight: g.stage.height);
  final at = Rect.fromLTWH(v('left'), v('top'), v('width'), v('height'));
  await t.tapAt(fit.toScreen(at).center);
  await play(t, 400);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final phone in phones.keys) {
    testWidgets('a new player can begin on $phone', (t) async {
      await t.runAsync(() async {
        await fonts();
        final store = await SharedPreferences.getInstance();
        final g = await open(t, phone, store);
        final errors = <Object>[];
        g.stage.onError = (e, _) => errors.add(e);
        await play(t, 1500);
        await shot(t, '$phone-1');
        await tap(t, g, '#obN');
        expect(find.byType(EditableText), findsOneWidget);
        await t.enterText(find.byType(EditableText), 'Moa');
        await play(t, 200);
        await shot(t, '$phone-2');
        await t.testTextInput.receiveAction(TextInputAction.done);
        await play(t);
        await shot(t, '$phone-3');
        await tap(t, g, '[data-obgirl="1"]');
        await tap(t, g, '#obNb');
        await play(t, 1000);
        await shot(t, '$phone-4');
        expect(jsGet(sim.S, 'name'), 'Moa');
        expect(errors, isEmpty);
        expect(g.images.missing, isEmpty);
        // everything is there again the next time
        await t.pumpWidget(const SizedBox());
        final kept = store.getString('${GameView.kept}starRescueSim.v2')!;
        expect(jsonDecode(kept)['obName'], 'Moa');
      });
    });
  }

  testWidgets('the phone screen stays clear of the notch', (t) async {
    final (size, pad) = phones['iphone15']!;
    final f = PageFit.of(size, pad);
    expect(f.rect.top, greaterThanOrEqualTo(pad.top - 5));
    expect(f.rect.bottom, lessThanOrEqualTo(size.height - pad.bottom / 2));
    expect(f.rect.left, lessThan(3));
  });

  testWidgets('a worksheet becomes a sharp A4 page', (t) async {
    await t.runAsync(() async {
      await fonts();
      await open(t, 'iphone15', await SharedPreferences.getInstance());
      await play(t, 200);
      jsSet(sim.S, 'pak', true);
      jsSet(sim.S, 'age', 7);
      final s = sim.pkFit([
        sim.pkSheet(['add', 1, 1, 7]),
      ]);
      final png = await drawSheet('${jsGet(sim.pkPages([s]), 0)}', asset);
      final dir = Platform.environment['SHOTS'];
      if (dir != null) File('$dir/sheet.png').writeAsBytesSync(png);
      final i = await decodeImageFromList(png);
      expect((i.width, i.height), (1588, 2246));
      await t.pumpWidget(const SizedBox());
    });
  });

  test('every sound the game asks for is in the app', () async {
    for (final n in [
      ...jsIter(jsObject('keys', [orbi.SFX])),
      'music',
    ]) {
      expect(File('assets/sfx/$n.ogg').existsSync(), isTrue, reason: '$n');
    }
    final text = await File('assets/voice/index.json').readAsString();
    final lines = jsonDecode(text) as Map<String, dynamic>;
    final index = VoiceIndex(lines), packs = <int, Uint8List>{};
    expect(lines.length, greaterThan(15000));
    for (final k in lines.keys) {
      final c = index.find(k)!;
      final b = packs[c.pack] ??= File(
        'assets/voice/v${'${c.pack}'.padLeft(3, '0')}.bin',
      ).readAsBytesSync();
      // each one is an Ogg file of its own
      expect(String.fromCharCodes(b, c.at, c.at + 4), 'OggS', reason: k);
      expect(c.at + c.length, lessThanOrEqualTo(b.length));
    }
    expect(index.find('Hur gammal är du?'), isNotNull);
    expect(index.find('ja'), isNotNull);
  });
}
