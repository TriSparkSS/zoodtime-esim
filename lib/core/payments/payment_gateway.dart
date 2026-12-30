import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PaymentResult { paid, cancelled, unavailable }

/// Takes money from the user. Return [PaymentResult.paid] only after the
/// payment provider has confirmed the charge: the wallet is credited next.
abstract class PaymentGateway {
  /// True when no real money is charged.
  bool get isTest;

  Future<PaymentResult> pay(double amount);
}

/// Debug builds only: approves every payment so the flow can be tested.
class TestPaymentGateway implements PaymentGateway {
  const TestPaymentGateway();

  @override
  bool get isTest => true;

  @override
  Future<PaymentResult> pay(double amount) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return PaymentResult.paid;
  }
}

/// Release builds until a real provider is connected: nothing is charged and
/// nothing is credited.
class UnavailablePaymentGateway implements PaymentGateway {
  const UnavailablePaymentGateway();

  @override
  bool get isTest => false;

  @override
  Future<PaymentResult> pay(double amount) async => PaymentResult.unavailable;
}

/// Connect the real payment provider here.
final paymentGatewayProvider = Provider<PaymentGateway>((ref) {
  return kDebugMode
      ? const TestPaymentGateway()
      : const UnavailablePaymentGateway();
});
