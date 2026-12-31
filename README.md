# Barcode Painter

A small, object-oriented Flutter package for encoding and painting **Code 39** and **Code 93** barcodes. Separate encoding classes, custom painters and a lightweight widget make the drawing behaviour easy to configure and test.

![Interactive Code 93 preview and rendering controls, text overlay disabled](docs/screenshots/workbench.png)

The screenshot is captured from the actual Flutter workbench widget at a desktop viewport, with the human-readable overlay switched off.

## Try the workbench

The example lets you change the barcode format and data, inspect the checksum values, and adjust the requested module width, canvas width, bar height, colour, alignment and text. Invalid input produces a visible diagnostic instead of partial bars.

```sh
git clone https://github.com/bruceanwyl/barcode_painter.git
cd barcode_painter
flutter pub get
flutter test
cd example
flutter pub get
flutter run -d chrome
```

Tested against Flutter **3.47.9** and Dart **3.13.7**. The updated example is verified on Flutter Web/Chrome. Historical iOS and Android project files are retained but native builds and physical scanner acceptance have not been verified on this iteration. No package-store release is implied.

## Use the component

```dart
import 'package:barcode_painter/barcode_painter.dart';

BarcodeCanvas(
  painter: Code93Painter(
    data: 'TEST93',
    lineWidth: 2,
    height: 100,
    showText: true,
    horizontalAlignment: BarcodeAlignment.center,
  ),
)
```

Use `Code39` or `Code93` directly when you only need encoding. For example, `Code93('TEST93')` gives checksum C = 41 and checksum K = 6. Both encoders expose `getLinesAsBool()`, `hasError` and `lastErrorMessage`. The painters expose preferred width and height; `BarcodeCanvas` wraps a `CustomPaint` and can display encoding errors. The supported alphabet is the basic symbology alphabet; full-ASCII extensions are not implemented.

The package scales the module width to fit the canvas. A real barcode also needs sufficient quiet zones, contrast, module width and scanner verification. The workbench is a rendering demonstration, not a specification-conformance or print-quality certification.

## Architecture

```mermaid
flowchart LR
  Data[Payload and style] --> Encoder[Code39 / Code93]
  Encoder --> Modules[Validated bar modules; Code93 checksums]
  Modules --> Painter[Code39Painter / Code93Painter]
  Painter --> Canvas[BarcodeCanvas / CustomPaint]
```

The encoding logic is separate from Flutter rendering. Both painters derive from `BarcodePainter`. Replacing a painter with different data or style now triggers a repaint, and valid Code 93 data may produce any checksum symbol, including the four shift-symbol values, without permitting unsupported lowercase input.

## Verification

```sh
flutter analyze
flutter test
cd example
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

Tests cover known encoding patterns and checksums, invalid characters, Code 93 termination and checksum values 43–46, canvas alignment and scaled widths, repaint behaviour and interaction with the modern example. See [the package tests](test/) and [the workbench test](example/test/).

## Migration notes

The modernized source requires null-safe Dart and the tested Flutter SDK. `data` is now required in the painter constructors; `getCharacterEncoding()` returns a nullable encoding for unsupported characters. The legacy nullable `onError` parameter is retained for source compatibility but is intentionally not invoked from `paint`; inspect `hasError` and `lastErrorMessage` instead. The example now focuses on the two implemented symbologies instead of showing placeholders for unimplemented formats.

## Provenance and licence

Originally developed by Bruce Anwyl in 2019 as an object-oriented redesign inspired by and based on [barcode.flutter](https://github.com/bigship/barcode.flutter). The original upstream project is credited to its author, and [the historical BSD 2-Clause licence](licenses/barcode.flutter-BSD-2-Clause.txt) is retained in full for derived material. Bruce's contributions retain the [BSD 3-Clause licence](LICENSE). The two licences are permissive; both sets of applicable notices must accompany redistribution.

Bruce's historical [upstream issue](https://github.com/bigship/barcode.flutter/issues/14) and [unmerged layout and colour PR](https://github.com/bigship/barcode.flutter/pull/16) document earlier investigation and proposed collaboration. The modernized package is maintained here independently, with AI-assisted implementation under Bruce's direction. Code 93 symbol patterns were checked against [ZXing's Code93 reader](https://github.com/zxing/zxing/blob/master/core/src/main/java/com/google/zxing/oned/Code93Reader.java); no ZXing implementation code is incorporated.
