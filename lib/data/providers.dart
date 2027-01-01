import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../models/country.dart';
import '../models/phone_models.dart';
import '../models/user_profile.dart';
import 'auth_controller.dart';
import 'banners_controller.dart';
import 'countries_controller.dart';
import 'country_catalog.dart';
import 'mock_countries.dart';
import 'mock_phone.dart';
import 'mock_plans.dart';
import 'mock_profile.dart';
import 'notifications_controller.dart';
import 'orders_controller.dart';
import 'wallet_controller.dart';

export 'api_mappers.dart' show generateReferralCode;
export 'auth_controller.dart';
export 'banners_controller.dart';
export 'countries_controller.dart';
export 'notifications_controller.dart';
export 'orders_controller.dart';
export 'wallet_controller.dart';

/// Theme mode — toggled from Profile.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

/// Home destination filter: Local / Regional / Global.
final homeScopeFilterProvider =
    StateProvider<PlanScope>((ref) => PlanScope.local);

final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(authStateProvider).isAuthenticated,
);

final userProvider = Provider<UserProfile>(
  (ref) => ref.watch(authStateProvider).user,
);

/// Loads wallet + countries after a real login and clears them on logout.
final sessionBootstrapProvider = Provider<void>((ref) {
  void loadRemote() {
    ref.read(walletStateProvider.notifier).refresh();
    ref.read(remoteCountriesProvider.notifier).refresh();
    ref.read(ordersControllerProvider.notifier).refresh();
    ref.read(notificationsStateProvider.notifier).refresh();
    ref.read(remoteBannersProvider.notifier).refresh();
  }

  ref.listen<AuthState>(authStateProvider, (prev, next) {
    final loggedIn = next.hasToken && !next.isGuest;
    final wasLoggedIn = prev?.hasToken == true && prev?.isGuest == false;
    if (loggedIn && !wasLoggedIn) loadRemote();
    if (prev?.isAuthenticated == true && !next.isAuthenticated) {
      ref.read(walletStateProvider.notifier).reset();
      ref.read(remoteCountriesProvider.notifier).reset();
      ref.read(ordersControllerProvider.notifier).reset();
      ref.read(notificationsStateProvider.notifier).reset();
      ref.read(remoteBannersProvider.notifier).reset();
    }
  });

  // The server answers in the app language.
  ref.listen(localeProvider, (prev, next) {
    if (ref.read(authStateProvider).hasToken) loadRemote();
  });

  if (ref.read(authStateProvider).hasToken) loadRemote();
});

/// Orders countries by the name shown in the app language.
int Function(Country, Country) _byShownName(AppLanguage language) {
  final l10n = AppLocalizations(language);
  String key(Country c) =>
      _withoutAccent(c.displayName(l10n.countryName(c.id)));
  return (a, b) => key(a).compareTo(key(b));
}

/// Keeps names such as "Österreich" and "Égypte" from sorting after Z.
String _withoutAccent(String name) {
  const plain = {'Ä': 'A', 'Á': 'A', 'É': 'E', 'Î': 'I', 'Ö': 'O', 'Ü': 'U'};
  final first = name.isEmpty ? '' : name[0];
  final base = plain[first];
  return base == null ? name : base + name.substring(1);
}

final countriesProvider = Provider<List<Country>>((ref) {
  final remote = ref.watch(remoteCountriesProvider);
  final regional = mockCountries.where((c) => c.isRegional || c.isGlobal);
  final byName = _byShownName(ref.watch(localeProvider));
  return [
    ...mergeCatalogCountries(remote)..sort(byName),
    ...regional,
  ];
});

final popularCountriesProvider = Provider<List<Country>>((ref) {
  return ref
      .watch(countriesProvider)
      .where((c) => !c.isRegional && !c.isGlobal)
      .toList();
});

final filteredHomeCountriesProvider = Provider<List<Country>>((ref) {
  final scope = ref.watch(homeScopeFilterProvider);
  final byName = _byShownName(ref.watch(localeProvider));
  final list = [...ref.watch(countriesProvider)];
  switch (scope) {
    case PlanScope.local:
      return list.where((c) => !c.isRegional && !c.isGlobal).toList()
        ..sort(byName);
    case PlanScope.regional:
      return list.where((c) => c.isRegional).toList()
        ..sort(byName);
    case PlanScope.global:
      return list.where((c) => c.isGlobal).toList()
        ..sort(byName);
  }
});

final regionalBundlesProvider = Provider((ref) => mockRegionalBundles);
final promoBannersProvider = Provider<List<PromoBanner>>((ref) {
  final remote = ref.watch(remoteBannersProvider);
  return remote.isNotEmpty ? remote : mockPromoBanners;
});

final packagesProvider =
    FutureProvider.family<List<DataPlan>, String>((ref, countryId) async {
  // Package names come from the server in the app language.
  ref.watch(localeProvider);
  final auth = ref.watch(authStateProvider);
  if (!auth.hasToken) return plansForCountry(countryId);
  try {
    return await ref.read(apiClientProvider).packages(countryId);
  } catch (_) {
    return plansForCountry(countryId);
  }
});

final plansProvider = Provider.family<List<DataPlan>, String>((ref, countryId) {
  return ref.watch(packagesProvider(countryId)).valueOrNull ??
      plansForCountry(countryId);
});

final ownedEsimsProvider = ordersControllerProvider;

final voipNumberProvider = StateProvider<VoipNumber?>((ref) => null);

final callLogProvider = Provider((ref) => mockCallLog);
final smsThreadsProvider = Provider((ref) => mockSmsThreads);
final contactsProvider = Provider((ref) => mockContacts);
final availableNumbersProvider = Provider((ref) => mockAvailableNumbers);

final walletTransactionsProvider = Provider<List<WalletTransaction>>(
  (ref) => ref.watch(walletStateProvider).transactions,
);

final referralsProvider =
    StateNotifierProvider<ReferralsNotifier, List<ReferralRecord>>((ref) {
  return ReferralsNotifier([...mockReferrals]);
});

class ReferralsNotifier extends StateNotifier<List<ReferralRecord>> {
  ReferralsNotifier(super.state);

  void add(ReferralRecord record) => state = [record, ...state];

  double get earned =>
      state.fold<double>(0, (sum, r) => sum + r.amount);
}

const referralReward = 1.0;

final referralPayoutsProvider =
    StateProvider<Map<String, double>>((ref) => {});

/// A friend signed up with [rawCode]. The owner of that code earns $1.
void recordReferralSignup(WidgetRef ref, String rawCode, String newUserName) {
  final code = rawCode.trim().toUpperCase();
  if (code.length < 4) return;

  ref.read(referralsProvider.notifier).add(
        ReferralRecord(
          id: 'r-${DateTime.now().millisecondsSinceEpoch}',
          friendName: newUserName,
          timestamp: DateTime.now(),
        ),
      );

  final map = Map<String, double>.from(ref.read(referralPayoutsProvider));
  map[code] = (map[code] ?? 0) + referralReward;
  ref.read(referralPayoutsProvider.notifier).state = map;
}

/// Adds pending $1 referral payouts to the signed-in user's wallet.
void claimReferralPayouts(WidgetRef ref) {
  final user = ref.read(userProvider);
  final key = user.referralCode.toUpperCase();
  final map = Map<String, double>.from(ref.read(referralPayoutsProvider));
  final due = map[key] ?? 0;
  if (due <= 0) return;

  map[key] = 0;
  ref.read(referralPayoutsProvider.notifier).state = map;
  ref.read(walletStateProvider.notifier).update(
        direction: 'credit',
        amount: due,
        localTitle: 'Referral bonus',
      ).ignore();
}

Future<void> refreshHomeData(WidgetRef ref) async {
  ref.read(homeLoadingProvider.notifier).state = true;
  try {
    if (ref.read(authStateProvider).hasToken) {
      await Future.wait([
        ref.read(authStateProvider.notifier).refreshProfile(),
        ref.read(walletStateProvider.notifier).refresh(),
        ref.read(remoteCountriesProvider.notifier).refresh(),
        ref.read(ordersControllerProvider.notifier).refresh(),
        ref.read(remoteBannersProvider.notifier).refresh(),
      ]);
    }
  } finally {
    ref.read(homeLoadingProvider.notifier).state = false;
  }
}
final paymentMethodsProvider = Provider((ref) => mockPaymentMethods);
final supportMessagesProvider =
    StateProvider<List<SupportMessage>>((ref) => [...mockSupportMessages]);
/// Simulated loading flag for shimmer demos.
final homeLoadingProvider = StateProvider<bool>((ref) => false);
final esimsLoadingProvider = StateProvider<bool>((ref) => false);

/// Checkout selection held during purchase flow.
class CheckoutSelection {
  const CheckoutSelection({
    required this.country,
    required this.plan,
    this.promoCode,
    this.discount = 0,
    this.cashbackApplied = 0,
  });

  final Country country;
  final DataPlan plan;
  final String? promoCode;
  final double discount;
  final double cashbackApplied;

  double get subtotal => plan.price;
  double get total =>
      (subtotal - discount - cashbackApplied).clamp(0, double.infinity);

  CheckoutSelection copyWith({
    String? promoCode,
    double? discount,
    double? cashbackApplied,
  }) {
    return CheckoutSelection(
      country: country,
      plan: plan,
      promoCode: promoCode ?? this.promoCode,
      discount: discount ?? this.discount,
      cashbackApplied: cashbackApplied ?? this.cashbackApplied,
    );
  }
}

final checkoutSelectionProvider = StateProvider<CheckoutSelection?>((ref) => null);

final selectedPaymentMethodIdProvider = StateProvider<String>((ref) => 'pm1');

/// Call forwarding / caller ID settings.
final callForwardingEnabledProvider = StateProvider<bool>((ref) => false);
final callForwardingNumberProvider = StateProvider<String>((ref) => '');
final showPrivateCallerIdProvider = StateProvider<bool>((ref) => false);
