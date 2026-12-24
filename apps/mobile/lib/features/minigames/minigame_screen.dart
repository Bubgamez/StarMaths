import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../../widgets/sheet.dart';
import '../../widgets/star_count.dart';
import '../galaxy/planets.dart';
import '../planet/level_sheet.dart';
import 'memory_game.dart';
import 'meteor_game.dart';
import 'minigame.dart';
import 'tower_game.dart';

/// Hosts one mini-game and shows the result when it ends.
class MinigameScreen extends ConsumerStatefulWidget {
  const MinigameScreen({super.key, required this.planet, required this.game});

  final Planet planet;
  final Minigame game;

  @override
  ConsumerState<MinigameScreen> createState() => _MinigameScreenState();
}

class _MinigameScreenState extends ConsumerState<MinigameScreen> {
  int _round = 0;

  Future<void> _ended(String summary) async {
    final again = await showAppSheet<bool>(
      context,
      dismissible: false,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: Text(
              widget.game.icon,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 60),
            ),
          ),
          Text(
            '${widget.game.label} klart!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(summary, textAlign: TextAlign.center),
          SheetButton(
            'Spela igen',
            onPressed: () => Navigator.pop(context, true),
          ),
          SheetButton(
            'Tillbaka till ${widget.planet.name}',
            dark: true,
            onPressed: () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (again == true) {
      setState(() => _round++);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final planet = widget.planet;
    final level = ref.watch(progressProvider).of(planet.id).levelOrDefault;
    final key = ValueKey(_round);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${planet.name} · ${level.label}',
              style: TextStyle(
                fontSize: 13,
                color: planet.color,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text('${widget.game.icon} ${widget.game.label}'),
          ],
        ),
        actions: const [StarCount(), SizedBox(width: 12)],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.4),
            colors: [planet.color.withValues(alpha: 0.25), planet.dark],
            radius: 1.3,
          ),
        ),
        child: SafeArea(
          child: switch (widget.game) {
            Minigame.meteor => MeteorGame(
              key: key,
              planet: planet,
              onEnd: _ended,
            ),
            Minigame.memory => MemoryGame(
              key: key,
              planet: planet,
              onEnd: _ended,
            ),
            Minigame.tower => TowerGame(
              key: key,
              planet: planet,
              onEnd: _ended,
            ),
          },
        ),
      ),
    );
  }
}

String starsText(int n) => '$n ${starWord(n)}';
