import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'auth_controller.dart';

class NotificationsState {
  const NotificationsState({
    this.items = const [],
    this.loading = false,
  });

  final List<AppNotification> items;
  final bool loading;

  NotificationsState copyWith({
    List<AppNotification>? items,
    bool? loading,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      loading: loading ?? this.loading,
    );
  }
}

class NotificationsController extends StateNotifier<NotificationsState> {
  NotificationsController(this._ref) : super(const NotificationsState());

  final Ref _ref;

  Future<void> refresh({bool markRead = false}) async {
    if (!_ref.read(authStateProvider).hasToken) {
      state = const NotificationsState();
      return;
    }
    state = state.copyWith(loading: true);
    try {
      final api = _ref.read(apiClientProvider);
      if (markRead) await api.markNotificationsRead();
      state = NotificationsState(items: await api.notifications());
    } catch (_) {
      state = state.copyWith(loading: false);
    }
  }

  void reset() => state = const NotificationsState();
}

final notificationsStateProvider =
    StateNotifierProvider<NotificationsController, NotificationsState>((ref) {
  return NotificationsController(ref);
});
