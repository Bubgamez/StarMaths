import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';

/// A planet the ship can travel to. Later this comes from content/planets.yaml.
class Planet {
  const Planet({
    required this.id,
    required this.name,
    required this.color,
    required this.globe,
    this.subscription = false,
    this.playable = false,
  });

  final String id;
  final String name;
  final Color color;

  /// Planet image from the art pack.
  final String globe;
  final bool subscription;

  /// Only Addition has a scene in this skeleton.
  final bool playable;
}

const planets = [
  Planet(
    id: 'addition',
    name: 'Addition',
    color: Color(0xFFFFC83D),
    globe: Art.pltPlusPrimeGlobe,
    playable: true,
  ),
  Planet(
    id: 'subtraction',
    name: 'Subtraction',
    color: Color(0xFF4FC3F7),
    globe: Art.pltMinusMoonGlobe,
  ),
  Planet(
    id: 'multiplication',
    name: 'Multiplication',
    color: Color(0xFF81C784),
    globe: Art.pltTimesTitanGlobe,
  ),
  Planet(
    id: 'division',
    name: 'Division',
    color: Color(0xFFBA68C8),
    globe: Art.pltDividaGlobe,
  ),
  Planet(
    id: 'fraction-nebula',
    name: 'Fraction Nebula',
    color: Color(0xFFE57373),
    globe: Art.pltFractionNebulaGlobe,
    subscription: true,
  ),
];
