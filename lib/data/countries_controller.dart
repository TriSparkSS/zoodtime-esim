import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/country.dart';
import 'auth_controller.dart';

class CountriesController extends StateNotifier<List<Country>> {
  CountriesController(this._ref) : super(const []);

  final Ref _ref;

  Future<void> refresh() async {
    final auth = _ref.read(authStateProvider);
    if (!auth.hasToken) {
      state = const [];
      return;
    }
    try {
      state = await _ref.read(apiClientProvider).countries();
    } catch (_) {
      // Keep last successful list so the home grid does not flicker.
    }
  }

  void reset() => state = const [];
}

final remoteCountriesProvider =
    StateNotifierProvider<CountriesController, List<Country>>((ref) {
  return CountriesController(ref);
});
