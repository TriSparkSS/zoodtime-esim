import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'auth_controller.dart';

class RemoteBannersNotifier extends StateNotifier<List<PromoBanner>> {
  RemoteBannersNotifier(this._ref) : super(const []);

  final Ref _ref;

  Future<void> refresh() async {
    if (!_ref.read(authStateProvider).hasToken) {
      state = const [];
      return;
    }
    try {
      state = await _ref.read(apiClientProvider).banners();
    } catch (_) {}
  }

  void reset() => state = const [];
}

final remoteBannersProvider =
    StateNotifierProvider<RemoteBannersNotifier, List<PromoBanner>>((ref) {
  return RemoteBannersNotifier(ref);
});
