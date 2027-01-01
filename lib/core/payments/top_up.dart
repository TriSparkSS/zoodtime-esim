enum TopUpStatus { pending, paid, cancelled }

/// A wallet top-up paid on Paysera's page.
///
/// The server creates it and adds the money to the wallet after Paysera
/// confirms the payment. The app only shows the status.
class TopUp {
  const TopUp({required this.id, required this.status, this.paymentUrl});

  factory TopUp.fromApi(Map<String, dynamic> json) {
    final url = Uri.tryParse(json['payment_url'] as String? ?? '');
    return TopUp(
      id: '${json['id']}',
      status: switch (json['status']) {
        'paid' => TopUpStatus.paid,
        'cancelled' => TopUpStatus.cancelled,
        _ => TopUpStatus.pending,
      },
      paymentUrl: url != null && url.isScheme('https') ? url : null,
    );
  }

  final String id;
  final TopUpStatus status;

  /// Paysera page where the user picks a payment method and pays.
  final Uri? paymentUrl;
}
