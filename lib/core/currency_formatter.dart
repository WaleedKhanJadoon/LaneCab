import 'package:intl/intl.dart';

import 'currency_country_iso_map.dart';

class CurrencyFormatter {
  static String normalizeCountryCode(String? countryCode) {
    final code = (countryCode ?? 'GB').trim().toUpperCase();
    if (code.length == 2) return code;
    return 'GB';
  }

  /// Overrides for pseudo-regions and known upstream data quirks.
  static const Map<String, String> _currencyOverrides = {
    'EU': 'EUR',
    // datasets/country-codes may lag; Bulgaria still uses BGN.
    'BG': 'BGN',
  };

  static String currencyCodeForCountry(String? countryCode) {
    final cc = normalizeCountryCode(countryCode);
    return _currencyOverrides[cc] ?? kIsoCountryToCurrency[cc] ?? 'USD';
  }

  static String formatByCountry(double value, {required String? countryCode}) {
    final cc = normalizeCountryCode(countryCode);
    final name = currencyCodeForCountry(countryCode);

    try {
      return NumberFormat.simpleCurrency(name: name).format(value);
    } catch (_) {
      try {
        return NumberFormat.simpleCurrency(locale: 'en_$cc').format(value);
      } catch (_) {
        return NumberFormat.simpleCurrency(name: 'USD').format(value);
      }
    }
  }

  static String currencySymbolForCountry(String? countryCode) {
    final name = currencyCodeForCountry(countryCode);
    try {
      return NumberFormat.simpleCurrency(name: name).currencySymbol;
    } catch (_) {
      try {
        final cc = normalizeCountryCode(countryCode);
        return NumberFormat.simpleCurrency(locale: 'en_$cc').currencySymbol;
      } catch (_) {
        return NumberFormat.simpleCurrency(name: 'USD').currencySymbol;
      }
    }
  }
}
