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

  /// Indian-system words for an amount in paise, for printed bills.
  /// e.g. 185000 -> "Rupees One Thousand Eight Hundred Fifty Only";
  /// 185050 adds "and Fifty Paise" before "Only".
  static String amountInWords(int paise) {
    if (paise == 0) return 'Rupees Zero Only';
    final sign = paise < 0 ? 'Minus ' : '';
    final absolute = paise.abs();
    final rupees = absolute ~/ paisePerRupee;
    final remainder = absolute % paisePerRupee;
    final buffer = StringBuffer('${sign}Rupees ${_indianWords(rupees)}');
    if (remainder > 0) buffer.write(' and ${_indianWords(remainder)} Paise');
    buffer.write(' Only');
    return buffer.toString();
  }

  static String _indianWords(int number) {
    const ones = [
      'Zero',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen',
    ];
    const tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety',
    ];
    String below100(int n) => n < 20
        ? ones[n]
        : '${tens[n ~/ 10]}${n % 10 == 0 ? '' : ' ${ones[n % 10]}'}';
    String below1000(int n) {
      if (n < 100) return below100(n);
      return '${ones[n ~/ 100]} Hundred${n % 100 == 0 ? '' : ' ${below100(n % 100)}'}';
    }

    if (number == 0) return 'Zero';
    final parts = <String>[];
    final crore = number ~/ 10000000;
    final lakh = (number % 10000000) ~/ 100000;
    final thousand = (number % 100000) ~/ 1000;
    final rest = number % 1000;
    if (crore > 0) parts.add('${below1000(crore)} Crore');
    if (lakh > 0) parts.add('${below100(lakh)} Lakh');
    if (thousand > 0) parts.add('${below100(thousand)} Thousand');
    if (rest > 0) parts.add(below1000(rest));
    return parts.join(' ');
  }

  /// Converts a percentage to basis points. 20% -> 2000.
  static int percentToBasisPoints(double percent) => (percent * 100).round();

  static double basisPointsToPercent(int basisPoints) => basisPoints / 100;

  static int commissionPaise(int actualPaise, int rateBasisPoints) {
    if (actualPaise <= 0 || rateBasisPoints <= 0) return 0;
    return (actualPaise * rateBasisPoints / 10000).round();
  }
}
