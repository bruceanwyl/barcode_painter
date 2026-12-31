# Verification

The legacy package was migrated from Dart 2.1 constraints to the installed
standalone Flutter 3.47.9 / Dart 3.13.7 SDK. The modern workbench uses the original
public package entry point. Tests cover the encoding decisions separately from
raster geometry and widget interaction.

- Package static analysis: no issues.
- Package: 20 tests passing, plus the optional rendered-vector export.
- Raster regressions verify text centring for all seven formats, scaled widths and every horizontal alignment. New formats also verify quiet zones.
- Example static analysis: no issues.
- Example: six widget tests pass, including all seven format choices, invalid input, reset, a 390-pixel phone-width layout, keyboard-sized space, fixed preview during control scrolling and resizing, and two-column desktop layout. Resize tests verify actual 600/180 width and 300/90 height ratios and unchanging preview/control rectangles.
- Release web build: successful using local web resources.
- Local browser: verified the original Code 39/93 rendering and the updated seven-format dropdown; UPC-E rendered its automatically completed value 04252614.
- Physical iPhone 12: signed native release-mode example build 1.1.0+3 installed and launched successfully in a temporary modern iOS runner using personal signing. No device interaction or physical scanning certification is implied.

The code has not been physically scanner-certified; Android builds and public hosted deployment remain outside this verification. Flutter reported a
nonblocking generated web build font-family warning for unused CupertinoIcons.

## Independent barcode decoding (macOS)

From the package root:

```sh
flutter test test/linear_formats_test.dart \
  --dart-define=BARCODE_VECTOR_DIR=/tmp/barcode-painter-vectors
swift tools/verify_vectors.swift /tmp/barcode-painter-vectors
```

All eight actual painter-generated PNG vectors decoded to the expected payload with Apple's Vision barcode detector: Code 128 alphanumeric (including checksum 102), numeric and mixed; EAN-8; EAN-13; UPC-A (reported by Vision as EAN-13 with leading zero); UPC-E with both number systems. All 107 Code 128 symbol values independently matched ZXing's module-width reference. These are synthetic raster smoke tests, not proof of compliance at arbitrary physical print sizes.

## Reproduce the screenshot

From `example/`, with `FLUTTER_SDK` pointing to the Flutter SDK installation:

```sh
flutter test test/capture_showcase_test.dart \
  --dart-define=CAPTURE_SHOWCASE=true \
  --dart-define=FLUTTER_SDK="$FLUTTER_SDK"
```

The optional test renders the actual workbench at 1440 × 1240 and 390 × 844 using SDK fonts
and writes `docs/screenshots/workbench.png` and `docs/screenshots/workbench-mobile.png`. The text overlay is switched off
for this capture; the Chrome interaction separately confirmed readable text.
