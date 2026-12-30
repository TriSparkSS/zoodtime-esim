import 'package:esim_compatibility/esim_compatibility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether this phone has eSIM hardware. Null means it could not be checked.
///
/// The provider is never disposed, so the check runs once per app launch.
///
/// Limits: `true` does not guarantee that a given profile can be installed, and
/// carrier lock can't be detected. iPhones are matched by model, so mainland
/// China models may be wrong. Emulators and simulators report `false`.
final esimSupportProvider = FutureProvider<bool?>((ref) async {
  final isPhone = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!isPhone) return null;
  try {
    return await EsimCompatibility.isEsimCompatible()
        .timeout(const Duration(seconds: 5));
  } catch (_) {
    return null;
  }
});
