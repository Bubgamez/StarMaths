import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../art/art.dart';
import '../state/wallet.dart';

/// The gold star counter shown in the top bar.
class StarCount extends ConsumerWidget {
  const StarCount({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stars = ref.watch(walletProvider).yellowStars;
    return Semantics(
      label: '$stars stjärnor',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(Art.uiStarGold, width: 24, height: 24),
          Text(
            ' $stars',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
