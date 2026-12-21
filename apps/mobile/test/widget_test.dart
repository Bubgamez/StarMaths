import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_rescue/features/galaxy/galaxy_controller.dart';
import 'package:star_rescue/main.dart';

void main() {
  testWidgets('galaxy shows the free planets', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StarRescueApp()));
    expect(find.text('Addition'), findsOneWidget);
    expect(find.text('Subtraction'), findsOneWidget);
    expect(find.text('Multiplication'), findsOneWidget);
  });

  testWidgets('tapping an unbuilt planet does not use fuel', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StarRescueApp()));
    await tester.tap(find.text('Subtraction'));
    await tester.pump();

    expect(find.text('Subtraction is still being built.'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(StarRescueApp)),
    );
    expect(container.read(fuelProvider).fuelLeft, 1);
  });

  testWidgets('landing on Addition uses the day\'s fuel', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: StarRescueApp()));
    await tester.tap(find.text('Addition'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('1 / 10'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(StarRescueApp)),
    );
    expect(container.read(fuelProvider).fuelLeft, 0);
  });
}
