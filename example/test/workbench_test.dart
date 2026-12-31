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
}
