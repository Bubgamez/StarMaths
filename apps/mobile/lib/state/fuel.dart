import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Holds today's fuel. In memory for now; Drift persistence comes in sprint 3.
class FuelController extends Notifier<FuelState> {
  @override
  FuelState build() => FuelState(date: LocalDate.fromDateTime(DateTime.now()));

  JumpRefusal? tryJump(String planetId, {required bool subscriptionPlanet}) {
    final today = state.on(LocalDate.fromDateTime(DateTime.now()));
    final refusal = today.refusal(
      planetId: planetId,
      subscriptionPlanet: subscriptionPlanet,
      isSubscriber: false,
    );
    state = refusal == null ? today.jump(planetId) : today;
    return refusal;
  }
}

final fuelProvider = NotifierProvider<FuelController, FuelState>(
  FuelController.new,
);
