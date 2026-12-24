import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../../widgets/sheet.dart';
import '../../widgets/star_count.dart';
import '../galaxy/planets.dart';
import '../surface/surface_screen.dart';
import 'level_sheet.dart';
import 'mission_screen.dart';

/// The planet after landing: pick a mission or go out and explore.
class PlanetScreen extends ConsumerWidget {
  const PlanetScreen({super.key, required this.planet});

  final Planet planet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider).of(planet.id);
    final level = progress.levelOrDefault;
    return Scaffold(
      appBar: AppBar(
        title: Text(planet.name),
        actions: const [StarCount(), SizedBox(width: 12)],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.6),
            colors: [planet.color.withValues(alpha: 0.35), planet.dark],
            radius: 1.2,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Image.asset(planet.globe, height: 180),
            const SizedBox(height: 12),
            Center(
              child: ActionChip(
                avatar: const Icon(Icons.tune, size: 18),
                label: Text(
                  '${level.label}: ${level.starsPerRight} '
                  '${starWord(level.starsPerRight)} per rätt svar',
                ),
                side: BorderSide(color: levelColors[level]!, width: 2),
                onPressed: () async {
                  final picked = await showLevelSheet(
                    context,
                    planet,
                    current: level,
                  );
                  if (picked == null) return;
                  ref
                      .read(progressProvider.notifier)
                      .setLevel(planet.id, picked);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          '${picked.label}: ${picked.starsPerRight} '
                          '${starWord(picked.starsPerRight)} per rätt svar',
                        ),
                      ),
                    );
                },
              ),
            ),
            const SizedBox(height: 8),
            OrbiSays(
              progress.robotFound
                  ? '${planet.robot} följer med dig nu. Bra jobbat!'
                  : 'Någonstans här gömmer sig en robot. Gå ut och leta!',
            ),
            SheetButton(
              'Starta uppdrag',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MissionScreen(planet: planet),
                ),
              ),
            ),
            SheetButton(
              'Utforska planeten',
              dark: true,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SurfaceScreen(planet: planet),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
