import 'dart:math';
import 'dart:ui';

import '../minigames/minigame.dart';

/// The planet surface map, in map points. Pure geometry, no Flutter widgets,
/// so the rules can be unit-tested.
abstract final class SurfaceLayout {
  static const size = Size(1560, 2340);
  static const pad = Offset(780, 2150);
  static const start = Offset(780, 2000);

  /// Places where a robot can hide; the robot is behind one of them.
  static const spots = [
    Offset(300, 1750),
    Offset(1250, 1820),
    Offset(520, 1150),
    Offset(1150, 1050),
    Offset(260, 520),
    Offset(1300, 420),
    Offset(800, 640),
  ];

  static const stations = {
    Minigame.meteor: Offset(780, 1480),
    Minigame.memory: Offset(1330, 1400),
    Minigame.tower: Offset(230, 1420),
  };

  static const guard = Offset(520, 1990);

  static const searchReach = 95.0;
  static const stationReach = 120.0;
  static const guardReach = 110.0;
  static const padReach = 130.0;

  /// Radar words, coldest first. The voice script looks for these exact words.
  static const radarWords = [
    'Iskallt',
    'Kallt',
    'Ljummet',
    'Varmt',
    'Jättevarmt!',
  ];

  /// 0 (Iskallt) to 4 (Jättevarmt!) by distance to the robot.
  static int radarLevel(Offset pilot, Offset robot) {
    final d = (robot - pilot).distance;
    if (d < 220) return 4;
    if (d < 480) return 3;
    if (d < 800) return 2;
    if (d < 1150) return 1;
    return 0;
  }

  /// True where the pilot cannot walk: outside the map or inside a prop.
  static bool blocked(Offset p) =>
      p.dx < 30 ||
      p.dy < 40 ||
      p.dx > size.width - 30 ||
      p.dy > size.height - 20 ||
      spots.any(
        (s) =>
            sqrt(pow(s.dx - p.dx, 2) + pow((s.dy - 20 - p.dy) * 1.6, 2)) < 46,
      );
}

/// What the pilot is standing next to.
sealed class SurfaceTarget {
  const SurfaceTarget();
}

class SearchSpot extends SurfaceTarget {
  const SearchSpot(this.index);
  final int index;

  @override
  bool operator ==(Object other) => other is SearchSpot && other.index == index;
  @override
  int get hashCode => index.hashCode;
}

class GameStation extends SurfaceTarget {
  const GameStation(this.game);
  final Minigame game;

  @override
  bool operator ==(Object other) => other is GameStation && other.game == game;
  @override
  int get hashCode => game.hashCode;
}

class GuardSpot extends SurfaceTarget {
  const GuardSpot();
  @override
  bool operator ==(Object other) => other is GuardSpot;
  @override
  int get hashCode => 1;
}

/// The nearest thing to do at [pilot], searching first.
SurfaceTarget? targetAt(
  Offset pilot, {
  required bool robotFound,
  required Set<int> searched,
}) {
  if (!robotFound) {
    var best = -1;
    var bestD = double.infinity;
    for (var i = 0; i < SurfaceLayout.spots.length; i++) {
      final d = (SurfaceLayout.spots[i] - pilot).distance;
      if (d < bestD) {
        bestD = d;
        best = i;
      }
    }
    if (bestD < SurfaceLayout.searchReach && !searched.contains(best)) {
      return SearchSpot(best);
    }
  }
  for (final MapEntry(key: game, value: at) in SurfaceLayout.stations.entries) {
    if ((at.translate(0, 30) - pilot).distance < SurfaceLayout.stationReach) {
      return GameStation(game);
    }
  }
  if ((SurfaceLayout.guard.translate(0, 20) - pilot).distance <
      SurfaceLayout.guardReach) {
    return const GuardSpot();
  }
  return null;
}

bool nearPad(Offset pilot) =>
    (SurfaceLayout.pad - pilot).distance < SurfaceLayout.padReach;
