import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';

/// The Flame scene behind the Addition planet: drifting stars and the planet.
/// Placeholder art until the artist's sprites arrive.
class StarfieldGame extends FlameGame {
  StarfieldGame({required this.planetColor});

  final Color planetColor;

  @override
  Color backgroundColor() => const Color(0xFF0B0B2B);

  @override
  Future<void> onLoad() async {
    final rng = Random(1);
    for (var i = 0; i < 80; i++) {
      add(
        _Star(
          position: Vector2(
            rng.nextDouble() * size.x,
            rng.nextDouble() * size.y,
          ),
          radius: 0.5 + rng.nextDouble() * 1.5,
          speed: 5 + rng.nextDouble() * 20,
        ),
      );
    }
    add(
      CircleComponent(
        radius: size.x * 0.6,
        position: Vector2(size.x / 2, size.y + size.x * 0.25),
        anchor: Anchor.center,
        paint: Paint()..color = planetColor,
      ),
    );
  }
}

class _Star extends CircleComponent with HasGameReference<StarfieldGame> {
  _Star({required super.position, required double radius, required this.speed})
    : super(radius: radius, paint: Paint()..color = Colors.white70);

  final double speed;

  @override
  void update(double dt) {
    position.y += speed * dt;
    if (position.y > game.size.y) position.y = 0;
  }
}
