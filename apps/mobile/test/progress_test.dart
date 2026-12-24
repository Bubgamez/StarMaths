import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maths_core/maths_core.dart';
import 'package:star_rescue/features/minigames/memory_game.dart';
import 'package:star_rescue/features/minigames/minigame.dart';
import 'package:star_rescue/features/surface/surface_layout.dart';
import 'package:star_rescue/state/progress.dart';
import 'package:star_rescue/state/wallet.dart';

ProviderContainer make() {
  final c = ProviderContainer(
    overrides: [
      progressProvider.overrideWith(() => ProgressController(Random(1))),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('ProgressController', () {
    test('right first answers pay 1, 2 or 3 stars by level', () {
      for (final level in Difficulty.values) {
        final c = make();
        final p = c.read(progressProvider.notifier)..setLevel('add', level);
        final problem = p.missionProblem('add');
        final r = p.answer('add', problem, rightFirstTry: true, source: 'test');
        expect(r.stars, level.starsPerRight);
        expect(c.read(walletProvider).yellowStars, level.starsPerRight);
      }
    });

    test('a wrong first answer pays nothing', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      final r = p.answer(
        'add',
        p.missionProblem('add'),
        rightFirstTry: false,
        source: 'test',
      );
      expect(r.stars, 0);
      expect(c.read(walletProvider).yellowStars, 0);
    });

    test('5 right in a row makes the maths harder', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      DialChange? last;
      for (var i = 0; i < 5; i++) {
        last = p
            .answer(
              'mul',
              p.missionProblem('mul'),
              rightFirstTry: true,
              source: 'test',
            )
            .change;
      }
      expect(last, DialChange.hotStreak);
      expect(c.read(progressProvider).of('mul').dial.value, 1);
      expect(p.missionProblem('mul').dial, 1);
    });

    test('the level shifts the dial problems are made with', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      p.setLevel('add', Difficulty.latt);
      expect(p.missionProblem('add').dial, -2);
      p.setLevel('add', Difficulty.svar);
      expect(p.missionProblem('add').dial, 2);
    });

    test('mini-game answers can pay without moving the dial', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      for (var i = 0; i < 5; i++) {
        p.answer(
          'add',
          p.easyProblem('add'),
          rightFirstTry: true,
          source: 'test',
          adapt: false,
        );
      }
      expect(c.read(progressProvider).of('add').dial.value, 0);
      expect(c.read(walletProvider).yellowStars, 10);
    });

    test('the robot hides in one spot, away from the landing pad', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      final spot = p.robotSpot('sub');
      expect(spot, inInclusiveRange(2, hidingSpots - 1));
      expect(p.robotSpot('sub'), spot);
    });

    test('finding a robot counts it and makes it follow', () {
      final c = make();
      c.read(progressProvider.notifier).foundRobot('div');
      final s = c.read(progressProvider);
      expect(s.robotsFound, 1);
      expect(s.robotWith, 'div');
      expect(s.of('div').robotFound, isTrue);
    });

    test('the guard cycles through its facts', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      final first = p.nextFact('add');
      p
        ..nextFact('add')
        ..nextFact('add');
      expect(p.nextFact('add'), first);
    });
  });

  group('surface', () {
    test('the radar warms up near the robot', () {
      const robot = Offset(800, 640);
      expect(SurfaceLayout.radarLevel(robot, robot), 4);
      expect(SurfaceLayout.radarLevel(const Offset(800, 1000), robot), 3);
      expect(SurfaceLayout.radarLevel(SurfaceLayout.start, robot), 0);
      expect(SurfaceLayout.radarWords.last, 'Jättevarmt!');
    });

    test('standing at a spot offers a search until it is searched', () {
      final at = SurfaceLayout.spots[2].translate(0, 60);
      expect(
        targetAt(at, robotFound: false, searched: {}),
        const SearchSpot(2),
      );
      expect(targetAt(at, robotFound: false, searched: {2}), isNull);
      expect(targetAt(at, robotFound: true, searched: {}), isNull);
    });

    test('stations and the guard are found by walking up to them', () {
      final meteor = SurfaceLayout.stations[Minigame.meteor]!;
      expect(
        targetAt(meteor.translate(0, 40), robotFound: true, searched: {}),
        const GameStation(Minigame.meteor),
      );
      expect(
        targetAt(
          SurfaceLayout.guard.translate(0, 30),
          robotFound: true,
          searched: {},
        ),
        const GuardSpot(),
      );
    });

    test('props and the map edge block walking', () {
      expect(SurfaceLayout.blocked(const Offset(10, 500)), isTrue);
      expect(
        SurfaceLayout.blocked(SurfaceLayout.spots[0].translate(0, -20)),
        isTrue,
      );
      expect(SurfaceLayout.blocked(SurfaceLayout.start), isFalse);
      expect(nearPad(SurfaceLayout.start), isFalse);
      expect(nearPad(SurfaceLayout.pad.translate(0, -100)), isTrue);
    });
  });

  group('Minnesjakten', () {
    test('the deck has matching pairs with distinct texts', () {
      final c = make();
      final p = c.read(progressProvider.notifier);
      final deck = memoryDeck(() => p.easyProblem('mul'), 6);
      expect(deck.length, 12);
      expect(deck.map((c) => c.text).toSet().length, 12);
      for (var k = 0; k < 6; k++) {
        final pair = deck.where((c) => c.pair == k).toList();
        expect(pair.length, 2);
        expect(pair.where((c) => c.isQuestion).length, 1);
      }
    });

    test('fewer misses pay more', () {
      expect(memoryMultiplier(misses: 2, pairs: 5), 3);
      expect(memoryMultiplier(misses: 5, pairs: 5), 2);
      expect(memoryMultiplier(misses: 9, pairs: 5), 1);
    });
  });
}
