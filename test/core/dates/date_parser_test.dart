import 'package:flutter_test/flutter_test.dart';
import 'package:kindim/core/dates/bs_ad.dart';
import 'package:kindim/core/dates/date_parser.dart';
import 'package:kindim/core/db/enums.dart';

void main() {
  DateTime ad(int y, int m, int d) => DateTime.utc(y, m, d);

  test('Devanagari digits are normalised', () {
    expect(normaliseOcrText('२०८२/०५/१० exp'), '2082/05/10 EXP');
  });

  group('AD dates', () {
    test('DD/MM/YYYY with MFD and EXP labels', () {
      final r = parseDates('MFD: 12/03/2026\nEXP: 11/03/2027');
      expect(r.candidates.map((c) => c.label), [
        DateLabel.manufactured,
        DateLabel.expiry,
      ]);
      expect(r.manufactured!.date, ad(2026, 3, 12));
      expect(r.expiry!.date, ad(2027, 3, 11));
      expect(r.expiry!.kind, ExpiryKind.expiry);
      expect(r.expiry!.source, ExpirySource.ocr);
    });

    test('DD-MM-YY and DD.MM.YYYY', () {
      expect(parseDates('EXP 05-08-27').expiry!.date, ad(2027, 8, 5));
      expect(parseDates('USE BY 05.08.2027').expiry!.date, ad(2027, 8, 5));
    });

    test('month first when the second number is above 12', () {
      expect(parseDates('EXP 08/25/2027').expiry!.date, ad(2027, 8, 25));
    });

    test('MM/YYYY expiry means the end of that month', () {
      expect(parseDates('EXP: 02/2027').expiry!.date, ad(2027, 2, 28));
    });

    test('MM/YYYY manufacture means the start of that month', () {
      expect(parseDates('MFG 02/2027').manufactured!.date, ad(2027, 2, 1));
    });

    test('month names', () {
      expect(parseDates('BEST BEFORE JAN 2027').expiry!.date, ad(2027, 1, 31));
      expect(parseDates('EXP 12 JAN 27').expiry!.date, ad(2027, 1, 12));
      expect(parseDates('Exp. 3 Sept 2027').expiry!.date, ad(2027, 9, 3));
      expect(parseDates("EXP JAN'27").expiry!.date, ad(2027, 1, 31));
    });

    test('best before label gives kind bestBefore', () {
      final r = parseDates('Best Before: 01/06/2027');
      expect(r.expiry!.kind, ExpiryKind.bestBefore);
      expect(r.candidates.single.label, DateLabel.bestBefore);
    });

    test('BB and BBE abbreviations', () {
      expect(parseDates('BB 01/06/2027').expiry!.kind, ExpiryKind.bestBefore);
      expect(parseDates('BBE 01/06/2027').expiry!.kind, ExpiryKind.bestBefore);
    });

    test('impossible dates are ignored', () {
      expect(parseDates('EXP 31/02/2027').candidates, isEmpty);
    });
  });

  group('BS dates', () {
    test('YYYY/MM/DD in Devanagari digits', () {
      final r = parseDates('उत्पादन मिति: MFD २०८२/०५/१०');
      final c = r.manufactured!;
      expect(c.isBs, isTrue);
      expect(c.date, bsToAd(2082, 5, 10));
    });

    test('DD/MM/YYYY with a BS year', () {
      final r = parseDates('EXP: 10/05/2083');
      expect(r.expiry!.date, bsToAd(2083, 5, 10));
      expect(r.candidates.single.isBs, isTrue);
    });

    test('two-digit years: 83 is BS, 27 is AD', () {
      expect(parseDates('EXP 10-05-83').expiry!.date, bsToAd(2083, 5, 10));
      expect(parseDates('EXP 10-05-27').expiry!.date, ad(2027, 5, 10));
    });

    test('day 32 is accepted in a 32-day month and rejected otherwise', () {
      final (y, m) = [
        for (var y = 2080; y <= 2090; y++)
          for (var m = 1; m <= 12; m++)
            if (bsDaysInMonth(y, m) == 32) (y, m),
      ].first;
      final mm = '$m'.padLeft(2, '0');
      expect(parseDates('EXP $y/$mm/32').expiry!.date, bsToAd(y, m, 32));

      final short = [
        for (var m = 1; m <= 12; m++)
          if (bsDaysInMonth(2083, m) < 32) m,
      ].first;
      final ss = '$short'.padLeft(2, '0');
      expect(parseDates('EXP 2083/$ss/32').candidates, isEmpty);
    });

    test('BS month-only expiry ends on the last BS day', () {
      final r = parseDates('EXP 04/2083');
      expect(r.expiry!.date, bsToAd(2083, 4, bsDaysInMonth(2083, 4)));
    });
  });

  group('manufacture date + N months', () {
    test('computes the expiry', () {
      final r = parseDates(
        'MFD: 15/03/2026\nBEST BEFORE 9 MONTHS FROM MANUFACTURE',
      );
      expect(r.bestBeforeMonths, 9);
      expect(r.expiry!.date, ad(2026, 12, 15));
      expect(r.expiry!.kind, ExpiryKind.bestBefore);
      expect(r.expiry!.source, ExpirySource.computed);
    });

    test('works with a BS manufacture date', () {
      final r = parseDates('PKD २०८२/०१/१०\nUse within 6 months');
      expect(r.expiry!.date, addMonths(bsToAd(2082, 1, 10)!, 6));
    });

    test('a printed expiry wins over the calculation', () {
      final r = parseDates(
        'MFD 01/01/2026 EXP 01/06/2026 BEST BEFORE 12 MONTHS',
      );
      expect(r.expiry!.date, ad(2026, 6, 1));
    });
  });

  group('choosing between candidates', () {
    test('the label comes from text after the previous date', () {
      final r = parseDates('MFD 01/01/2026\n01/01/2027');
      expect(r.candidates.last.label, DateLabel.unknown);
      expect(r.expiry!.date, ad(2027, 1, 1));
    });

    test('unlabelled dates: the latest is the expiry', () {
      final r = parseDates('01/03/2026  01/09/2026');
      expect(r.expiry!.date, ad(2026, 9, 1));
    });

    test('times and prices are not dates', () {
      expect(parseDates('PACKED AT 10.30 MRP RS. 12.50').candidates, isEmpty);
    });

    test('no date at all', () {
      final r = parseDates('NET WT 75 G\nINGREDIENTS: WHEAT FLOUR');
      expect(r.candidates, isEmpty);
      expect(r.expiry, isNull);
    });

    test('words containing keywords are not labels', () {
      final r = parseDates('PRODUCT OF NEPAL 01/09/2026');
      expect(r.candidates.single.label, DateLabel.unknown);
    });
  });
}
