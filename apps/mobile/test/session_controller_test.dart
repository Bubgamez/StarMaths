import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:star_rescue/features/planet/session_controller.dart';

void main() {
  test('a run of correct answers finishes and fills the wallet', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final session = container.read(sessionProvider.notifier)..start();

    for (var i = 0; i < PlanetSessionController.total; i++) {
      final problem = container.read(sessionProvider).problem;
      expect(session.answer(problem.answer), isTrue);
    }

    expect(container.read(sessionProvider).finished, isTrue);
    // At least 1 star per problem, plus the perfect-run bonus.
    expect(
      container.read(walletProvider).yellowStars,
      greaterThanOrEqualTo(PlanetSessionController.total + 5),
    );
  });

  test('a wrong answer keeps the same problem and loses the first try', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final session = container.read(sessionProvider.notifier)..start();
    final problem = container.read(sessionProvider).problem;

    expect(session.answer(problem.answer + 1), isFalse);
    final s = container.read(sessionProvider);
    expect(s.index, 0);
    expect(s.firstTry, isFalse);
  });
}
