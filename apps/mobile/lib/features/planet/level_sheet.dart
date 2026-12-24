import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../../widgets/sheet.dart';
import '../galaxy/planets.dart';

const levelColors = {
  Difficulty.latt: Color(0xFF39D98A),
  Difficulty.medel: Color(0xFFFFC93C),
  Difficulty.svar: Color(0xFFFF5A6E),
};

const _levelIcons = {
  Difficulty.latt: '🌱',
  Difficulty.medel: '🚀',
  Difficulty.svar: '🔥',
};

/// "Hur svårt vill du ha det?" Returns the chosen level, or null if closed.
Future<Difficulty?> showLevelSheet(
  BuildContext context,
  Planet planet, {
  Difficulty? current,
  bool first = false,
}) => showAppSheet<Difficulty>(
  context,
  dismissible: !first,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Image.asset(planet.globe, width: 56, height: 56),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  first ? 'Välkommen till ${planet.name}' : planet.name,
                  style: TextStyle(
                    color: planet.color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Hur svårt vill du ha det?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      for (final level in Difficulty.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: const Color(0xFF24306B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: level == current
                    ? levelColors[level]!
                    : Colors.transparent,
                width: 3,
              ),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.pop(context, level),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Text(
                        _levelIcons[level]!,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level.label,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: levelColors[level],
                            ),
                          ),
                          Text(level.description),
                        ],
                      ),
                    ),
                    for (var i = 0; i < level.starsPerRight; i++)
                      Image.asset(Art.uiStarGold, width: 22, height: 22),
                  ],
                ),
              ),
            ),
          ),
        ),
      const Text(
        'Du kan byta när du vill på planeten.',
        textAlign: TextAlign.center,
      ),
    ],
  ),
);

String starWord(int n) => n == 1 ? 'stjärna' : 'stjärnor';
