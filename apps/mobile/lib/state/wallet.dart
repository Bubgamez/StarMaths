import 'package:economy/economy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The wallet, in memory for now; Drift persistence comes in sprint 3.
class WalletController extends Notifier<Wallet> {
  int _next = 0;

  @override
  Wallet build() => Wallet.empty;

  void earn(int amount, String source) {
    if (amount <= 0) return;
    state = state.apply(
      WalletEvent(
        id: 'local-${DateTime.now().microsecondsSinceEpoch}-${_next++}',
        currency: Currency.yellowStar,
        amount: amount,
        source: source,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }
}

final walletProvider = NotifierProvider<WalletController, Wallet>(
  WalletController.new,
);
