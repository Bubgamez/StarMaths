import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/progress.dart';
import '../../widgets/question_view.dart';
import '../../widgets/sheet.dart';
import '../../widgets/star_count.dart';
import '../galaxy/planets.dart';
import 'starfield_game.dart';

/// A mission of [length] problems over a Flame starfield.
///
/// A right answer shows the stars it earned, and the next problem starts by
/// itself after [nextDelay].
class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key, required this.planet});

  final Planet planet;

  static const length = 10;
  static const nextDelay = Duration(milliseconds: 1600);

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  late final _game = StarfieldGame(planetColor: widget.planet.color);
  late Problem _problem;
  int _index = 0;
  int _rightFirst = 0;
  int _earned = 0;
  String? _message;
  Timer? _next;

  /// The problem on screen, for widget tests.
  @visibleForTesting
  Problem get problemForTest => _problem;

  @override
  void initState() {
    super.initState();
    _problem = ref
        .read(progressProvider.notifier)
        .missionProblem(widget.planet.id);
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  void _onRight(bool firstTry) {
    final result = ref
        .read(progressProvider.notifier)
        .answer(
          widget.planet.id,
          _problem,
          rightFirstTry: firstTry,
          source: 'mission:${widget.planet.id}',
        );
    setState(() {
      if (firstTry) _rightFirst++;
      _earned += result.stars;
      _message = [
        if (result.stars > 0) '+${result.stars} ★' else 'Rätt! Bra kämpat.',
        switch (result.change) {
          DialChange.hotStreak =>
            '${ref.read(progressProvider).of(widget.planet.id).dial.streak} '
                'rätt i rad! Svårare matte',
          DialChange.up => 'Lite svårare nu!',
          DialChange.down => 'Lite lättare nu',
          DialChange.none => null,
        },
      ].nonNulls.join('\n');
    });
    _next = Timer(MissionScreen.nextDelay, _advance);
  }

  void _advance() {
    if (!mounted) return;
    setState(() {
      _index++;
      _message = null;
      if (_index < MissionScreen.length) {
        _problem = ref
            .read(progressProvider.notifier)
            .missionProblem(widget.planet.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = _index >= MissionScreen.length;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.planet.name),
        backgroundColor: Colors.transparent,
        actions: const [StarCount(), SizedBox(width: 12)],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _game)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: done ? _finished(context) : _question(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _question() => Column(
    children: [
      Text(
        'Fråga ${_index + 1} av ${MissionScreen.length}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      const Spacer(),
      QuestionView(
        problem: _problem,
        color: widget.planet.color,
        onRight: _onRight,
      ),
      SizedBox(
        height: 64,
        child: Center(
          child: Text(
            _message ?? '',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFFC93C),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _finished(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Uppdraget klart!',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          '$_rightFirst av ${MissionScreen.length} rätt på första försöket. '
          'Du fick $_earned ★.',
          textAlign: TextAlign.center,
        ),
        SheetButton(
          'Tillbaka till planeten',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
