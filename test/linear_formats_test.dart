import 'dart:io';
import 'dart:ui' as ui;

import 'package:barcode_painter/barcode_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'barcode_painter_test.dart' show rasterise, opaqueBlack;

String pattern(LinearEncoding code) =>
    code.getLinesAsBool().map((bar) => bar ? '1' : '0').join();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Code 128 starts, compresses numeric runs and checksums', () {
    final alpha = Code128('AB');
    expect(alpha.codewords, [104, 33, 34, 102, 106]);
    expect(
      pattern(alpha),
      '11010010000'
      '10100011000'
      '10001011000'
      '11110101110'
      '1100011101011',
    );
    final numeric = Code128('123456');
    expect(numeric.codewords, [105, 12, 34, 56, 44, 106]);
    expect(numeric.getLinesAsBool().length, 68);
    final mixed = Code128('A123456B');
    expect(mixed.codewords.take(7), [104, 33, 99, 12, 34, 56, 100]);
    final control = Code128(String.fromCharCode(1));
    expect(control.codewords, [103, 65, 65, 106]);
    for (final data in ['', 'é', '東京']) {
      final invalid = Code128(data);
      expect(invalid.hasError, isTrue);
      expect(invalid.getLinesAsBool(), isEmpty);
    }
  });

  test('retail check digit, symbol guards, parity and lengths', () {
    final ean8 = Ean8('5512345');
    expect(ean8.encodedData, '55123457');
    expect(ean8.getLinesAsBool().length, 67);
    expect(
      pattern(ean8),
      '101'
      '0110001'
      '0110001'
      '0011001'
      '0010011'
      '01010'
      '1000010'
      '1011100'
      '1001110'
      '1000100'
      '101',
    );
    final ean13 = Ean13('400638133393');
    expect(ean13.encodedData, '4006381333931');
    expect(ean13.getLinesAsBool().length, 95);
    expect(
      pattern(ean13).substring(0, 45),
      '101'
      '0001101'
      '0100111'
      '0101111'
      '0111101'
      '0001001'
      '0110011',
    );
    final upca = UpcA('03600029145');
    expect(upca.encodedData, '036000291452');
    expect(pattern(upca), pattern(Ean13('0036000291452')));
    expect(upca.getLinesAsBool().length, 95);
    final upce = UpcE('0425261');
    expect(upce.encodedData, '04252614');
    expect(upce.expandedUpcA, '042100005264');
    expect(upce.getLinesAsBool().length, 51);
    expect(pattern(upce).endsWith('010101'), isTrue);
  });

  test(
    'retail formats accept verified complete input and reject invalid data',
    () {
      for (final code in [
        Ean8('55123457'),
        Ean13('4006381333931'),
        UpcA('036000291452'),
        UpcE('04252614'),
      ]) {
        expect(code.hasError, isFalse, reason: code.runtimeType.toString());
        expect(code.encodedData, code.data);
      }
      for (final code in [
        Ean8('55123458'),
        Ean13('4006381333932'),
        UpcA('036000291453'),
        UpcE('04252615'),
        UpcE('2425261'),
        UpcE('0120003'),
        UpcE('0123014'),
        Ean8('12345'),
        Ean13('１２３４５６７８９０１２'),
        UpcA('03600A29145'),
      ]) {
        expect(
          code.hasError,
          isTrue,
          reason: '${code.runtimeType}: ${code.data}',
        );
        expect(code.getLinesAsBool(), isEmpty);
        expect(code.checksum, isNull);
      }
    },
  );

  test('UPC-E expansion covers all zero-suppression branches and systems', () {
    expect(UpcE.expandPayload('0123450'), '01200000345');
    expect(UpcE.expandPayload('0123451'), '01210000345');
    expect(UpcE.expandPayload('1123452'), '11220000345');
    expect(UpcE.expandPayload('0123453'), '01230000045');
    expect(UpcE.expandPayload('0123454'), '01234000005');
    expect(UpcE.expandPayload('0123459'), '01234500009');
    final zero = UpcE('0123459');
    final one = UpcE('1123459');
    for (final code in [zero, one]) {
      expect(code.expandedUpcA.length, 12);
      expect(UpcA(code.expandedUpcA).hasError, isFalse);
      expect(code.getLinesAsBool().length, 51);
    }
  });

  testWidgets('five painters reserve quiet zones and align after downscaling', (
    tester,
  ) async {
    final encoders = <LinearEncoding>[
      Code128('AB'),
      Ean8('5512345'),
      Ean13('400638133393'),
      UpcA('03600029145'),
      UpcE('0425261'),
    ];
    for (final encoding in encoders) {
      for (final alignment in BarcodeAlignment.values) {
        final painter = LinearBarcodePainter(
          encoding: encoding,
          lineWidth: 4,
          height: 70,
          horizontalAlignment: alignment,
          showText: true,
          fontSize: 10,
        );
        for (final width in [120, 650]) {
          final pixels = (await tester.runAsync(
            () => rasterise(painter, width, 70),
          ))!;
          final actual = <int>[], text = <int>[];
          for (var x = 0; x < width; x++) {
            if (pixels.getUint8((10 * width + x) * 4) < 245 &&
                pixels.getUint8((10 * width + x) * 4 + 3) > 220)
              actual.add(x);
            if (Iterable<int>.generate(
              14,
              (i) => 56 + i,
            ).any((y) => opaqueBlack(pixels, width, x, y)))
              text.add(x);
          }
          expect(actual, isNotEmpty);
          expect(text, isNotEmpty);
          final renderedWidth = painter.width.clamp(0.0, width.toDouble());
          final pitch =
              renderedWidth /
              (encoding.getLinesAsBool().length +
                  encoding.leftQuietZone +
                  encoding.rightQuietZone);
          final spare = width - renderedWidth;
          final left = switch (alignment) {
            BarcodeAlignment.start => 0.0,
            BarcodeAlignment.center => spare / 2,
            BarcodeAlignment.end => spare,
          };
          expect(
            actual.first,
            closeTo(left + encoding.leftQuietZone * pitch, 2),
          );
          expect(
            actual.last + 1,
            closeTo(left + renderedWidth - encoding.rightQuietZone * pitch, 2),
          );
          expect(
            (text.first + text.last) / 2,
            closeTo((actual.first + actual.last) / 2, 2),
          );
        }
      }
    }
    expect(Code128Painter(data: 'AB').encoding, isA<Code128>());
    expect(Ean8Painter(data: '5512345').encoding, isA<Ean8>());
    expect(Ean13Painter(data: '400638133393').encoding, isA<Ean13>());
    expect(UpcAPainter(data: '03600029145').encoding, isA<UpcA>());
    expect(UpcEPainter(data: '0425261').encoding, isA<UpcE>());
    expect(
      Code128Painter(data: 'AC').shouldRepaint(Code128Painter(data: 'AB')),
      isTrue,
    );
  });

  const outputDir = String.fromEnvironment('BARCODE_VECTOR_DIR');
  testWidgets('export actual painter PNGs for independent decoder', (
    tester,
  ) async {
    final vectors = {
      'code128-alpha': Code128('AB'),
      'code128-numeric': Code128('123456'),
      'code128-mixed': Code128('A123456B'),
      'ean8': Ean8('5512345'),
      'ean13': Ean13('400638133393'),
      'upca': UpcA('03600029145'),
      'upce': UpcE('0425261'),
      'upce-system1': UpcE('1123459'),
    };
    await tester.runAsync(() async {
      final dir = Directory(outputDir)..createSync(recursive: true);
      for (final entry in vectors.entries) {
        final p = LinearBarcodePainter(
          encoding: entry.value,
          lineWidth: 5,
          height: 140,
          showText: true,
          horizontalAlignment: BarcodeAlignment.center,
          verticalAlignment: BarcodeAlignment.center,
        );
        expect(p.hasError, isFalse);
        final width = p.width.ceil() + 40;
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        canvas.drawColor(Colors.white, BlendMode.src);
        p.paint(canvas, Size(width.toDouble(), 200));
        final picture = recorder.endRecording();
        final image = await picture.toImage(width, 200);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('${dir.path}/${entry.key}.png')
            .writeAsBytesSync(bytes.buffer.asUint8List());
        image.dispose();
        picture.dispose();
      }
    });
  }, skip: outputDir.isEmpty);
}
