import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../galaxy/planets.dart';
import 'minigame_screen.dart';

class MemoryCard {
  const MemoryCard(this.text, this.pair, {required this.isQuestion});

  final String text;
  final int pair;
  final bool isQuestion;
}

/// Builds [pairs] question/answer pairs with distinct answers and prompts.
List<MemoryCard> memoryDeck(
  Problem Function() next,
  int pairs, [
  Random? random,
]) {
  final cards = <MemoryCard>[];
  final seen = <String>{};
  for (var tries = 0; tries < 200 && cards.length < pairs * 2; tries++) {
    final p = next();
    final q = p.prompt, a = '${p.answer}';
    if (seen.contains(q) || seen.contains(a)) continue;
    seen
      ..add(q)
      ..add(a);
    final k = cards.length ~/ 2;
    cards
      ..add(MemoryCard(q, k, isQuestion: true))
      ..add(MemoryCard(a, k, isQuestion: false));
  }
  return cards..shuffle(random);
}

/// Stars for a finished memory game, as a multiple of the level's stars:
/// 3 with few misses, 2 with some, 1 otherwise.
int memoryMultiplier({required int misses, required int pairs}) =>
    misses <= pairs ~/ 2 ? 3 : (misses <= pairs ? 2 : 1);

/// Minnesjakten: turn two cards at a time and match each problem with its
/// answer.
class MemoryGame extends ConsumerStatefulWidget {
  const MemoryGame({super.key, required this.planet, required this.onEnd});

  final Planet planet;
  final ValueChanged<String> onEnd;

  /// Pairs on Lätt, Medel and Svår.
  static const pairs = {
    Difficulty.latt: 4,
    Difficulty.medel: 5,
    Difficulty.svar: 6,
  };

  @override
  ConsumerState<MemoryGame> createState() => _MemoryGameState();
}

class _MemoryGameState extends ConsumerState<MemoryGame> {
  late final List<MemoryCard> _cards;
  final _up = <int>[];
  final _done = <int>{};
  int _misses = 0;
  Timer? _flipBack;

  int get _pairs => _cards.length ~/ 2;

  @override
  void initState() {
    super.initState();
    final progress = ref.read(progressProvider.notifier);
    final level = ref
        .read(progressProvider)
        .of(widget.planet.id)
        .levelOrDefault;
    _cards = memoryDeck(
      () => progress.easyProblem(widget.planet.id),
      MemoryGame.pairs[level]!,
    );
  }

  @override
  void dispose() {
    _flipBack?.cancel();
    super.dispose();
  }

  void _flip(int i) {
    if (_up.length >= 2 || _up.contains(i) || _done.contains(i)) return;
    setState(() => _up.add(i));
    if (_up.length < 2) return;
    final a = _cards[_up[0]], b = _cards[_up[1]];
    if (a.pair == b.pair && a.isQuestion != b.isQuestion) {
      setState(() {
        _done.addAll(_up);
        _up.clear();
      });
      if (_done.length == _cards.length) _finish();
    } else {
      _misses++;
      _flipBack = Timer(const Duration(milliseconds: 1100), () {
        if (mounted) setState(_up.clear);
      });
    }
  }

  void _finish() {
    final stars = ref
        .read(progressProvider.notifier)
        .payBonus(
          widget.planet.id,
          memoryMultiplier(misses: _misses, pairs: _pairs),
          'memory:${widget.planet.id}',
        );
    Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      widget.onEnd(
        'Du hittade alla $_pairs par med $_misses '
        '${_misses == 1 ? 'miss' : 'missar'} och fick ${starsText(stars)}.',
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            '${_done.length ~/ 2} av $_pairs par · $_misses miss',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.1,
              children: [for (var i = 0; i < _cards.length; i++) _card(i)],
            ),
          ),
          const Text(
            'Lila kort är uppgifter och gula kort är svar.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _card(int i) {
    final c = _cards[i];
    final up = _up.contains(i) || _done.contains(i);
    final face = c.isQuestion
        ? const Color(0xFF7A45D6)
        : const Color(0xFFFFC93C);
    return Semantics(
      button: true,
      label: up ? c.text : 'Kort ${i + 1}',
      excludeSemantics: true,
      child: Material(
        color: _done.contains(i)
            ? const Color(0xFF39D98A)
            : up
            ? face
            : const Color(0xFF24306B),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: ValueKey('card-$i'),
          borderRadius: BorderRadius.circular(14),
          onTap: () => _flip(i),
          child: Center(
            child: Text(
              up ? c.text : widget.planet.symbol,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: up && !c.isQuestion && !_done.contains(i)
                    ? const Color(0xFF0E1433)
                    : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
