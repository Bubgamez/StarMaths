import 'dart:math';

import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';

import '../features/galaxy/planets.dart';
import 'wallet.dart';

/// Number of places on a planet's surface where a robot can hide.
const hidingSpots = 7;

/// What the child has done on one planet.
class PlanetProgress {
  const PlanetProgress({
    this.level,
    this.dial = const AdaptiveDial(),
    this.steps = const SkillSteps(),
    this.support = const MissionSupport(),
    this.robotFound = false,
    this.robotSpot,
    this.factIndex = 0,
  });

  /// Lätt, Medel or Svår; null until the child picks one on first landing.
  final Difficulty? level;
  final AdaptiveDial dial;
  final SkillSteps steps;
  final MissionSupport support;
  final bool robotFound;

  /// Where the robot hides (index into the surface spots), picked once.
  final int? robotSpot;
  final int factIndex;

  Difficulty get levelOrDefault => level ?? Difficulty.medel;

  /// The dial problems are generated with: adaptive dial plus level choice.
  int get effectiveDial => dial.effective(levelOrDefault.dialOffset);

  PlanetProgress copyWith({
    Difficulty? level,
    AdaptiveDial? dial,
    SkillSteps? steps,
    MissionSupport? support,
    bool? robotFound,
    int? robotSpot,
    int? factIndex,
  }) => PlanetProgress(
    level: level ?? this.level,
    dial: dial ?? this.dial,
    steps: steps ?? this.steps,
    support: support ?? this.support,
    robotFound: robotFound ?? this.robotFound,
    robotSpot: robotSpot ?? this.robotSpot,
    factIndex: factIndex ?? this.factIndex,
  );
}

class PlayerState {
  const PlayerState({
    this.planets = const {},
    this.introSeen = false,
    this.robotWith,
  });

  final Map<String, PlanetProgress> planets;
  final bool introSeen;

  /// The planet whose robot follows the pilot, if any.
  final String? robotWith;

  PlanetProgress of(String planetId) =>
      planets[planetId] ?? const PlanetProgress();

  int get robotsFound => planets.values.where((p) => p.robotFound).length;

  PlayerState withPlanet(String id, PlanetProgress p, {String? robotWith}) =>
      PlayerState(
        planets: {...planets, id: p},
        introSeen: introSeen,
        robotWith: robotWith ?? this.robotWith,
      );
}

/// The result of one answer.
class AnswerResult {
  const AnswerResult(this.stars, this.change);

  final int stars;
  final DialChange change;
}

/// Progress on every planet. In memory for now; Drift comes in sprint 3.
class ProgressController extends Notifier<PlayerState> {
  ProgressController([Random? random]) : _random = random ?? Random();

  final Random _random;
  static const _generator = TopicGenerator();
  static const _rules = StarRules();

  @override
  PlayerState build() => const PlayerState();

  void markIntroSeen() => state = PlayerState(
    planets: state.planets,
    introSeen: true,
    robotWith: state.robotWith,
  );

  void setLevel(String planetId, Difficulty level) =>
      _update(planetId, (p) => p.copyWith(level: level));

  /// The next mission problem: the first step not yet mastered, one step
  /// easier while the child is struggling.
  Problem missionProblem(String planetId) {
    final p = state.of(planetId);
    return _make(planetId, p.support.stepFor(p.steps.current));
  }

  /// A problem for mini-games and the robot's wake question: a step the child
  /// can already do alone.
  Problem easyProblem(String planetId) =>
      _make(planetId, max(0, state.of(planetId).steps.independent));

  Problem _make(String planetId, int step) => _generator.generate(
    topic: planetById(planetId).topic!,
    step: step,
    dial: state.of(planetId).effectiveDial,
    seed: _random.nextInt(1 << 31),
  );

  /// Records an answer and pays its stars.
  ///
  /// Mission answers ([adapt] true) also move the skill steps, the adaptive
  /// dial and in-mission support. Mini-game answers only pay stars.
  AnswerResult answer(
    String planetId,
    Problem problem, {
    required bool rightFirstTry,
    required String source,
    bool adapt = true,
  }) {
    var p = state.of(planetId);
    var change = DialChange.none;
    if (adapt) {
      final (dial, c) = p.dial.record(firstTryRight: rightFirstTry);
      change = c;
      p = p.copyWith(
        dial: dial,
        steps: p.steps.record(problem.step, firstTryRight: rightFirstTry),
        support: p.support.record(firstTryRight: rightFirstTry),
      );
      _update(planetId, (_) => p);
    }
    final stars = _rules.starsForAnswer(
      rightFirstTry: rightFirstTry,
      starsPerRight: p.levelOrDefault.starsPerRight,
    );
    ref.read(walletProvider.notifier).earn(stars, source);
    return AnswerResult(stars, change);
  }

  /// Pays [multiplier] times the level's stars, for a finished memory game.
  int payBonus(String planetId, int multiplier, String source) {
    final stars = multiplier * state.of(planetId).levelOrDefault.starsPerRight;
    ref.read(walletProvider.notifier).earn(stars, source);
    return stars;
  }

  /// Where the robot hides on [planetId]; picked once and then kept.
  int robotSpot(String planetId) {
    final known = state.of(planetId).robotSpot;
    if (known != null) return known;
    // Never right next to the landing pad (spots 0 and 1).
    final spot = 2 + _random.nextInt(hidingSpots - 2);
    _update(planetId, (p) => p.copyWith(robotSpot: spot));
    return spot;
  }

  void foundRobot(String planetId) => state = state.withPlanet(
    planetId,
    state.of(planetId).copyWith(robotFound: true),
    robotWith: planetId,
  );

  /// The guard's next fact, cycling through the planet's list.
  String nextFact(String planetId) {
    final facts = planetById(planetId).facts;
    final i = state.of(planetId).factIndex;
    _update(planetId, (p) => p.copyWith(factIndex: i + 1));
    return facts[i % facts.length];
  }

  void _update(String id, PlanetProgress Function(PlanetProgress) f) =>
      state = state.withPlanet(id, f(state.of(id)));
}

final progressProvider = NotifierProvider<ProgressController, PlayerState>(
  ProgressController.new,
);
