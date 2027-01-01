/// The two currencies a child can hold.
enum Currency { yellowStar, redStar }

/// One change to a wallet. The wallet is never edited directly: it is the sum
/// of its events, so events made offline can be replayed and merged by [id]
/// without counting anything twice.
class WalletEvent {
  const WalletEvent({
    required this.id,
    required this.currency,
    required this.amount,
    required this.source,
    required this.createdAt,
  });

  /// Globally unique id (a UUID generated on the device).
  final String id;
  final Currency currency;

  /// Positive when earned, negative when spent.
  final int amount;

  /// What caused it, for example `planet:addition` or `shop:hull.comet`.
  final String source;
  final DateTime createdAt;
}

/// Thrown when spending more than the wallet holds.
class InsufficientFundsException implements Exception {
  const InsufficientFundsException(this.currency, this.needed, this.available);

  final Currency currency;
  final int needed;
  final int available;

  @override
  String toString() =>
      'InsufficientFundsException: need $needed ${currency.name}, have $available';
}

/// A child's balance, built from an append-only list of [WalletEvent]s.
class Wallet {
  Wallet._(this._events);

  /// Builds a wallet from events, ignoring any event id seen before.
  factory Wallet.fromEvents(Iterable<WalletEvent> events) {
    final byId = <String, WalletEvent>{};
    for (final e in events) {
      byId.putIfAbsent(e.id, () => e);
    }
    return Wallet._(List.unmodifiable(byId.values));
  }

  static final Wallet empty = Wallet._(const []);

  final List<WalletEvent> _events;

  List<WalletEvent> get events => _events;

  int balance(Currency currency) => _events
      .where((e) => e.currency == currency)
      .fold(0, (sum, e) => sum + e.amount);

  int get yellowStars => balance(Currency.yellowStar);
  int get redStars => balance(Currency.redStar);

  /// Adds [event]. Re-applying an event with a known id changes nothing.
  /// Spending more than the balance throws [InsufficientFundsException].
  Wallet apply(WalletEvent event) {
    if (_events.any((e) => e.id == event.id)) return this;
    if (event.amount < 0) {
      final have = balance(event.currency);
      if (have + event.amount < 0) {
        throw InsufficientFundsException(event.currency, -event.amount, have);
      }
    }
    return Wallet._(List.unmodifiable([..._events, event]));
  }

  /// Merges events from another device. Duplicates by id are dropped.
  Wallet merge(Iterable<WalletEvent> other) =>
      Wallet.fromEvents([..._events, ...other]);
}
