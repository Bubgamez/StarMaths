import 'package:economy/economy.dart';
import 'package:test/test.dart';

WalletEvent ev(
  String id,
  int amount, [
  Currency currency = Currency.yellowStar,
]) => WalletEvent(
  id: id,
  currency: currency,
  amount: amount,
  source: 'test',
  createdAt: DateTime.utc(2027, 1, 4),
);

void main() {
  test('balance is the sum of events per currency', () {
    final w = Wallet.empty
        .apply(ev('a', 3))
        .apply(ev('b', 2))
        .apply(ev('c', 1, Currency.redStar));
    expect(w.yellowStars, 5);
    expect(w.redStars, 1);
  });

  test('re-applying an event id changes nothing', () {
    final w = Wallet.empty.apply(ev('a', 3)).apply(ev('a', 3));
    expect(w.yellowStars, 3);
  });

  test('spending more than the balance throws', () {
    final w = Wallet.empty.apply(ev('a', 3));
    expect(
      () => w.apply(ev('b', -4)),
      throwsA(isA<InsufficientFundsException>()),
    );
    expect(w.apply(ev('b', -3)).yellowStars, 0);
  });

  test('merging two devices does not double count', () {
    final shared = ev('shared', 3);
    final phone = Wallet.empty.apply(shared).apply(ev('phone', 2));
    final tablet = Wallet.empty.apply(shared).apply(ev('tablet', 1));
    final merged = phone.merge(tablet.events);
    expect(merged.yellowStars, 6);
    expect(merged.events.length, 3);
  });
}
