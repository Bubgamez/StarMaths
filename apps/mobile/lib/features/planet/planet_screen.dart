import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../galaxy/planets.dart';
import 'session_controller.dart';
import 'starfield_game.dart';

/// Flame scene in the background, Flutter widgets for the problem on top.
class PlanetScreen extends ConsumerStatefulWidget {
  const PlanetScreen({super.key, required this.planet});

  final Planet planet;

  @override
  ConsumerState<PlanetScreen> createState() => _PlanetScreenState();
}

class _PlanetScreenState extends ConsumerState<PlanetScreen> {
  late final StarfieldGame _game = StarfieldGame(
    planetColor: widget.planet.color,
  );
  String _input = '';
  String? _feedback;

  void _press(String key) {
    setState(() {
      if (key == '⌫') {
        if (_input.isNotEmpty) _input = _input.substring(0, _input.length - 1);
      } else if (key == 'OK') {
        if (_input.isEmpty) return;
        final right = ref
            .read(sessionProvider.notifier)
            .answer(int.parse(_input));
        final stars = ref.read(sessionProvider).lastStars;
        _feedback = right ? '+$stars ★' : 'Not quite, try again!';
        _input = '';
      } else if (_input.length < 4) {
        _input += key;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.planet.name),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Positioned.fill(child: GameWidget(game: _game)),
          SafeArea(
            child: s.finished
                ? _Finished(onDone: () => Navigator.of(context).pop())
                : Column(
                    children: [
                      const SizedBox(height: 16),
                      Text('${s.index + 1} / ${s.total}'),
                      const Spacer(),
                      Text(
                        '${s.problem.prompt} = ${_input.isEmpty ? '?' : _input}',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(_feedback ?? ''),
                      const Spacer(),
                      _Keypad(onKey: _press),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Keypad extends StatelessWidget {
  const _Keypad({required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '⌫', '0', 'OK'];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final k in keys)
            SizedBox(
              width: 88,
              height: 64,
              child: FilledButton.tonal(
                onPressed: () => onKey(k),
                child: Text(k, style: const TextStyle(fontSize: 24)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Finished extends StatelessWidget {
  const _Finished({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Planet cleared!',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onDone,
            child: const Text('Back to the galaxy'),
          ),
        ],
      ),
    );
  }
}
