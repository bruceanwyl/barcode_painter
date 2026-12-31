# Verification

The legacy package was migrated from Dart 2.1 constraints to the installed
standalone Flutter 3.47.9 / Dart 3.13.7 SDK. The modern workbench uses the original
public package entry point. Tests cover the encoding decisions separately from
raster geometry and widget interaction.

- Package static analysis: no issues.
- Package: 14 tests passing (four historical cases retained with ten new regression cases).
- Example static analysis: no issues.
- Example: two widget tests pass, including live valid/invalid state, reset and a 390-pixel phone-width layout. Optional screenshot capture also passed.
- Release web build: successful using local web resources.
- Local Chrome: rendered Code 93, changed to Code 39, selected invalid input and restored default state.

The code has not been physically scanner-certified; native iOS/Android builds
and a public hosted deployment are outside this verification. Flutter reported a
nonblocking generated web build font-family warning for unused CupertinoIcons.

## Reproduce the screenshot

From `example/`, with `FLUTTER_SDK` pointing to the Flutter SDK installation:

```sh
flutter test test/capture_showcase_test.dart \
  --dart-define=CAPTURE_SHOWCASE=true \
  --dart-define=FLUTTER_SDK="$FLUTTER_SDK"
```

The optional test renders the actual workbench at 1440 × 1120 using SDK fonts
and writes `docs/screenshots/workbench.png`. The text overlay is switched off
for this capture; the Chrome interaction separately confirmed readable text.
