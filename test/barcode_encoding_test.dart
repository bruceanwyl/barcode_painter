import 'package:barcode_painter/barcode_painter.dart';
import 'package:flutter_test/flutter_test.dart';

String bits(List<bool> lines) => lines.map((bit) => bit ? '1' : '0').join();

void main() {
  group('Code 39', () {
    test('start, data, inter-character gaps and stop match known patterns', () {
      final barcode = Code39('A');
      expect(barcode.hasError, isFalse);
      expect(
        bits(barcode.getLinesAsBool()),
        '10010110110101101010010110100101101101',
      );
      expect(barcode.getLinesAsBool(), hasLength(38));
    });
    test('invalid characters never emit a partial barcode', () {
      final barcode = Code39('A?');
      expect(barcode.hasError, isTrue);
      expect(barcode.lastErrorMessage, contains('[?]'));
      expect(barcode.getLinesAsBool(), isEmpty);
    });
    test('start and stop delimiters cannot occur in the payload', () {
      final barcode = Code39('*');
      expect(barcode.hasError, isTrue);
      expect(barcode.getLinesAsBool(), isEmpty);
    });
  });
  group('Code 93', () {
    test('checksums and final termination module match a known value', () {
      final barcode = Code93('A');
      expect(barcode.checkSumC, 10);
      expect(barcode.checkSumK, 30);
      final lines = barcode.getLinesAsBool();
      expect(lines, hasLength(46));
      expect(bits(lines), '1010111101101010001101010001100101101010111101');
    });
    test('checksum values 43 through 46 are representable without accepting shift inputs', () {
      // The two-character fixtures exercise each checksum-only symbol (43–46);
      // all these fixtures use only the basic Code 93 input alphabet.
      final fixtures = <String, int>{'1+': 43, '1%': 44, '2+': 45, '2%': 46};
      for (final entry in fixtures.entries) {
        final barcode = Code93(entry.key);
        expect(barcode.hasError, isFalse, reason: entry.key);
        expect(barcode.checkSumC, entry.value);
        expect(barcode.getLinesAsBool(), hasLength(55));
      }
      expect(Code93('a').hasError, isTrue);
    });
    test('checksum K may be a shift value', () {
      // C("E") = 14; K = 14 + 2 * 14 mod 47 = 42. F yields 45.
      final barcode = Code93('F');
      expect(barcode.hasError, isFalse);
      expect(barcode.checkSumC, 15);
      expect(barcode.checkSumK, 45);
      expect(barcode.getLinesAsBool(), hasLength(46));
    });
  });
}
