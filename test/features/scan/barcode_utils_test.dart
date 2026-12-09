import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/features/scan/barcode_utils.dart';

void main() {
  group('isValidGtin', () {
    test('accepts valid EAN-13, EAN-8, UPC-A and GTIN-14', () {
      expect(isValidGtin('8901058000290'), isTrue); // EAN-13 (India, 890)
      expect(isValidGtin('4006381333931'), isTrue); // EAN-13
      expect(isValidGtin('96385074'), isTrue); // EAN-8
      expect(isValidGtin('036000291452'), isTrue); // UPC-A
      expect(isValidGtin('09506000134352'), isTrue); // GTIN-14
    });

    test('rejects a wrong check digit', () {
      expect(isValidGtin('4006381333932'), isFalse);
    });

    test('rejects letters and wrong lengths', () {
      expect(isValidGtin('40063813339A1'), isFalse);
      expect(isValidGtin('1234567'), isFalse);
      expect(isValidGtin('12345678901'), isFalse);
      expect(isValidGtin(''), isFalse);
    });
  });

  group('extractGtin', () {
    test('returns plain barcodes unchanged, trimming spaces', () {
      expect(extractGtin(' 8901058000290 '), '8901058000290');
      expect(extractGtin('8901 0580 00290'), '8901058000290');
    });

    test('shortens GTIN-14 with a leading 0 to EAN-13', () {
      expect(extractGtin('09506000134352'), '9506000134352');
    });

    test('reads the GTIN from a GS1 Digital Link QR code', () {
      expect(
        extractGtin('https://id.gs1.org/01/09506000134352/10/ABC123'),
        '9506000134352',
      );
      expect(
        extractGtin('https://example.com/01/09506000134352?17=270101'),
        '9506000134352',
      );
    });

    test('returns null for codes that are not products', () {
      expect(extractGtin('https://example.com/menu'), isNull);
      expect(extractGtin('hello'), isNull);
      expect(extractGtin('4006381333932'), isNull);
    });
  });

  group('ScanDebouncer', () {
    test('ignores the same code within 2 seconds', () {
      var now = DateTime(2026, 12, 9, 10);
      final debouncer = ScanDebouncer(clock: () => now);

      expect(debouncer.accept('8901058000290'), isTrue);
      now = now.add(const Duration(milliseconds: 500));
      expect(debouncer.accept('8901058000290'), isFalse);
      now = now.add(const Duration(milliseconds: 1600));
      expect(debouncer.accept('8901058000290'), isTrue);
    });

    test('accepts a different code straight away', () {
      final now = DateTime(2026, 12, 9, 10);
      final debouncer = ScanDebouncer(clock: () => now);

      expect(debouncer.accept('8901058000290'), isTrue);
      expect(debouncer.accept('4006381333931'), isTrue);
    });
  });
}
