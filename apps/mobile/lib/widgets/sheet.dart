import 'package:material_ui/material_ui.dart';

import '../art/art.dart';

/// Opens a rounded bottom sheet in the app's style.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  isDismissible: dismissible,
  enableDrag: dismissible,
  backgroundColor: const Color(0xFF1B2457),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  ),
  builder: (context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: SingleChildScrollView(child: builder(context)),
    ),
  ),
);

/// Orbi with a speech bubble.
class OrbiSays extends StatelessWidget {
  const OrbiSays(this.text, {super.key, this.art = Art.chrOrbiTalk});

  final String text;
  final String art;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(art, width: 64, height: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}

/// A full-width button used in sheets.
class SheetButton extends StatelessWidget {
  const SheetButton(this.label, {super.key, this.onPressed, this.dark = false});

  final String label;
  final VoidCallback? onPressed;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      backgroundColor: dark ? const Color(0xFF24306B) : const Color(0xFFFFC93C),
      foregroundColor: dark ? Colors.white : const Color(0xFF0E1433),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: FilledButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      ),
    );
  }
}
