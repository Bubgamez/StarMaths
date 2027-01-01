import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:sim_core/js.dart';
import 'package:sim_core/sim_core.dart' as sim;
import 'package:sim_stage/sim_stage.dart';

bool _busy = false;

/// The parents' "save as PDF": every worksheet becomes a page in A4, and the
/// phone's own sheet for printing, saving and sharing opens.
Future<void> saveWorksheets(Future<Uint8List> Function(String) load) async {
  final sheets = sim.PKS;
  if (_busy || !jsT(sheets)) return;
  _busy = true;
  void say(String t) {
    final e = (jsHost('document') as JsHost).call('getElementById', ['pkmsg']);
    if (e is El) e.set('textContent', t);
  }

  say('Gör filen …');
  try {
    final doc = pw.Document(title: 'Star Rescue');
    for (final html in jsIter(jsGet(sheets, 'html'))) {
      final png = await drawSheet('$html', load);
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.fill),
        ),
      );
    }
    final name = '${jsGet(sheets, 'file')}'
        .replaceAll(RegExp('[åä]'), 'a')
        .replaceAll('ö', 'o')
        .replaceAll(RegExp('[^a-z0-9]+'), '-');
    final done = await Printing.sharePdf(
      bytes: await doc.save(),
      filename: '$name.pdf',
    );
    say(done ? 'Klart! Skriv ut filen i A4.' : 'Filen sparades inte.');
  } catch (_) {
    say('Det gick inte att göra filen. Försök igen.');
  } finally {
    _busy = false;
  }
}

/// One page of 794 x 1123, drawn twice as big so that it prints sharp.
Future<Uint8List> drawSheet(
  String html,
  Future<Uint8List> Function(String) load,
) async {
  const w = 794.0, h = 1123.0;
  late final Stage stage;
  late final ImageStore images;
  images = ImageStore(load, (size) => stage.pictureReady(size));
  stage = Stage(sim.simCss, images: images, width: w, height: h);
  try {
    stage.root.innerHTML = '<body><div class="pkdoc">$html</div></body>';
    Future<ui.Image> draw() async {
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)
        ..scale(2)
        ..drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
      stage.paint(c);
      final p = rec.endRecording();
      final i = await p.toImage((w * 2).round(), (h * 2).round());
      p.dispose();
      return i;
    }

    // the first drawing asks for the pictures
    (await draw()).dispose();
    await images.settled();
    final i = await draw();
    final png = await i.toByteData(format: ui.ImageByteFormat.png);
    i.dispose();
    return Uint8List.sublistView(png!);
  } finally {
    stage.dispose();
  }
}
