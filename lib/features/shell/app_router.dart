import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/plan_filters.dart';
import '../../data/providers.dart';
import '../auth/auth_screen.dart';
import '../auth/otp_screen.dart';
import '../auth/session_splash.dart';
import '../checkout/checkout_screen.dart';
import '../checkout/payment_success_screen.dart';
import '../esim/esim_detail_screen.dart';
import '../esim/esim_install_screen.dart';
import '../esim/my_esims_screen.dart';
import '../home/country_detail_screen.dart';
import '../home/country_search_screen.dart';
import '../home/home_screen.dart';
import '../home/package_detail_screen.dart';
import '../phone/call_settings_screen.dart';
import '../phone/dial_pad_screen.dart';
import '../phone/number_picker_screen.dart';
import '../phone/phone_screen.dart';
import '../phone/sms_thread_screen.dart';
import '../profile/account_info_screen.dart';
import '../profile/instructions_screen.dart';
import '../profile/invite_friends_screen.dart';
import '../profile/profile_screen.dart';
import '../profile/supported_devices_screen.dart';
import '../profile/top_up_payment_screen.dart';
import '../profile/wallet_history_screen.dart';
import '../profile/wallet_screen.dart';
import '../support/support_screen.dart';
import 'main_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/splash',
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);
      final loc = state.matchedLocation;
      final isAuth = loc.startsWith('/auth');
      final isSplash = loc == '/splash';

      if (!auth.isReady || !ref.read(splashDoneProvider)) {
        return isSplash ? null : '/splash';
      }
      if (!auth.isAuthenticated && !isAuth) return '/auth';
      if (auth.isAuthenticated && (isAuth || isSplash)) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SessionSplash(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
        routes: [
          GoRoute(
            path: 'otp',
            builder: (context, state) {
              final extra = state.extra;
              var email = '';
              var referralCode = '';
              if (extra is String) {
                email = extra;
              } else if (extra is Map) {
                email = extra['email'] as String? ?? '';
                referralCode = extra['referralCode'] as String? ?? '';
              }
              return OtpScreen(email: email, referralCode: referralCode);
            },
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => const CountrySearchScreen(),
                  ),
                  GoRoute(
                    path: 'country/:id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return CountryDetailScreen(
                        countryId: id,
                        packageScope: planScopeFromQuery(
                          state.uri.queryParameters['scope'],
                        ),
                        regionId: state.uri.queryParameters['region'],
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'package/:packageCode',
                        builder: (context, state) {
                          return PackageDetailScreen(
                            countryId: state.pathParameters['id']!,
                            packageCode: state.pathParameters['packageCode']!,
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/esims',
                builder: (context, state) => const MyEsimsScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return EsimDetailScreen(esimId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
        routes: [
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'account',
            builder: (context, state) => const AccountInfoScreen(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'wallet',
            builder: (context, state) => const WalletScreen(),
            routes: [
              GoRoute(
                parentNavigatorKey: _rootKey,
                path: 'history',
                builder: (context, state) =>
                    const WalletHistoryScreen(),
              ),
              GoRoute(
                parentNavigatorKey: _rootKey,
                path: 'invite',
                builder: (context, state) =>
                    const InviteFriendsScreen(),
              ),
              GoRoute(
                parentNavigatorKey: _rootKey,
                path: 'pay',
                builder: (context, state) => TopUpPaymentScreen(
                  amount: double.tryParse(
                        state.uri.queryParameters['amount'] ?? '',
                      ) ??
                      0,
                ),
              ),
            ],
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'devices',
            builder: (context, state) =>
                const SupportedDevicesScreen(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'instructions',
            builder: (context, state) => const InstructionsScreen(),
          ),
          GoRoute(
            parentNavigatorKey: _rootKey,
            path: 'support',
            builder: (context, state) => const SupportScreen(),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/phone',
        builder: (context, state) => const PhoneScreen(),
        routes: [
          GoRoute(
            path: 'numbers',
            builder: (context, state) => const NumberPickerScreen(),
          ),
          GoRoute(
            path: 'dial',
            builder: (context, state) => const DialPadScreen(),
          ),
          GoRoute(
            path: 'sms/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return SmsThreadScreen(threadId: id);
            },
          ),
          GoRoute(
            path: 'settings',
            builder: (context, state) => const CallSettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/payment-success',
        builder: (context, state) => const PaymentSuccessScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/install/:esimId',
        builder: (context, state) {
          final id = state.pathParameters['esimId']!;
          return EsimInstallScreen(esimId: id);
        },
      ),
    ],
  );
});

/// Bridges Riverpod state changes into GoRouter refresh.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen(authStateProvider, (prev, next) {
      if (prev?.isReady != next.isReady ||
          prev?.isAuthenticated != next.isAuthenticated) {
        notifyListeners();
      }
    });
    ref.listen(splashDoneProvider, (_, _) => notifyListeners());
  }

  final Ref ref;
}
