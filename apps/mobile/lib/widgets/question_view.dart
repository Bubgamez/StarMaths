import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';

import '../art/art.dart';

/// Shows one multiple-choice problem with Orbi's hint.
///
/// A wrong button turns red and is disabled, and the child tries again.
/// [onRight] fires once, with whether the first answer was right.
class QuestionView extends StatefulWidget {
  const QuestionView({
    super.key,
    required this.problem,
    required this.color,
    required this.onRight,
    this.compact = false,
    this.showHint = true,
  });

  final Problem problem;
  final Color color;
  final ValueChanged<bool> onRight;
  final bool compact;
  final bool showHint;

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  final _wrong = <int>{};
  bool _done = false;
  bool _hinted = false;

  @override
  void didUpdateWidget(QuestionView old) {
    super.didUpdateWidget(old);
    if (!identical(old.problem, widget.problem)) {
      _wrong.clear();
      _done = false;
      _hinted = false;
    }
  }

  void _pick(int option) {
    if (_done || _wrong.contains(option)) return;
    if (widget.problem.isCorrect(option)) {
      setState(() => _done = true);
      // A hint does not cost the star: the first answer still counts.
      widget.onRight(_wrong.isEmpty);
    } else {
      setState(() => _wrong.add(option));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.problem;
    final big = widget.compact ? 30.0 : 40.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.all(widget.compact ? 12 : 18),
          decoration: BoxDecoration(
            color: const Color(0xFF1B2457).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              if (p.story != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    p.story!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Text(
                p.prompt.contains('?') ? p.prompt : '${p.prompt} = ?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: big, fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: widget.compact ? 2.6 : 2.2,
          children: [
            for (final o in p.options)
              FilledButton(
                key: ValueKey('option-$o'),
                onPressed: _wrong.contains(o) || _done ? null : () => _pick(o),
                style: FilledButton.styleFrom(
                  backgroundColor: _done && p.isCorrect(o)
                      ? const Color(0xFF39D98A)
                      : const Color(0xFF24306B),
                  disabledBackgroundColor: _wrong.contains(o)
                      ? const Color(0xFFFF5A6E).withValues(alpha: 0.5)
                      : _done && p.isCorrect(o)
                      ? const Color(0xFF39D98A)
                      : const Color(0xFF24306B),
                  disabledForegroundColor: Colors.white70,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  '$o',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
          ],
        ),
        if (widget.showHint && !_done) ...[
          const SizedBox(height: 10),
          if (_hinted)
            Row(
              children: [
                Image.asset(Art.chrOrbiHint, width: 48, height: 48),
                const SizedBox(width: 10),
                Expanded(child: Text(p.hint)),
              ],
            )
          else
            TextButton(
              onPressed: () => setState(() => _hinted = true),
              child: const Text('Ledtråd från Orbi'),
            ),
        ],
      ],
    );
  }
}
