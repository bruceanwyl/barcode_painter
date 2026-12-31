# Barcode Painter

A small, object-oriented Flutter package for encoding and painting **seven linear barcode formats**: Code 39, Code 93, Code 128, EAN-8, EAN-13, UPC-A and UPC-E. Separate encoding classes, custom painters and a lightweight widget make the drawing behaviour easy to configure and test.

![Interactive EAN-13 preview and rendering controls, text overlay disabled](docs/screenshots/workbench.png)

The screenshots are captured from the actual Flutter workbench widget, with the human-readable overlay switched off. On narrow screens the preview remains visible as the controls scroll independently:

<img src="docs/screenshots/workbench-mobile.png" width="390" alt="Mobile live barcode preview with independently scrolling canvas and alignment controls">

## Try the workbench

The example lets you change the barcode format and data, inspect the checksum values, and adjust the requested module width, canvas width and height, bar height, colour, alignment and text. Invalid input produces a visible diagnostic instead of partial bars. The preview uses a scale fixed by the maximum supported logical canvas dimensions, so resizing the canvas changes its proportional on-screen bounds without resizing the viewport; a readout reports both dimensions and preview scale.

```sh
git clone https://github.com/bruceanwyl/barcode_painter.git
cd barcode_painter
flutter pub get
flutter test
cd example
flutter pub get
flutter run -d chrome
```

Tested against Flutter **3.47.9** and Dart **3.13.7**. The updated example is verified on Flutter Web/Chrome. The historical iOS and Android project files are retained; modern iOS device testing uses a separately generated local runner and personal signing. Physical scanner and Android certification are not implied. No package-store release is implied.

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

Use `Code39` or `Code93` directly when you only need encoding. For example, `Code93('TEST93')` gives checksum C = 41 and checksum K = 6. Both encoders expose `getLinesAsBool()`, `hasError` and `lastErrorMessage`. The painters expose preferred width and height; `BarcodeCanvas` wraps a `CustomPaint` and can display encoding errors. Code 39 and Code 93 support their original basic alphabets; full-ASCII extensions for these two formats are not implemented.

New formats preserve the same design: pure Dart encoders and concrete Flutter painters:

- `Code128` / `Code128Painter`: ASCII 0–127, automatic A/B/C selection and modulo-103 checksum; no GS1 FNC or extended Latin-1 support.
- `Ean8` / `Ean8Painter`: seven payload digits or eight including the check digit.
- `Ean13` / `Ean13Painter`: twelve payload digits or thirteen including the check digit.
- `UpcA` / `UpcAPainter`: eleven payload digits or twelve including the check digit.
- `UpcE` / `UpcEPainter`: explicit number system 0 or 1, six compressed digits, optional check digit; exposes the expanded UPC-A number. Noncanonical zero suppression is rejected.

Retail values keep leading zeroes. Omit the check digit to calculate it automatically, or give the complete number to validate it. `encodedData` returns the complete string, and `checksum` returns the computed check digit. New painters reserve symbology-specific quiet zones and centre the human-readable text over the bars. The preview's single-line text layout is not a retail-label typography specification.

The package scales the module width to fit the canvas. A real barcode also needs sufficient quiet zones, contrast, module width and scanner verification. The workbench is a rendering demonstration, not a specification-conformance or print-quality certification.

## Architecture

```mermaid
flowchart LR
  Data[Payload and style] --> Encoder[Seven deterministic encoders]
  Encoder --> Modules[Validated bar modules and checksums]
  Modules --> Painter[Custom painters and shared linear renderer]
  Painter --> Canvas[BarcodeCanvas / CustomPaint]
```

The encoding logic is separate from Flutter rendering. All painters derive from `BarcodePainter`. Replacing a painter with different data or style now triggers a repaint, and valid Code 93 data may produce any checksum symbol, including the four shift-symbol values, without permitting unsupported lowercase input.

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

The modernized source requires null-safe Dart and the tested Flutter SDK. `data` is now required in the painter constructors; `getCharacterEncoding()` returns a nullable encoding for unsupported characters. The legacy nullable `onError` parameter is retained for source compatibility but is intentionally not invoked from `paint`; inspect `hasError` and `lastErrorMessage` instead. The workbench now exposes the seven formats for which the original demonstration had tabs, with per-format examples and validation.

## Provenance and licence

Originally developed by Bruce Anwyl in 2019 as an object-oriented redesign inspired by and based on [barcode.flutter](https://github.com/bigship/barcode.flutter). The original upstream project is credited to its author, and [the historical BSD 2-Clause licence](licenses/barcode.flutter-BSD-2-Clause.txt) is retained in full for derived material. Bruce's contributions retain the [BSD 3-Clause licence](LICENSE). The two licences are permissive; both sets of applicable notices must accompany redistribution.

Bruce's historical [upstream issue](https://github.com/bigship/barcode.flutter/issues/14) and [unmerged layout and colour PR](https://github.com/bigship/barcode.flutter/pull/16) document earlier investigation and proposed collaboration. The modernized package is maintained here independently, with AI-assisted implementation under Bruce's direction. Code 93 symbol patterns were checked against [ZXing's Code93 reader](https://github.com/zxing/zxing/blob/master/core/src/main/java/com/google/zxing/oned/Code93Reader.java); the Code 128 table is derived from the BSD-licensed original and all 107 symbol values were also checked against [ZXing’s Code128 reader](https://github.com/zxing/zxing/blob/master/core/src/main/java/com/google/zxing/oned/Code128Reader.java). EAN/UPC patterns and checksum rules follow the [GS1 General Specifications](https://ref.gs1.org/standards/genspecs/). No ZXing implementation code is incorporated. Independent Apple Vision decoding smoke tests are described in [verification](docs/verification.md).
