import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../../widgets/sheet.dart';

const _story = [
  (
    Art.storyS1Intro1,
    'Rymdvalen Luma simmar mellan talplaneterna. Hennes lysande prickar '
        'visar vägen för alla piloter.',
  ),
  (
    Art.storyS1Intro2,
    'Men så kom Virrvarret. Det rörde till alla tal, Lumas prickar slocknade, '
        'och nu är hon vilse någonstans i galaxen.',
  ),
  (
    Art.storyS1Intro3,
    'Pilot, Orbi behöver dig! Varje uppdrag du klarar tänder en av Lumas '
        'prickar igen.',
  ),
  (
    Art.storyS1Intro4,
    'Hoppa in i skeppet, utforska galaxen och hitta planeterna. Nu åker vi!',
  ),
];

/// Short, plain lines that Orbi will read aloud once the voice is in.
const howToLines = [
  (
    '🚀',
    'Flyg runt i rymden och leta efter planeter. Tryck på en planet för att åka dit.',
  ),
  ('🪐', 'Varje planet har sin egen sorts matte. Landa och klara uppdragen.'),
  (
    '⭐',
    'Svarar du rätt på första försöket får du stjärnor. På Lätt får du 1, '
        'på Medel 2 och på Svår 3.',
  ),
  (
    '📈',
    'Ju fler rätt du får i rad, desto svårare blir matten. Blir det för svårt '
        'gör Orbi det lättare.',
  ),
  ('🤖', 'På varje planet gömmer sig en robotkompis. Gå runt och leta!'),
  ('⛽', 'Du har bränsle för att landa på en ny planet varje dag.'),
  ('💡', 'Fastnar du? Be Orbi om en ledtråd.'),
];

/// The season 1 story, then how to play.
Future<void> showIntro(BuildContext context) async {
  for (var i = 0; i < _story.length; i++) {
    final next = await showAppSheet<bool>(
      context,
      builder: (context) => _StoryPage(index: i),
    );
    if (!context.mounted) return;
    if (next != true) break;
  }
  await showHowTo(context);
}

class _StoryPage extends StatelessWidget {
  const _StoryPage({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final (art, text) = _story[index];
    final last = index == _story.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Säsong 1 · ${index + 1} av ${_story.length}',
          style: const TextStyle(
            color: Color(0xFF3DDCFF),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(art, height: 220, fit: BoxFit.cover),
        ),
        const SizedBox(height: 12),
        Text(
          text,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        SheetButton(
          last ? 'Så spelar du' : 'Nästa',
          onPressed: () => Navigator.pop(context, true),
        ),
        if (!last)
          SheetButton(
            'Hoppa över',
            dark: true,
            onPressed: () => Navigator.pop(context, false),
          ),
      ],
    );
  }
}

/// The "Så spelar du" sheet.
Future<void> showHowTo(BuildContext context) => showAppSheet<void>(
  context,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const OrbiSays('Hej pilot! Jag är Orbi. Så här spelar du.'),
      const SizedBox(height: 12),
      Text('Så spelar du', style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 8),
      for (final (icon, line) in howToLines)
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Text(icon, style: const TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  line,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      SheetButton('Börja utforska', onPressed: () => Navigator.pop(context)),
    ],
  ),
);
