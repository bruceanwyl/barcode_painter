import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:barcode_painter/barcode_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> rasterise(
  BarcodePainter painter,
  int width,
  int height,
) async {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Size(width.toDouble(), height.toDouble()));
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  image.dispose();
  picture.dispose();
  return data;
}

bool opaqueBlack(ByteData pixels, int width, int x, int y) {
  final offset = (y * width + x) * 4;
  return pixels.getUint8(offset) < 10 &&
      pixels.getUint8(offset + 1) < 10 &&
      pixels.getUint8(offset + 2) < 10 &&
      pixels.getUint8(offset + 3) > 240;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('painter replacement repaints changed data and style', (
    tester,
  ) async {
    final original = Code39Painter(data: 'A');
    expect(Code39Painter(data: 'B').shouldRepaint(original), isTrue);
    expect(
      Code39Painter(
        data: 'A',
        foregroundColor: Colors.blue,
      ).shouldRepaint(original),
      isTrue,
    );
    expect(Code39Painter(data: 'A').shouldRepaint(original), isFalse);
    expect(Code93Painter(data: 'A').shouldRepaint(original), isTrue);
    expect(
      Code93Painter(data: 'B').shouldRepaint(Code93Painter(data: 'A')),
      isTrue,
    );
  });
  testWidgets('alignment positions the first bar within a larger canvas', (
    tester,
  ) async {
    for (final type in [39, 93]) {
      for (final alignment in BarcodeAlignment.values) {
        final BarcodePainter painter = type == 39
            ? Code39Painter(
                data: 'A',
                lineWidth: 2,
                height: 20,
                horizontalAlignment: alignment,
                verticalAlignment: BarcodeAlignment.end,
              )
            : Code93Painter(
                data: 'A',
                lineWidth: 2,
                height: 20,
                horizontalAlignment: alignment,
                verticalAlignment: BarcodeAlignment.end,
              );
        final pixels = await tester.runAsync(() => rasterise(painter, 160, 60));
        final unused = 160 - painter.width.toInt();
        final left = switch (alignment) {
          BarcodeAlignment.start => 0,
          BarcodeAlignment.center => unused ~/ 2,
          BarcodeAlignment.end => unused,
        };
        expect(
          opaqueBlack(pixels!, 160, left, 40),
          isTrue,
          reason: '$type $alignment',
        );
        expect(opaqueBlack(pixels, 160, left, 20), isFalse);
        if (left > 0) {
          expect(opaqueBlack(pixels, 160, left - 1, 40), isFalse);
        }
      }
    }
  });
  testWidgets(
    'narrow canvas scales down both barcode widths and keeps terminal bar',
    (tester) async {
      for (final painter in [
        Code39Painter(data: 'ABCDEFGHIJK', lineWidth: 2, height: 30),
        Code93Painter(data: 'ABCDEFGHIJK', lineWidth: 2, height: 30),
      ]) {
        final pixels = await tester.runAsync(() => rasterise(painter, 240, 30));
        expect(painter.width, greaterThan(240));
        expect(opaqueBlack(pixels!, 240, 0, 10), isTrue);
        // Raster antialiasing may leave partially filled outer pixels after scaling;
        // verify the last painted module reaches the final two canvas pixels.
        expect(
          [238, 239].any((x) => pixels.getUint8((10 * 240 + x) * 4) < 200),
          isTrue,
        );
      }
    },
  );
  testWidgets('human-readable text is centred under the complete barcode', (
    tester,
  ) async {
    for (final type in [39, 93]) {
      for (final alignment in BarcodeAlignment.values) {
        for (final canvasWidth in [120, 180, 480]) {
          final BarcodePainter painter = type == 39
              ? Code39Painter(
                  data: 'HHHHH',
                  lineWidth: 2,
                  height: 60,
                  fontSize: 10,
                  showText: true,
                  horizontalAlignment: alignment,
                )
              : Code93Painter(
                  data: 'HHHHH',
                  lineWidth: 2,
                  height: 60,
                  fontSize: 10,
                  showText: true,
                  horizontalAlignment: alignment,
                );
          final pixels = (await tester.runAsync(
            () => rasterise(painter, canvasWidth, 60),
          ))!;
          final barXs = <int>[];
          final textXs = <int>[];
          for (int x = 0; x < canvasWidth; x++) {
            if (opaqueBlack(pixels, canvasWidth, x, 10)) {
              barXs.add(x);
            }
            if (Iterable<int>.generate(
              12,
              (i) => i + 48,
            ).any((y) => opaqueBlack(pixels, canvasWidth, x, y))) {
              textXs.add(x);
            }
          }
          expect(barXs, isNotEmpty);
          expect(textXs, isNotEmpty);
          expect(
            (textXs.first + textXs.last) / 2,
            closeTo((barXs.first + barXs.last) / 2, 1.5),
            reason: 'Code $type, $alignment, width $canvasWidth',
          );
        }
      }
    }
  });
  testWidgets('invalid barcode shows an error instead of painting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BarcodeCanvas(painter: Code93Painter(data: 'bad?')),
        ),
      ),
    );
    expect(find.textContaining('Error:'), findsOneWidget);
  });
}
