import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'auth_controller.dart';
import 'mock_profile.dart';

class WalletState {
  const WalletState({
    this.balance = 0,
    this.currency = 'USD',
    this.transactions = const [],
    this.loading = false,
  });

  final double balance;
  final String currency;
  final List<WalletTransaction> transactions;
  final bool loading;

  WalletState copyWith({
    double? balance,
    String? currency,
    List<WalletTransaction>? transactions,
    bool? loading,
  }) {
    return WalletState(
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      transactions: transactions ?? this.transactions,
      loading: loading ?? this.loading,
    );
  }
}

class WalletController extends StateNotifier<WalletState> {
  WalletController(this._ref)
      : super(WalletState(
          balance: mockUser.cashbackBalance,
          transactions: [...mockWalletTransactions],
        ));

  final Ref _ref;

  Future<void> refresh() async {
    final auth = _ref.read(authStateProvider);
    if (!auth.hasToken) {
      state = WalletState(
        balance: auth.user.cashbackBalance,
        transactions: state.transactions.isEmpty
            ? [...mockWalletTransactions]
            : state.transactions,
      );
      return;
    }

    state = state.copyWith(loading: true);
    try {
      final snapshot = await _ref.read(apiClientProvider).wallet();
      state = WalletState(
        balance: snapshot.balance,
        currency: snapshot.currency,
        transactions: snapshot.transactions,
      );
      _ref.read(authStateProvider.notifier).syncBalance(snapshot.balance);
    } finally {
      state = state.copyWith(loading: false);
    }
  }

  Future<void> update({
    required String direction,
    required double amount,
    String? localTitle,
  }) async {
    if (amount <= 0) return;
    final auth = _ref.read(authStateProvider);
    if (!auth.hasToken) {
      _applyLocal(direction: direction, amount: amount, title: localTitle);
      return;
    }

    state = state.copyWith(loading: true);
    try {
      final snapshot = await _ref.read(apiClientProvider).updateWallet(
            direction: direction,
            amount: amount,
          );
      _ref.read(authStateProvider.notifier).syncBalance(snapshot.balance);
      try {
        final latest = await _ref.read(apiClientProvider).wallet();
        state = WalletState(
          balance: latest.balance,
          currency: latest.currency,
          transactions: latest.transactions,
        );
        _ref.read(authStateProvider.notifier).syncBalance(latest.balance);
      } catch (_) {
        final next = [
          ...snapshot.transactions,
          ...state.transactions.where(
            (tx) => snapshot.transactions.every((fresh) => fresh.id != tx.id),
          ),
        ];
        state = WalletState(
          balance: snapshot.balance,
          currency: snapshot.currency,
          transactions: next,
        );
      }
    } finally {
      if (state.loading) {
        state = state.copyWith(loading: false);
      }
    }
  }

  void _applyLocal({
    required String direction,
    required double amount,
    String? title,
  }) {
    final isCredit = direction != 'debit';
    final nextBalance = isCredit
        ? state.balance + amount
        : (state.balance - amount).clamp(0, double.infinity).toDouble();
    state = state.copyWith(
      balance: nextBalance,
      transactions: [
        WalletTransaction(
          id: 'w-local-${DateTime.now().millisecondsSinceEpoch}',
          title: title ?? (isCredit ? 'Wallet credit' : 'Wallet debit'),
          amount: amount,
          timestamp: DateTime.now(),
          isCredit: isCredit,
        ),
        ...state.transactions,
      ],
    );
    _ref.read(authStateProvider.notifier).syncBalance(nextBalance);
  }

  void addLocal(WalletTransaction tx, double nextBalance) {
    state = state.copyWith(
      balance: nextBalance,
      transactions: [tx, ...state.transactions],
    );
    _ref.read(authStateProvider.notifier).syncBalance(nextBalance);
  }

  void reset() {
    state = WalletState(
      balance: mockUser.cashbackBalance,
      transactions: [...mockWalletTransactions],
    );
  }
}

final walletStateProvider =
    StateNotifierProvider<WalletController, WalletState>((ref) {
  return WalletController(ref);
});
