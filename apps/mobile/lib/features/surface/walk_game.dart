import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/experimental.dart';
import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../art/art.dart';
import '../galaxy/planets.dart';
import 'surface_layout.dart';

/// The planet surface: the pilot walks where the child taps or drags, or with
/// the arrow keys. Top-down placeholder look until the painted walk maps from
/// the art brief arrive.
///
/// The Flutter screen on top reads [target], [radar] and [atPad] to show its
/// buttons; the game itself has no buttons.
class WalkGame extends FlameGame with KeyboardEvents {
  WalkGame({
    required this.planet,
    required this.robotSpot,
    required this.robotFound,
  });

  final Planet planet;
  final int robotSpot;
  bool robotFound;

  final target = ValueNotifier<SurfaceTarget?>(null);
  final radar = ValueNotifier<int>(0);
  final atPad = ValueNotifier<bool>(true);
  final searched = <int>{};

  late final _Pilot _pilot;
  _Follower? _robot;
  final _sparkles = <int, Component>{};
  Vector2? _goal;
  final _keys = <LogicalKeyboardKey>{};

  static const speed = 180.0;

  static final _arrows = {
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  Offset get pilotAt => Offset(_pilot.position.x, _pilot.position.y);

  @override
  Color backgroundColor() => planet.dark;

  @override
  Future<void> onLoad() async {
    images.prefix = '';
    final map = SurfaceLayout.size;
    world.add(_Ground(planet, Vector2(map.width, map.height)));

    world.add(
      SpriteComponent(
        sprite: await loadSprite(Art.shpHullWhite),
        size: Vector2.all(110),
        position: Vector2(SurfaceLayout.pad.dx, SurfaceLayout.pad.dy),
        anchor: Anchor.center,
        angle: -0.35,
      ),
    );

    for (var i = 0; i < SurfaceLayout.spots.length; i++) {
      final at = SurfaceLayout.spots[i];
      world.add(
        SpriteComponent(
          sprite: await loadSprite(planet.props[i % planet.props.length]),
          size: Vector2.all(120),
          position: Vector2(at.dx, at.dy),
          anchor: Anchor.bottomCenter,
          priority: at.dy.round(),
        ),
      );
      if (!robotFound) {
        final s = _Sparkle(Vector2(at.dx + 34, at.dy - 96));
        _sparkles[i] = s;
        world.add(s);
      }
    }

    for (final MapEntry(key: game, value: at)
        in SurfaceLayout.stations.entries) {
      world.add(
        _Station(game.icon, game.label, planet.color, Vector2(at.dx, at.dy)),
      );
    }
    world.add(
      SpriteComponent(
        sprite: await loadSprite(planet.guardArt),
        size: Vector2.all(96),
        position: Vector2(SurfaceLayout.guard.dx, SurfaceLayout.guard.dy),
        anchor: Anchor.bottomCenter,
        priority: SurfaceLayout.guard.dy.round(),
      ),
    );

    _pilot = _Pilot(await loadSprite(Art.chrPilotSuitOrange))
      ..position = Vector2(SurfaceLayout.start.dx, SurfaceLayout.start.dy);
    world.add(_pilot);
    if (robotFound) await addRobot();

    world.add(_Input(Vector2(map.width, map.height), this));
    camera.follow(_pilot);
    camera.setBounds(
      Rectangle.fromLTRB(0, 0, map.width, map.height),
      considerViewport: true,
    );
  }

  /// Shows the planet's robot following the pilot.
  Future<void> addRobot() async {
    if (_robot != null) return;
    final sprite = await loadSprite(Art.chrOrbiHappy);
    _robot = _Follower(sprite, planet.color, _pilot);
    world.add(_robot!);
  }

  void walkTo(Vector2 p) => _goal = p.clone();

  /// Marks [spot] as searched. Returns true if the robot was there.
  bool search(int spot) {
    searched.add(spot);
    _sparkles.remove(spot)?.removeFromParent();
    _refresh();
    return spot == robotSpot;
  }

  /// Called after the robot wakes up.
  Future<void> robotWoken() async {
    robotFound = true;
    for (final s in _sparkles.values) {
      s.removeFromParent();
    }
    _sparkles.clear();
    await addRobot();
    _refresh();
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_keys.isNotEmpty) {
      final dx =
          (_keys.contains(LogicalKeyboardKey.arrowRight) ? 1 : 0) -
          (_keys.contains(LogicalKeyboardKey.arrowLeft) ? 1 : 0);
      final dy =
          (_keys.contains(LogicalKeyboardKey.arrowDown) ? 1 : 0) -
          (_keys.contains(LogicalKeyboardKey.arrowUp) ? 1 : 0);
      _goal = _pilot.position + Vector2(dx * 60.0, dy * 60.0);
    }
    final goal = _goal;
    if (goal != null) {
      final delta = goal - _pilot.position;
      final d = delta.length;
      if (d < 4) {
        _goal = null;
      } else {
        final step = delta / d * min(speed * dt, d);
        final p = _pilot.position;
        Offset at(Vector2 v) => Offset(v.x, v.y);
        if (!SurfaceLayout.blocked(at(p + step))) {
          p.add(step);
        } else if (!SurfaceLayout.blocked(at(p + Vector2(step.x, 0)))) {
          p.x += step.x;
        } else if (!SurfaceLayout.blocked(at(p + Vector2(0, step.y)))) {
          p.y += step.y;
        } else {
          _goal = null;
        }
        if (step.x.abs() > 0.5) _pilot.faceLeft(step.x < 0);
        _pilot.priority = p.y.round();
      }
    }
    _refresh();
  }

  void _refresh() {
    final at = pilotAt;
    target.value = targetAt(at, robotFound: robotFound, searched: searched);
    atPad.value = nearPad(at);
    radar.value = SurfaceLayout.radarLevel(at, SurfaceLayout.spots[robotSpot]);
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _keys
      ..clear()
      ..addAll(keysPressed.where(_arrows.contains));
    if (_keys.isEmpty) _goal = null;
    return KeyEventResult.handled;
  }

  @override
  void onRemove() {
    target.dispose();
    radar.dispose();
    atPad.dispose();
    super.onRemove();
  }
}

/// Catches taps and drags anywhere on the map.
class _Input extends PositionComponent with TapCallbacks, DragCallbacks {
  _Input(Vector2 size, this.game) : super(size: size, priority: -1);

  final WalkGame game;

  @override
  void onTapDown(TapDownEvent event) => game.walkTo(event.localPosition);

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    game.walkTo(event.localPosition);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) =>
      game.walkTo(event.localEndPosition);
}

class _Ground extends PositionComponent {
  _Ground(this.planet, Vector2 size) : super(size: size, priority: -10);

  final Planet planet;

  @override
  Future<void> onLoad() async {
    // Faint topic symbols and patches on the ground, as in the simulation.
    for (var i = 0; i < 26; i++) {
      final x = (i * 467) % size.x, y = (i * 811) % size.y;
      if (i % 3 == 0) {
        add(
          TextComponent(
            text: planet.symbol,
            position: Vector2(x, y),
            angle: ((i * 23) % 50 - 25) * pi / 180,
            textRenderer: TextPaint(
              style: TextStyle(
                fontSize: 70.0 + (i * 29) % 90,
                fontWeight: FontWeight.w900,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
        );
      } else {
        add(
          CircleComponent(
            radius: 30.0 + (i * 37) % 60,
            position: Vector2(x, y),
            paint: Paint()..color = planet.color.withValues(alpha: 0.13),
          ),
        );
      }
    }
  }
}

class _Pilot extends SpriteComponent {
  _Pilot(Sprite sprite)
    : super(sprite: sprite, size: Vector2(72, 78), anchor: Anchor.bottomCenter);

  bool _left = false;

  void faceLeft(bool left) {
    if (left == _left) return;
    _left = left;
    flipHorizontallyAroundCenter();
  }
}

/// The robot companion trailing behind the pilot.
class _Follower extends SpriteComponent {
  _Follower(Sprite sprite, Color tint, this.leader)
    : super(
        sprite: sprite,
        size: Vector2.all(56),
        anchor: Anchor.bottomCenter,
        position: leader.position + Vector2(40, 30),
        paint: Paint()
          ..colorFilter = ColorFilter.mode(
            tint.withValues(alpha: 0.45),
            BlendMode.srcATop,
          ),
      );

  final PositionComponent leader;

  @override
  void update(double dt) {
    final goal = leader.position + Vector2(-46, 10);
    position += (goal - position) * min(1, 3.6 * dt);
    priority = position.y.round();
  }
}

class _Sparkle extends CircleComponent {
  _Sparkle(Vector2 at)
    : super(
        radius: 7,
        position: at,
        anchor: Anchor.center,
        paint: Paint()..color = const Color(0xFFFFE08A),
        priority: 100000,
      );

  double _t = 0;

  @override
  void update(double dt) {
    _t += dt;
    scale = Vector2.all(0.6 + 0.4 * sin(_t * 4).abs());
  }
}

class _Station extends PositionComponent {
  _Station(this.icon, this.label, this.color, Vector2 at)
    : super(position: at, anchor: Anchor.bottomCenter, priority: at.y.round());

  final String icon;
  final String label;
  final Color color;

  @override
  Future<void> onLoad() async {
    add(
      CircleComponent(
        radius: 46,
        anchor: Anchor.center,
        paint: Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5,
        position: Vector2(0, 20),
      ),
    );
    add(
      TextComponent(
        text: icon,
        anchor: Anchor.center,
        position: Vector2(0, 8),
        textRenderer: TextPaint(style: const TextStyle(fontSize: 44)),
      ),
    );
    add(
      TextComponent(
        text: label,
        anchor: Anchor.topCenter,
        position: Vector2(0, 72),
        textRenderer: TextPaint(
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
