/// Parses the GSMA LPA activation string used by native eSIM install.
///
/// Expected form: `LPA:1$smdp.address$matchingId`
///
/// ResellPortal field names are not fully confirmed. We read the common
/// candidates from the `esim` / `order` objects, then fall back to composing
/// SM-DP+ + matching ID.
String? parseLpaActivation(Map<String, dynamic> esim, Map<String, dynamic> order) {
  const keys = [
    'activation_code',
    'activationCode',
    'lpa',
    'lpa_code',
    'lpa_string',
    'lpaString',
    'encoded_activation_code',
    'activation_string',
  ];
  for (final key in keys) {
    final parsed = normalizeLpa('${esim[key] ?? order[key] ?? ''}');
    if (parsed != null) return parsed;
  }

  final address = '${esim['smdp_address'] ?? esim['smdp'] ?? esim['smdp_plus'] ?? order['smdp_address'] ?? ''}'
      .trim();
  final matchingId =
      '${esim['matching_id'] ?? esim['matchingId'] ?? order['matching_id'] ?? ''}'
          .trim();
  if (address.isNotEmpty && matchingId.isNotEmpty) {
    return 'LPA:1\$$address\$$matchingId';
  }

  return normalizeLpa('${esim['activation_url'] ?? order['activation_url'] ?? ''}');
}

String? normalizeLpa(String raw) {
  var value = raw.trim();
  if (value.isEmpty || value == 'null') return null;
  if (value.contains('%')) {
    value = Uri.decodeComponent(value);
  }
  final uri = Uri.tryParse(value);
  final carddata = uri?.queryParameters['carddata'];
  if (carddata != null && carddata.isNotEmpty) {
    value = carddata;
  }
  final match = RegExp(
    r'LPA:1\$[^\s$]+\$[^\s$]+',
    caseSensitive: false,
  ).firstMatch(value);
  if (match != null) return match.group(0);
  if (value.toUpperCase().startsWith('LPA:1\$')) return value;
  return null;
}

String appleEsimSetupUrl(String lpa) {
  return Uri.https(
    'esimsetup.apple.com',
    '/esim_qrcode_provisioning',
    {'carddata': lpa},
  ).toString();
}
