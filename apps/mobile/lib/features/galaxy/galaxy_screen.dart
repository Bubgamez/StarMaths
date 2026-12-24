import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../../state/fuel.dart';
import '../../state/progress.dart';
import '../../widgets/star_count.dart';
import '../onboarding/intro.dart';
import '../planet/level_sheet.dart';
import '../planet/planet_screen.dart';
import 'planets.dart';

class GalaxyScreen extends ConsumerStatefulWidget {
  const GalaxyScreen({super.key, this.showIntroOnStart = true});

  /// Tests turn this off so the story sheets don't cover the map.
  final bool showIntroOnStart;

  @override
  ConsumerState<GalaxyScreen> createState() => _GalaxyScreenState();
}

class _GalaxyScreenState extends ConsumerState<GalaxyScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.showIntroOnStart && !ref.read(progressProvider).introSeen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(progressProvider.notifier).markIntroSeen();
        showIntro(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fuel = ref.watch(fuelProvider);
    final robots = ref.watch(progressProvider).robotsFound;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galaxen'),
        actions: [
          IconButton(
            tooltip: 'Så spelar du',
            icon: const Icon(Icons.help_outline),
            onPressed: () => showHowTo(context),
          ),
          Semantics(
            label: '${fuel.fuelLeft} bränsle kvar idag',
            excludeSemantics: true,
            child: Row(
              children: [
                Image.asset(Art.uiFuelCell, width: 24, height: 24),
                Text(' ${fuel.fuelLeft}   '),
              ],
            ),
          ),
          const StarCount(),
          const SizedBox(width: 12),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.all(16),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                for (final planet in planets)
                  _PlanetTile(
                    planet: planet,
                    onTap: () => _travel(context, planet),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(
              'Robotkompisar: $robots av ${planets.length}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _travel(BuildContext context, Planet planet) async {
    // Planets without maths yet must not burn the day's fuel.
    final message = !planet.playable && !planet.subscription
        ? '${planet.name} byggs fortfarande.'
        : switch (ref
              .read(fuelProvider.notifier)
              .tryJump(planet.id, subscriptionPlanet: planet.subscription)) {
            JumpRefusal.noFuel =>
              'Slut på bränsle för idag. Kom tillbaka i morgon!',
            JumpRefusal.subscriptionPlanet =>
              'Be en vuxen att låsa upp den här planeten.',
            null => null,
          };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    final progress = ref.read(progressProvider.notifier);
    if (ref.read(progressProvider).of(planet.id).level == null) {
      final level = await showLevelSheet(context, planet, first: true);
      if (level != null) progress.setLevel(planet.id, level);
    }
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PlanetScreen(planet: planet)),
    );
  }
}

class _PlanetTile extends StatelessWidget {
  const _PlanetTile({required this.planet, required this.onTap});

  final Planet planet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  planet.globe,
                  errorBuilder: (_, _, _) =>
                      CircleAvatar(radius: 40, backgroundColor: planet.color),
                ),
                if (planet.subscription)
                  const Icon(Icons.lock, color: Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(planet.name, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
