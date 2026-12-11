import 'package:intl/intl.dart';

/// Money helpers. All amounts are stored as integer paise.
abstract final class Money {
  static const int paisePerRupee = 100;

  static final NumberFormat _whole = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final NumberFormat _decimal = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: '₹',
  );

  /// Formats paise for display. Whole rupees by default.
  static String format(
    int paise, {
    bool decimals = false,
    bool compact = false,
  }) {
    if (compact) return _compact.format(paise / paisePerRupee);
    return (decimals ? _decimal : _whole).format(paise / paisePerRupee);
  }

  /// Formats a signed delta with an explicit plus or minus.
  static String formatSigned(int paise) {
    final sign = paise > 0 ? '+' : (paise < 0 ? '−' : '');
    return '$sign${format(paise.abs())}';
  }

  /// Parses Indian-style rupee input into paise without floating point.
  static int? tryParseToPaise(String input) {
    final cleaned = input
        .replaceAll(',', '')
        .replaceAll('₹', '')
        .replaceAll(' ', '')
        .trim();
    if (cleaned.isEmpty) return 0;
    if (cleaned.startsWith('-')) return null;
    final parts = cleaned.split('.');
    if (parts.length > 2) return null;
    final rupeesText = parts.first.isEmpty ? '0' : parts.first;
    final rupees = int.tryParse(rupeesText);
    if (rupees == null || rupees < 0) return null;
    var paise = 0;
    if (parts.length == 2) {
      final fraction = parts[1];
      if (fraction.length > 2) return null;
      paise = int.tryParse(fraction.padRight(2, '0')) ?? 0;
    }
    return rupees * paisePerRupee + paise;
  }

  /// Converts a percentage to basis points. 20% -> 2000.
  static int percentToBasisPoints(double percent) => (percent * 100).round();

  static double basisPointsToPercent(int basisPoints) => basisPoints / 100;

  static int commissionPaise(int actualPaise, int rateBasisPoints) {
    if (actualPaise <= 0 || rateBasisPoints <= 0) return 0;
    return (actualPaise * rateBasisPoints / 10000).round();
  }
}
