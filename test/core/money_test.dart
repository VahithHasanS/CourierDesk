import 'package:courierdesk/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.tryParseToPaise', () {
    test('parses whole rupees', () {
      expect(Money.tryParseToPaise('10'), 1000);
      expect(Money.tryParseToPaise('₹10'), 1000);
    });

    test('parses paise and Indian grouping', () {
      expect(Money.tryParseToPaise('1,234.50'), 123450);
      expect(Money.tryParseToPaise(' 99.9 '), 9990);
      expect(Money.tryParseToPaise('0.05'), 5);
    });

    test('accepts empty input as zero so optional fields stay optional', () {
      expect(Money.tryParseToPaise(''), 0);
      expect(Money.tryParseToPaise('   '), 0);
    });

    test('rejects negatives, over-precision and junk', () {
      expect(Money.tryParseToPaise('-1'), isNull);
      expect(Money.tryParseToPaise('1.234'), isNull);
      expect(Money.tryParseToPaise('abc'), isNull);
      expect(Money.tryParseToPaise('1.2.3'), isNull);
    });
  });

  group('Money formatting', () {
    test('renders whole rupees with the Indian symbol', () {
      final value = Money.format(123400);
      expect(value, contains('₹'));
      expect(value, contains('1,234'));
    });

    test('renders paise when asked', () {
      expect(Money.format(123456, decimals: true), contains('1,234.56'));
    });

    test('signed deltas carry an explicit sign', () {
      expect(Money.formatSigned(5000), startsWith('+'));
      expect(Money.formatSigned(-5000), startsWith('−'));
      expect(Money.formatSigned(0), isNot(startsWith('+')));
    });
  });

  group('Commission maths', () {
    test('percent converts to basis points without floats at the boundary', () {
      expect(Money.percentToBasisPoints(20), 2000);
      expect(Money.percentToBasisPoints(7.5), 750);
      expect(Money.percentToBasisPoints(0.25), 25);
      expect(Money.basisPointsToPercent(2000), 20);
    });

    test('commission is a percentage of actual, rounded to paise', () {
      expect(Money.commissionPaise(10000, 2000), 2000);
      expect(Money.commissionPaise(123456, 1750), 21605);
      expect(Money.commissionPaise(0, 2000), 0);
      expect(Money.commissionPaise(10000, 0), 0);
    });
  });

  group('Amount in words (Indian numbering)', () {
    test('whole rupees', () {
      expect(Money.amountInWords(0), 'Rupees Zero Only');
      expect(Money.amountInWords(100), 'Rupees One Only');
      expect(
        Money.amountInWords(185000),
        'Rupees One Thousand Eight Hundred Fifty Only',
      );
      expect(Money.amountInWords(10000000), 'Rupees One Lakh Only');
      expect(
        Money.amountInWords(12345678900),
        'Rupees Twelve Crore Thirty Four Lakh Fifty Six Thousand '
        'Seven Hundred Eighty Nine Only',
      );
    });

    test('paise remainder is spelled before Only', () {
      expect(
        Money.amountInWords(185050),
        'Rupees One Thousand Eight Hundred Fifty and Fifty Paise Only',
      );
      expect(Money.amountInWords(99), 'Rupees Zero and Ninety Nine Paise Only');
    });
  });
}
