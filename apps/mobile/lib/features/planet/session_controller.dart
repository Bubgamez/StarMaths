import 'dart:math';

import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';

/// State of one run on the Addition planet.
class SessionState {
  const SessionState({
    required this.problem,
    required this.index,
    required this.total,
    required this.rating,
    this.firstTry = true,
    this.firstTryCorrect = 0,
    this.lastStars = 0,
    this.finished = false,
  });

  final Problem problem;
  final int index;
  final int total;
  final SkillRating rating;
  final bool firstTry;
  final int firstTryCorrect;
  final int lastStars;
  final bool finished;

  SessionState copyWith({
    Problem? problem,
    int? index,
    SkillRating? rating,
    bool? firstTry,
    int? firstTryCorrect,
    int? lastStars,
    bool? finished,
  }) => SessionState(
    problem: problem ?? this.problem,
    index: index ?? this.index,
    total: total,
    rating: rating ?? this.rating,
    firstTry: firstTry ?? this.firstTry,
    firstTryCorrect: firstTryCorrect ?? this.firstTryCorrect,
    lastStars: lastStars ?? this.lastStars,
    finished: finished ?? this.finished,
  );
}

/// The wallet, in memory for now; Drift persistence comes in sprint 3.
class WalletController extends Notifier<Wallet> {
  int _next = 0;

  @override
  Wallet build() => Wallet.empty;

  void earn(int amount, String source) {
    if (amount <= 0) return;
    state = state.apply(
      WalletEvent(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}-${_next++}',
        currency: Currency.yellowStar,
        amount: amount,
        source: source,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }
}

final walletProvider = NotifierProvider<WalletController, Wallet>(
  WalletController.new,
);

/// Runs a 10-problem Addition session with adaptive difficulty.
class PlanetSessionController extends Notifier<SessionState> {
  static const total = 10;
  final _generator = AdditionGenerator();
  final _rules = const StarRules();
  final _seeds = Random();
  final _clock = Stopwatch();

  @override
  SessionState build() => _fresh(const SkillRating());

  void start() {
    state = _fresh(state.rating);
  }

  SessionState _fresh(SkillRating rating) {
    _clock
      ..reset()
      ..start();
    return SessionState(
      problem: _nextProblem(rating),
      index: 0,
      total: total,
      rating: rating,
    );
  }

  Problem _nextProblem(SkillRating rating) => _generator.generate(
    level: rating.pickLevel(
      minLevel: AdditionGenerator.minLevel,
      maxLevel: AdditionGenerator.maxLevel,
    ),
    seed: _seeds.nextInt(1 << 31),
  );

  /// Returns true if [given] was right.
  bool answer(int given) {
    final s = state;
    final correct = s.problem.isCorrect(given);
    final ms = _clock.elapsedMilliseconds;
    final rating = s.rating.update(
      level: s.problem.level,
      correct: correct,
      ms: ms,
    );

    if (!correct) {
      state = s.copyWith(rating: rating, firstTry: false, lastStars: 0);
      return false;
    }

    final stars = _rules.starsForAnswer(
      correct: true,
      firstTry: s.firstTry,
      ms: ms,
    );
    final firstTryCorrect = s.firstTryCorrect + (s.firstTry ? 1 : 0);
    final ref = this.ref;
    ref.read(walletProvider.notifier).earn(stars, 'planet:addition');

    final nextIndex = s.index + 1;
    if (nextIndex >= total) {
      final bonus = _rules.planetBonus(
        problems: total,
        firstTryCorrect: firstTryCorrect,
      );
      ref.read(walletProvider.notifier).earn(bonus, 'planet:addition:bonus');
      state = s.copyWith(
        rating: rating,
        firstTryCorrect: firstTryCorrect,
        lastStars: stars,
        finished: true,
      );
      return true;
    }

    _clock
      ..reset()
      ..start();
    state = s.copyWith(
      problem: _nextProblem(rating),
      index: nextIndex,
      rating: rating,
      firstTry: true,
      firstTryCorrect: firstTryCorrect,
      lastStars: stars,
    );
    return true;
  }
}

final sessionProvider = NotifierProvider<PlanetSessionController, SessionState>(
  PlanetSessionController.new,
);
