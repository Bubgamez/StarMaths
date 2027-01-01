import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sim_stage/sim_stage.dart';

import 'fit.dart';

/// The phone's own text field, on top of the one that the page drew.
class TextEntry extends StatefulWidget {
  const TextEntry({
    super.key,
    required this.look,
    required this.fit,
    required this.stage,
    required this.frame,
  });

  final InputLook look;
  final PageFit fit;
  final Stage stage;
  final Listenable frame;

  @override
  State<TextEntry> createState() => _TextEntryState();
}

class _TextEntryState extends State<TextEntry> {
  late final _text = TextEditingController(text: widget.look.value);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.requestFocus();
    _focus.addListener(_left);
  }

  void _left() {
    // the keyboard was put away
    if (_focus.hasFocus) return;
    final e = widget.look.el;
    Future.microtask(() => widget.stage.blur(e));
  }

  @override
  void dispose() {
    _focus.removeListener(_left);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = widget.fit.scale;
    final style = TextStyle(
      fontFamily: l.family,
      fontFamilyFallback: const ['Nunito', 'Symbols'],
      fontSize: l.size * k,
      fontWeight: l.weight >= 800
          ? FontWeight.w800
          : l.weight >= 700
          ? FontWeight.w700
          : FontWeight.w500,
      color: l.color,
    );
    return AnimatedBuilder(
      animation: widget.frame,
      // the page may move while the field is open
      builder: (context, child) => Positioned.fromRect(
        rect: widget.fit.toScreen(widget.stage.inputLook()?.rect ?? l.rect),
        child: child!,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: l.padding * k),
        child: Stack(
          alignment: l.center ? Alignment.center : Alignment.centerLeft,
          children: [
            ValueListenableBuilder(
              valueListenable: _text,
              builder: (_, v, _) => v.text.isEmpty
                  ? Text(
                      l.placeholder,
                      maxLines: 1,
                      style: style.copyWith(
                        color: l.color.withValues(alpha: .55),
                      ),
                    )
                  : const SizedBox(),
            ),
            EditableText(
              controller: _text,
              focusNode: _focus,
              style: style,
              cursorColor: l.color,
              backgroundCursorColor: l.color,
              textAlign: l.center ? TextAlign.center : TextAlign.start,
              textCapitalization: l.words
                  ? TextCapitalization.words
                  : TextCapitalization.none,
              keyboardType: l.numeric
                  ? const TextInputType.numberWithOptions(signed: true)
                  : TextInputType.text,
              textInputAction: TextInputAction.done,
              // a child's name is not for the keyboard to learn
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              inputFormatters: [
                if (l.maxLength case final n?)
                  LengthLimitingTextInputFormatter(n),
              ],
              onChanged: widget.stage.typed,
              onEditingComplete: () {},
              onSubmitted: (_) => widget.stage.submitted(),
            ),
          ],
        ),
      ),
    );
  }
}

/// The list behind a closed list on the page.
class SelectList extends StatelessWidget {
  const SelectList({super.key, required this.select, required this.onPick});

  final El select;

  /// Called with the chosen value, or null when nothing was chosen.
  final void Function(String? value) onPick;

  @override
  Widget build(BuildContext context) {
    final now = '${select.get('value')}';
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onPick(null),
      child: ColoredBox(
        color: const Color(0x990B0F26),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ColoredBox(
                  color: const Color(0xFFFFFFFF),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final o in select.all)
                          if (o.tag == 'option')
                            _row(o.attrs['value'] ?? o.text, o.text, now),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String value, String text, String now) => Semantics(
    button: true,
    selected: value == now,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onPick(value),
      child: Container(
        width: 320,
        constraints: const BoxConstraints(minHeight: 52),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        color: value == now ? const Color(0xFFE8EAFF) : null,
        child: Text(
          text,
          style: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 17,
            color: Color(0xFF14182F),
          ),
        ),
      ),
    ),
  );
}
