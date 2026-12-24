import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maths_core/maths_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:star_rescue/features/planet/mission_screen.dart';
import 'package:star_rescue/main.dart';
import 'package:star_rescue/state/fuel.dart';
import 'package:star_rescue/state/progress.dart';
import 'package:star_rescue/state/wallet.dart';

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(StarRescueApp)));

Future<void> pumpApp(WidgetTester tester, {bool intro = false}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(child: StarRescueApp(showIntroOnStart: intro)),
  );
}

void main() {
  testWidgets('the galaxy is in Swedish', (tester) async {
    await pumpApp(tester);
    expect(find.text('Galaxen'), findsOneWidget);
    for (final name in [
      'Plusplaneten',
      'Minusmånen',
      'Gångertitanen',
      'Divida',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Robotkompisar: 0 av 5'), findsOneWidget);
  });

  testWidgets('first launch tells the story, then how to play', (tester) async {
    await pumpApp(tester, intro: true);
    await tester.pumpAndSettle();
    expect(find.text('Säsong 1 · 1 av 4'), findsOneWidget);
    await tester.tap(find.text('Hoppa över'));
    await tester.pumpAndSettle();
    expect(find.text('Så spelar du'), findsWidgets);
    expect(find.text('Börja utforska'), findsOneWidget);
  });

  testWidgets('the help button opens Så spelar du', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Så spelar du'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hej pilot! Jag är Orbi. Så här spelar du.'),
      findsOneWidget,
    );
  });

  testWidgets('a locked planet does not use fuel', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Bråknebulosan'));
    await tester.pump();
    expect(
      find.text('Be en vuxen att låsa upp den här planeten.'),
      findsOneWidget,
    );
    expect(containerOf(tester).read(fuelProvider).fuelLeft, 1);
  });

  testWidgets('first landing asks for a level, and Svår pays 3 stars', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Plusplaneten'));
    await tester.pumpAndSettle();
    expect(find.text('Hur svårt vill du ha det?'), findsOneWidget);

    await tester.tap(find.text('Svår'));
    await tester.pumpAndSettle();
    expect(find.text('Svår: 3 stjärnor per rätt svar'), findsOneWidget);
    expect(find.text('Starta uppdrag'), findsOneWidget);
    expect(find.text('Utforska planeten'), findsOneWidget);

    final c = containerOf(tester);
    expect(c.read(fuelProvider).fuelLeft, 0);
    expect(c.read(progressProvider).of('add').level, Difficulty.svar);
  });

  testWidgets('a right first answer in a mission pays the level stars', (
    tester,
  ) async {
    await pumpApp(tester);
    final c = containerOf(tester);
    c.read(progressProvider.notifier).setLevel('add', Difficulty.medel);
    await tester.tap(find.text('Plusplaneten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Starta uppdrag'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Fråga 1 av 10'), findsOneWidget);
    final state = tester.state(find.byType(MissionScreen));
    // ignore: avoid_dynamic_calls
    final Problem problem = (state as dynamic).problemForTest as Problem;
    await tester.tap(find.byKey(ValueKey('option-${problem.answer}')));
    await tester.pump();
    expect(c.read(walletProvider).yellowStars, 2);
    expect(find.text('+2 ★'), findsOneWidget);

    // The next problem starts by itself.
    await tester.pump(MissionScreen.nextDelay);
    expect(find.text('Fråga 2 av 10'), findsOneWidget);
  });

  testWidgets('a wrong first answer pays nothing', (tester) async {
    await pumpApp(tester);
    final c = containerOf(tester);
    c.read(progressProvider.notifier).setLevel('add', Difficulty.svar);
    await tester.tap(find.text('Plusplaneten'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Starta uppdrag'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final state = tester.state(find.byType(MissionScreen));
    // ignore: avoid_dynamic_calls
    final Problem problem = (state as dynamic).problemForTest as Problem;
    final wrong = problem.options.firstWhere((o) => o != problem.answer);
    await tester.tap(find.byKey(ValueKey('option-$wrong')));
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('option-${problem.answer}')));
    await tester.pump();
    expect(c.read(walletProvider).yellowStars, 0);
    expect(find.text('Rätt! Bra kämpat.'), findsOneWidget);
    await tester.pump(MissionScreen.nextDelay);
  });
}
