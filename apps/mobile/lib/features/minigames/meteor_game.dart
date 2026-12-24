import 'dart:async';
import 'dart:math';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../galaxy/planets.dart';
import 'minigame.dart';
import 'minigame_screen.dart';

class _Rock {
  _Rock(this.value, this.x, this.offset);

  final int value;
  final double x;

  /// How far above the top the rock starts, in points.
  final double offset;
  bool gone = false;
}

/// Meteorregn: four meteors fall, each with an answer. Tap the right one
/// before it lands. [rounds] meteors per game.
class MeteorGame extends ConsumerStatefulWidget {
  const MeteorGame({super.key, required this.planet, required this.onEnd});

  final Planet planet;
  final ValueChanged<String> onEnd;

  static const rounds = 8;

  /// Seconds a meteor takes to land on Lätt, Medel and Svår.
  static const fallSeconds = {
    Difficulty.latt: 10.0,
    Difficulty.medel: 8.0,
    Difficulty.svar: 6.5,
  };

  @override
  ConsumerState<MeteorGame> createState() => _MeteorGameState();
}

class _MeteorGameState extends ConsumerState<MeteorGame>
    with SingleTickerProviderStateMixin {
  final _random = Random();
  late final Ticker _ticker = createTicker(_tick);
  late Problem _problem;
  late List<_Rock> _rocks;
  Duration _roundStart = Duration.zero;
  Duration _now = Duration.zero;
  int _round = 0;
  int _tries = 0;
  int _got = 0;
  int _stars = 0;
  bool _locked = false;
  String _message = Minigame.meteor.howTo;
  Timer? _next;

  double get _fall =>
      MeteorGame.fallSeconds[ref
          .read(progressProvider)
          .of(widget.planet.id)
          .levelOrDefault]!;

  @override
  void initState() {
    super.initState();
    _newRound();
    _ticker.start();
  }

  @override
  void dispose() {
    _next?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  void _newRound() {
    _problem = ref
        .read(progressProvider.notifier)
        .easyProblem(widget.planet.id);
    final xs = [0.125, 0.375, 0.625, 0.875]..shuffle(_random);
    _rocks = [
      for (var i = 0; i < _problem.options.length; i++)
        _Rock(
          _problem.options[i],
          xs[i],
          70 + _random.nextDouble() * 90 + i * 35,
        ),
    ];
    _tries = 0;
    _locked = false;
    _roundStart = _now;
    _round++;
  }

  double _progress() => (_now - _roundStart).inMilliseconds / (_fall * 1000);

  void _tick(Duration elapsed) {
    _now = elapsed;
    if (_locked) return;
    final right = _rocks.firstWhere((r) => r.value == _problem.answer);
    if (_progress() >= 1 + right.offset / 600) {
      _locked = true;
      ref
          .read(progressProvider.notifier)
          .answer(
            widget.planet.id,
            _problem,
            rightFirstTry: false,
            source: 'meteor:${widget.planet.id}',
          );
      _message = 'Den landade! Svaret var ${_problem.answer}.';
      _next = Timer(const Duration(milliseconds: 1800), _advance);
    }
    setState(() {});
  }

  void _tap(_Rock rock) {
    if (_locked || rock.gone) return;
    if (rock.value != _problem.answer) {
      setState(() {
        rock.gone = true;
        _tries++;
        _message = 'Inte riktigt. ${_problem.hint}';
      });
      return;
    }
    final first = _tries == 0;
    final result = ref
        .read(progressProvider.notifier)
        .answer(
          widget.planet.id,
          _problem,
          rightFirstTry: first,
          source: 'meteor:${widget.planet.id}',
        );
    setState(() {
      _locked = true;
      if (first) _got++;
      _stars += result.stars;
      _message = first
          ? 'Rätt! +${starsText(result.stars)}'
          : 'Rätt! Ingen stjärna den här gången.';
    });
    _next = Timer(const Duration(milliseconds: 900), _advance);
  }

  void _advance() {
    if (!mounted) return;
    if (_round >= MeteorGame.rounds) {
      _ticker.stop();
      widget.onEnd(
        'Du tog $_got av ${MeteorGame.rounds} meteorer på första försöket '
        'och fick ${starsText(_stars)}.',
      );
      return;
    }
    setState(() {
      _message = Minigame.meteor.howTo;
      _newRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                'Meteor $_round av ${MeteorGame.rounds} · $_got rätt',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                _problem.prompt.contains('?')
                    ? _problem.prompt
                    : '${_problem.prompt} = ?',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const rockSize = 76.0;
              final ground = box.maxHeight - 40 - rockSize;
              final p = _progress();
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 40,
                    child: ColoredBox(color: widget.planet.color),
                  ),
                  for (final r in _rocks)
                    if (!r.gone)
                      Positioned(
                        left: r.x * box.maxWidth - rockSize / 2,
                        top: min(ground, -r.offset + (ground + r.offset) * p),
                        width: rockSize,
                        height: rockSize,
                        child: Semantics(
                          button: true,
                          label: 'Svar ${r.value}',
                          excludeSemantics: true,
                          child: GestureDetector(
                            key: ValueKey('rock-${r.value}'),
                            onTap: () => _tap(r),
                            child: DecoratedBox(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    Color(0xFFFFB36B),
                                    Color(0xFF8A4A2A),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${r.value}',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(_message, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
