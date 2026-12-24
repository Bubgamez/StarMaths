import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:star_rescue/features/galaxy/planets.dart';
import 'package:star_rescue/features/minigames/memory_game.dart';
import 'package:star_rescue/features/minigames/minigame.dart';
import 'package:star_rescue/features/minigames/minigame_screen.dart';
import 'package:star_rescue/features/minigames/tower_game.dart';
import 'package:star_rescue/state/progress.dart';
import 'package:star_rescue/state/wallet.dart';
import 'package:star_rescue/widgets/question_view.dart';

Future<ProviderContainer> pumpGame(
  WidgetTester tester,
  Minigame game, {
  Difficulty level = Difficulty.medel,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final c = ProviderContainer();
  addTearDown(c.dispose);
  c.read(progressProvider.notifier).setLevel('add', level);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        home: MinigameScreen(planet: planetById('add'), game: game),
      ),
    ),
  );
  await tester.pump();
  return c;
}

void main() {
  testWidgets('Minnesjakten deals 2 cards per pair by level', (tester) async {
    for (final level in Difficulty.values) {
      await pumpGame(tester, Minigame.memory, level: level);
      expect(
        find.byType(InkWell).evaluate().where((e) {
          final key = e.widget.key;
          return key is ValueKey<String> && key.value.startsWith('card-');
        }).length,
        MemoryGame.pairs[level]! * 2,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Tornbygget builds a block and pays stars per right answer', (
    tester,
  ) async {
    final c = await pumpGame(tester, Minigame.tower);
    expect(find.text('⏱ ${TowerGame.seconds} s'), findsOneWidget);
    final view = tester.widget<QuestionView>(find.byType(QuestionView));
    await tester.tap(find.byKey(ValueKey('option-${view.problem.answer}')));
    await tester.pump();
    expect(find.text('1 rätt'), findsOneWidget);
    expect(c.read(walletProvider).yellowStars, 2);

    // Time runs out and the game ends with a summary.
    await tester.pump(const Duration(seconds: TowerGame.seconds + 1));
    await tester.pumpAndSettle();
    expect(find.text('Tornbygget klart!'), findsOneWidget);
    expect(find.text('Spela igen'), findsOneWidget);
  });

  testWidgets('Meteorregn pays for the right meteor', (tester) async {
    final c = await pumpGame(tester, Minigame.meteor);
    // Halfway down every meteor is on screen, whatever its random start
    // height (at 2 s a high one could still be above the top edge).
    await tester.pump(const Duration(seconds: 4));
    expect(find.textContaining('Meteor 1 av 8'), findsOneWidget);
    final prompt = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((t) => t.contains('= '));
    // Plus planet, Medel, new player: "a + ? = 10".
    final a = int.parse(prompt.split(' ').first);
    await tester.tap(find.byKey(ValueKey('rock-${10 - a}')));
    await tester.pump();
    expect(c.read(walletProvider).yellowStars, 2);
    expect(find.text('Rätt! +2 stjärnor'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });
}
