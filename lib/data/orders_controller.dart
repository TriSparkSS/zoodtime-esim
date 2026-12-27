import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/owned_esim.dart';
import 'auth_controller.dart';

class OrdersController extends StateNotifier<List<OwnedEsim>> {
  OrdersController(this._ref) : super(const []);

  final Ref _ref;

  Future<void> refresh() async {
    final auth = _ref.read(authStateProvider);
    if (!auth.hasToken) {
      state = const [];
      return;
    }
    try {
      state = await _ref.read(apiClientProvider).orders();
    } catch (_) {
      // Keep the last list so My eSIMs does not flash empty.
    }
  }

  void add(OwnedEsim esim) => state = [esim, ...state];

  void toggleAutoRenew(String id) {
    state = [
      for (final e in state)
        if (e.id == id) e.copyWith(autoRenew: !e.autoRenew) else e,
    ];
  }

  void topUp(String id, double gb) {
    state = [
      for (final e in state)
        if (e.id == id)
          e.copyWith(
            dataTotalGb: e.dataTotalGb + gb,
            status: EsimStatus.active,
          )
        else
          e,
    ];
  }

  void markActive(String id) {
    state = [
      for (final e in state)
        if (e.id == id) e.copyWith(status: EsimStatus.active) else e,
    ];
  }

  void reset() => state = const [];
}

final ordersControllerProvider =
    StateNotifierProvider<OrdersController, List<OwnedEsim>>((ref) {
  return OrdersController(ref);
});
