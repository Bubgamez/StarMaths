/// A calendar day in the child's local time zone, with no time of day.
class LocalDate implements Comparable<LocalDate> {
  LocalDate(int year, int month, int day)
    : _date = DateTime.utc(year, month, day);

  LocalDate.fromDateTime(DateTime t) : this(t.year, t.month, t.day);

  final DateTime _date;

  int get year => _date.year;
  int get month => _date.month;
  int get day => _date.day;

  @override
  int compareTo(LocalDate other) => _date.compareTo(other._date);

  @override
  bool operator ==(Object other) => other is LocalDate && other._date == _date;

  @override
  int get hashCode => _date.hashCode;

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// Why a jump was refused.
enum JumpRefusal { noFuel, subscriptionPlanet }

/// Fuel for one child: free players get [freeJumpsPerDay] jumps to a new
/// planet per day, and replaying a planet already visited today is free.
/// Fuel refills at local midnight. Subscribers have unlimited jumps.
///
/// Fuel is never sold separately, only through the family subscription.
class FuelState {
  const FuelState({
    required this.date,
    this.visitedToday = const {},
    this.freeJumpsPerDay = 1,
  });

  final LocalDate date;
  final Set<String> visitedToday;
  final int freeJumpsPerDay;

  int get jumpsUsed => visitedToday.length;

  /// Fuel left today for a free player.
  int get fuelLeft => (freeJumpsPerDay - jumpsUsed).clamp(0, freeJumpsPerDay);

  /// Returns the state for [today], refilling the tank if the day has changed.
  FuelState on(LocalDate today) => today == date
      ? this
      : FuelState(date: today, freeJumpsPerDay: freeJumpsPerDay);

  /// Why the child cannot jump to [planetId] right now, or null if they can.
  JumpRefusal? refusal({
    required String planetId,
    required bool subscriptionPlanet,
    required bool isSubscriber,
  }) {
    if (subscriptionPlanet && !isSubscriber) {
      return JumpRefusal.subscriptionPlanet;
    }
    if (isSubscriber || visitedToday.contains(planetId)) return null;
    return fuelLeft > 0 ? null : JumpRefusal.noFuel;
  }

  /// Records a jump to [planetId]. Call only after [refusal] returned null.
  FuelState jump(String planetId) => FuelState(
    date: date,
    visitedToday: {...visitedToday, planetId},
    freeJumpsPerDay: freeJumpsPerDay,
  );
}
