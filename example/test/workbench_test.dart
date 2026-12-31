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
}
