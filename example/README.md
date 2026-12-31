# Barcode Painter Workbench

Explore Code 39, Code 93, Code 128, EAN-8, EAN-13, UPC-A and UPC-E in the browser with editable input, validation,
checksums, module width, barcode height, canvas width, alignment and style.
The application consumes the package through its public entry point; the
encoding and painting logic is not reimplemented in the example.

```sh
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

For a static deployment candidate, run `flutter build web --no-web-resources-cdn`.
The result lives in `build/web/` and can be served by an ordinary static web
server. Use a suitable base path if deploying below a site's root. No external
backend, credentials or paid service is needed. The historical native project files require an updated local runner for current iOS signing; this workbench is verified in the web build.
