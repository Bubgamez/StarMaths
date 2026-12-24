import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../../state/progress.dart';
import '../../widgets/question_view.dart';
import '../../widgets/sheet.dart';
import '../../widgets/star_count.dart';
import '../galaxy/planets.dart';
import '../minigames/minigame.dart';
import '../minigames/minigame_screen.dart';
import '../planet/level_sheet.dart';
import 'surface_layout.dart';
import 'walk_game.dart';

/// Walk on the planet, look for its robot companion, talk to the guard and
/// play the three mini-games.
class SurfaceScreen extends ConsumerStatefulWidget {
  const SurfaceScreen({super.key, required this.planet});

  final Planet planet;

  @override
  ConsumerState<SurfaceScreen> createState() => _SurfaceScreenState();
}

class _SurfaceScreenState extends ConsumerState<SurfaceScreen> {
  late final WalkGame _game;

  Planet get planet => widget.planet;

  @override
  void initState() {
    super.initState();
    final progress = ref.read(progressProvider.notifier);
    _game = WalkGame(
      planet: planet,
      robotSpot: progress.robotSpot(planet.id),
      robotFound: ref.read(progressProvider).of(planet.id).robotFound,
    );
  }

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _search(int spot) async {
    if (!_game.search(spot)) {
      final word = SurfaceLayout.radarWords[_game.radar.value]
          .replaceAll('!', '')
          .toLowerCase();
      _toast('Ingen robot här. Radarn säger: $word.');
      return;
    }
    final name = planet.robot;
    final wake = await showAppSheet<bool>(
      context,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RobotPicture(planet: planet, asleep: true, size: 130),
          const Text(
            'Robotkompis',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF3DDCFF),
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'Du hittade $name!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            '$name sover djupt. Svara rätt på en fråga, så vaknar $name.',
            textAlign: TextAlign.center,
          ),
          SheetButton(
            'Väck $name',
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    if (wake != true || !mounted) return;
    await _wakeQuestion();
  }

  Future<void> _wakeQuestion() async {
    final progress = ref.read(progressProvider.notifier);
    final problem = progress.easyProblem(planet.id);
    final woke = await showAppSheet<bool>(
      context,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OrbiSays('Svara rätt, så vaknar ${planet.robot}!'),
          const SizedBox(height: 12),
          QuestionView(
            problem: problem,
            color: planet.color,
            compact: true,
            onRight: (firstTry) {
              progress.answer(
                planet.id,
                problem,
                rightFirstTry: firstTry,
                source: 'robot:${planet.id}',
                adapt: false,
              );
              Future.delayed(
                const Duration(milliseconds: 700),
                () => context.mounted ? Navigator.pop(context, true) : null,
              );
            },
          ),
        ],
      ),
    );
    if (woke != true || !mounted) return;
    progress.foundRobot(planet.id);
    await _game.robotWoken();
    if (!mounted) return;
    await showAppSheet<void>(
      context,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RobotPicture(planet: planet, asleep: false, size: 130),
          Text(
            '${planet.robot} vaknade!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            '${planet.robot} är din robotkompis nu och följer med dig.',
            textAlign: TextAlign.center,
          ),
          SheetButton('Toppen', onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  Future<void> _talkToGuard() async {
    final progress = ref.read(progressProvider.notifier);
    var more = true;
    while (more && mounted) {
      final fact = progress.nextFact(planet.id);
      more =
          await showAppSheet<bool>(
            context,
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset(planet.guardArt, height: 120),
                Text(
                  '${planet.guard} på ${planet.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: planet.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Visste du?',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  fact,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18),
                ),
                SheetButton('Coolt!', onPressed: () => Navigator.pop(context)),
                SheetButton(
                  'Berätta mer',
                  dark: true,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ],
            ),
          ) ??
          false;
    }
  }

  Future<void> _openGame(Minigame game) async {
    final level = ref.read(progressProvider).of(planet.id).levelOrDefault;
    final play = await showAppSheet<bool>(
      context,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              game.icon,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 64),
            ),
          ),
          Text(
            'Minispel · ${planet.topicLabel}',
            textAlign: TextAlign.center,
            style: TextStyle(color: planet.color, fontWeight: FontWeight.w800),
          ),
          Text(
            game.label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(game.howTo, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            '${level.label}: ${level.starsPerRight} '
            '${starWord(level.starsPerRight)} per rätt svar',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: levelColors[level],
              fontWeight: FontWeight.w800,
            ),
          ),
          SheetButton('Spela', onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    if (play != true || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MinigameScreen(planet: planet, game: game),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(progressProvider).of(planet.id).robotFound;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Utforska planeten',
              style: TextStyle(
                fontSize: 13,
                color: planet.color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(planet.name),
          ],
        ),
        actions: const [StarCount(), SizedBox(width: 12)],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: 'Planetens yta. Tryck eller dra för att gå.',
              child: GameWidget(game: _game, autofocus: true),
            ),
          ),
          Positioned(
            top: 10,
            left: 0,
            right: 0,
            child: Center(
              child: found
                  ? _Pill(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _RobotPicture(
                            planet: planet,
                            asleep: false,
                            size: 28,
                          ),
                          Text(' ${planet.robot} ✓'),
                        ],
                      ),
                    )
                  : ValueListenableBuilder<int>(
                      valueListenable: _game.radar,
                      builder: (context, level, _) => _Radar(level: level),
                    ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: _Actions(
              game: _game,
              planet: planet,
              onSearch: _search,
              onGame: _openGame,
              onGuard: _talkToGuard,
              onExit: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.game,
    required this.planet,
    required this.onSearch,
    required this.onGame,
    required this.onGuard,
    required this.onExit,
  });

  final WalkGame game;
  final Planet planet;
  final ValueChanged<int> onSearch;
  final ValueChanged<Minigame> onGame;
  final VoidCallback onGuard;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([game.target, game.atPad]),
      builder: (context, _) {
        final t = game.target.value;
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            switch (t) {
              SearchSpot(:final index) => _Button(
                'Leta här',
                () => onSearch(index),
              ),
              GameStation(game: final g) => _Button(
                'Spela ${g.label}',
                () => onGame(g),
              ),
              GuardSpot() => _Button('Prata med ${planet.guard}', onGuard),
              null => const SizedBox.shrink(),
            },
            if (game.atPad.value)
              _Button('Tillbaka till skeppet', onExit, dark: true),
          ],
        );
      },
    );
  }
}

class _Button extends StatelessWidget {
  const _Button(this.label, this.onPressed, {this.dark = false});

  final String label;
  final VoidCallback onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: dark ? const Color(0xFF24306B) : const Color(0xFFFFC93C),
      foregroundColor: dark ? Colors.white : const Color(0xFF0E1433),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
    ),
    child: Text(label),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xE60B0F26),
      borderRadius: BorderRadius.circular(999),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(fontWeight: FontWeight.w800),
      child: child,
    ),
  );
}

class _Radar extends StatelessWidget {
  const _Radar({required this.level});

  final int level;

  static const _colors = [
    Color(0xFF7FB4FF),
    Color(0xFF9FE8FF),
    Color(0xFFFFE066),
    Color(0xFFFF9F43),
    Color(0xFFFF5A6E),
  ];

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: 'Radar: ${SurfaceLayout.radarWords[level]}',
    excludeSemantics: true,
    child: _Pill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📡 '),
          Text(SurfaceLayout.radarWords[level]),
          const SizedBox(width: 10),
          SizedBox(
            width: 80,
            height: 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: LinearProgressIndicator(
                value: 0.2 + level * 0.2,
                color: _colors[level],
                backgroundColor: Colors.white12,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The planet's robot. Placeholder: Orbi tinted in the planet's colour until
/// the robot art from the walk brief arrives.
class _RobotPicture extends StatelessWidget {
  const _RobotPicture({
    required this.planet,
    required this.asleep,
    required this.size,
  });

  final Planet planet;
  final bool asleep;
  final double size;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: ColorFilter.mode(
      planet.color.withValues(alpha: 0.45),
      BlendMode.srcATop,
    ),
    child: Image.asset(
      asleep ? Art.chrOrbiSleepy : Art.chrOrbiHappy,
      width: size,
      height: size,
    ),
  );
}
