import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../planet/planet_screen.dart';
import '../planet/session_controller.dart';
import 'galaxy_controller.dart';
import 'planets.dart';

class GalaxyScreen extends ConsumerWidget {
  const GalaxyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fuel = ref.watch(fuelProvider);
    final stars = ref.watch(walletProvider).yellowStars;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Star Rescue'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Image.asset(Art.uiFuelCell, width: 24, height: 24),
                Text(' ${fuel.fuelLeft}   '),
                Image.asset(Art.uiStarGold, width: 24, height: 24),
                Text(' $stars'),
              ],
            ),
          ),
        ],
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          for (final planet in planets)
            _PlanetTile(
              planet: planet,
              onTap: () => _travel(context, ref, planet),
            ),
        ],
      ),
    );
  }

  void _travel(BuildContext context, WidgetRef ref, Planet planet) {
    // Unbuilt planets must not burn the day's fuel.
    final message = !planet.playable && !planet.subscription
        ? '${planet.name} is still being built.'
        : switch (ref
              .read(fuelProvider.notifier)
              .tryJump(planet.id, subscriptionPlanet: planet.subscription)) {
            JumpRefusal.noFuel => 'Out of fuel for today. Come back tomorrow!',
            JumpRefusal.subscriptionPlanet =>
              'Ask a grown-up to unlock this planet.',
            null => null,
          };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    ref.read(sessionProvider.notifier).start();
    Navigator.of(context).push(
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
