import 'package:economy/economy.dart';
import 'package:test/test.dart';

void main() {
  final monday = LocalDate(2027, 1, 4);
  final tuesday = LocalDate(2027, 1, 5);

  JumpRefusal? free(FuelState s, String planet) => s.refusal(
    planetId: planet,
    subscriptionPlanet: false,
    isSubscriber: false,
  );

  test('a free player gets one new planet a day', () {
    var s = FuelState(date: monday);
    expect(free(s, 'addition'), isNull);
    s = s.jump('addition');
    expect(s.fuelLeft, 0);
    expect(free(s, 'subtraction'), JumpRefusal.noFuel);
  });

  test('replaying a planet visited today is free', () {
    final s = FuelState(date: monday).jump('addition');
    expect(free(s, 'addition'), isNull);
  });

  test('fuel refills on a new day', () {
    final s = FuelState(date: monday).jump('addition').on(tuesday);
    expect(s.fuelLeft, 1);
    expect(free(s, 'subtraction'), isNull);
  });

  test('the same day keeps its state', () {
    final s = FuelState(date: monday).jump('addition');
    expect(s.on(LocalDate(2027, 1, 4)).fuelLeft, 0);
  });

  test('subscribers have unlimited jumps', () {
    final s = FuelState(date: monday).jump('addition');
    expect(
      s.refusal(
        planetId: 'subtraction',
        subscriptionPlanet: false,
        isSubscriber: true,
      ),
      isNull,
    );
  });

  test('subscription planets need a subscription', () {
    final s = FuelState(date: monday);
    expect(
      s.refusal(
        planetId: 'fraction-nebula',
        subscriptionPlanet: true,
        isSubscriber: false,
      ),
      JumpRefusal.subscriptionPlanet,
    );
    expect(
      s.refusal(
        planetId: 'fraction-nebula',
        subscriptionPlanet: true,
        isSubscriber: true,
      ),
      isNull,
    );
  });
}
