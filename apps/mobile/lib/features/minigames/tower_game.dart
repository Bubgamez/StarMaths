import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../../widgets/question_view.dart';
import '../galaxy/planets.dart';
import 'minigame_screen.dart';

/// Tornbygget: answer as many as you can in [seconds]; every right answer
/// adds a block. The goal line is at [goal] blocks.
class TowerGame extends ConsumerStatefulWidget {
  const TowerGame({super.key, required this.planet, required this.onEnd});

  final Planet planet;
  final ValueChanged<String> onEnd;

  static const seconds = 60;
  static const goal = 10;

  @override
  ConsumerState<TowerGame> createState() => _TowerGameState();
}

class _TowerGameState extends ConsumerState<TowerGame> {
  late Problem _problem;
  late final Timer _clock;
  Timer? _next;
  int _left = TowerGame.seconds;
  int _height = 0;
  int _stars = 0;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _problem = ref
        .read(progressProvider.notifier)
        .easyProblem(widget.planet.id);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _over) return;
      setState(() => _left--);
      if (_left <= 0) _end();
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _next?.cancel();
    super.dispose();
  }

  void _end() {
    if (_over) return;
    _over = true;
    _clock.cancel();
    widget.onEnd(
      'Tornet blev $_height block högt. Du fick ${starsText(_stars)}.',
    );
  }

  void _onRight(bool firstTry) {
    final result = ref
        .read(progressProvider.notifier)
        .answer(
          widget.planet.id,
          _problem,
          rightFirstTry: firstTry,
          source: 'tower:${widget.planet.id}',
        );
    setState(() {
      _height++;
      _stars += result.stars;
    });
    _next = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || _over) return;
      setState(
        () => _problem = ref
            .read(progressProvider.notifier)
            .easyProblem(widget.planet.id),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.planet.color;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  label: 'Tornet är $_height block högt',
                  excludeSemantics: true,
                  child: Container(
                    width: 96,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B2457),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _height >= TowerGame.goal
                              ? 'Toppen!'
                              : 'Mål ${TowerGame.goal}',
                          style: const TextStyle(
                            color: Color(0xFFFFC93C),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        for (var i = _height - 1; i >= 0; i--)
                          Container(
                            height: (220 / (_height < 10 ? 10 : _height))
                                .clamp(6, 22)
                                .toDouble(),
                            width: i.isOdd ? 62 : 70,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: i.isOdd ? color : Colors.white70,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '⏱ $_left s',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: _left <= 10
                                  ? const Color(0xFFFF8E9C)
                                  : Colors.white,
                            ),
                          ),
                          Text(
                            '$_height rätt',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: QuestionView(
                            problem: _problem,
                            color: color,
                            compact: true,
                            showHint: false,
                            onRight: _onRight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
