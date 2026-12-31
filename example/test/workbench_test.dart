import 'package:barcode_painter_demo/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('workbench exposes valid and invalid live previews and resets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BarcodePainterApp());
    await tester.pumpAndSettle();
    expect(find.text('VALID ENCODING'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('barcode-input')), 'invalid?');
    await tester.pumpAndSettle();
    expect(find.text('INVALID INPUT'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('VALID ENCODING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('phone-width layout remains usable', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BarcodePainterApp());
    await tester.pumpAndSettle();
    expect(find.text('VALID ENCODING'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('barcode-input')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('barcode-input')), 'TEST93');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'all seven formats switch to valid sample data and reject invalid data',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BarcodePainterApp());
      await tester.pumpAndSettle();
      var selected = 'CODE 93';
      for (final entry in {
        'CODE 39': 'STAY-2027',
        'CODE 128': 'Stay-2027',
        'EAN-8': '5512345',
        'EAN-13': '400638133393',
        'UPC-A': '03600029145',
        'UPC-E': '0425261',
        'CODE 93': 'STAY-2027',
      }.entries) {
        await tester.tap(find.text(selected).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(entry.key).last);
        await tester.pumpAndSettle();
        selected = entry.key;
        final input = find.byKey(const Key('barcode-input'));
        expect(tester.widget<TextField>(input).controller!.text, entry.value);
        expect(find.text('VALID ENCODING'), findsOneWidget, reason: selected);
        await tester.enterText(input, 'ภาษาไทย');
        await tester.pumpAndSettle();
        expect(find.text('INVALID INPUT'), findsOneWidget, reason: selected);
        expect(tester.takeException(), isNull);
      }
    },
  );
  testWidgets('narrow preview stays pinned while width and height change', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const BarcodePainterApp());
    await tester.pumpAndSettle();
    final viewport = find.byKey(const Key('preview-viewport'));
    final canvas = find.byKey(const Key('rendered-canvas'));
    final controls = find.byKey(const Key('mobile-controls-scroll'));
    final width = find.byKey(const ValueKey('Canvas width'));
    final height = find.byKey(const ValueKey('Canvas height'));
    final initialViewport = tester.getRect(viewport);
    expect(find.textContaining('420 × 210 px'), findsOneWidget);
    final controlRect = tester.getRect(controls);
    await tester.ensureVisible(width);
    await tester.pumpAndSettle();
    expect(tester.getRect(viewport), initialViewport);
    tester.widget<Slider>(width).onChanged!(180);
    await tester.pumpAndSettle();
    final narrow = tester.getSize(canvas);
    tester.widget<Slider>(width).onChanged!(600);
    await tester.pumpAndSettle();
    final wide = tester.getSize(canvas);
    expect(wide.width / narrow.width, closeTo(600 / 180, 0.01));
    expect(wide.height, closeTo(narrow.height, 0.01));
    await tester.ensureVisible(height);
    await tester.pumpAndSettle();
    tester.widget<Slider>(height).onChanged!(90);
    await tester.pumpAndSettle();
    final short = tester.getSize(canvas);
    tester.widget<Slider>(height).onChanged!(300);
    await tester.pumpAndSettle();
    final tall = tester.getSize(canvas);
    expect(find.textContaining('600 × 300 px'), findsOneWidget);
    expect(tall.height / short.height, closeTo(300 / 90, 0.01));
    expect(tall.width, closeTo(short.width, 0.01));
    expect(tester.getRect(viewport), initialViewport);
    expect(tester.getRect(controls), controlRect);
    expect(
      tester.getRect(canvas).top,
      greaterThanOrEqualTo(initialViewport.top),
    );
    expect(
      tester.getRect(canvas).bottom,
      lessThanOrEqualTo(initialViewport.bottom),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Encoding details'));
    await tester.pumpAndSettle();
    expect(find.text('Encoded modules'), findsOneWidget);
  });

  testWidgets(
    'keyboard sized viewport retains live preview and accessible controls',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 320);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BarcodePainterApp());
      await tester.pumpAndSettle();
      final preview = tester.getRect(find.byKey(const Key('preview-viewport')));
      final controls = tester.getRect(
        find.byKey(const Key('mobile-controls-scroll')),
      );
      expect(controls.height, greaterThan(100));
      expect(preview.bottom, lessThan(controls.top));
      await tester.ensureVisible(find.byKey(const Key('barcode-input')));
      await tester.enterText(find.byKey(const Key('barcode-input')), 'NEW123');
      await tester.pumpAndSettle();
      expect(find.text('VALID ENCODING'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'desktop controls and preview remain side by side with stable canvas scale',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const BarcodePainterApp());
      await tester.pumpAndSettle();
      final input = tester.getRect(find.byKey(const Key('barcode-input')));
      final viewport = find.byKey(const Key('preview-viewport'));
      final frame = tester.getRect(viewport);
      expect(input.right, lessThan(frame.left));
      final canvas = find.byKey(const Key('rendered-canvas'));
      final width = find.byKey(const ValueKey('Canvas width'));
      tester.widget<Slider>(width).onChanged!(180);
      await tester.pumpAndSettle();
      final small = tester.getSize(canvas).width;
      tester.widget<Slider>(width).onChanged!(600);
      await tester.pumpAndSettle();
      expect(tester.getSize(canvas).width / small, closeTo(600 / 180, 0.01));
      expect(tester.getRect(viewport), frame);
      expect(tester.takeException(), isNull);
    },
  );
}
