import 'dart:io';
import 'dart:ui' as ui;

import 'package:barcode_painter_demo/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const capture = bool.fromEnvironment('CAPTURE_SHOWCASE');
  const sdk = String.fromEnvironment('FLUTTER_SDK');

  testWidgets('capture the actual workbench render for the README', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      final loader = FontLoader('Roboto');
      for (final name in [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]) {
        final bytes = await File(
          '$sdk/bin/cache/artifacts/material_fonts/$name',
        ).readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
      await loader.load();
      final defaultFont = FontLoader('Ahem');
      final regular = await File(
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
      ).readAsBytes();
      defaultFont.addFont(Future.value(ByteData.sublistView(regular)));
      await defaultFont.load();
      final icons = FontLoader('MaterialIcons');
      final iconBytes = await File(
        '$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytes();
      icons.addFont(Future.value(ByteData.sublistView(iconBytes)));
      await icons.load();
    });
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(key: key, child: const BarcodePainterApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('VALID ENCODING'), findsOneWidget);
    await tester.tap(find.text('CODE 93').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('EAN-13').last);
    await tester.pumpAndSettle();
    expect(find.text('VALID ENCODING'), findsOneWidget);
    // The capture intentionally demonstrates the bar-only layout; the actual
    // browser separately verifies the human-readable text style.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    Future<void> save(String name) async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        final directory = Directory('../docs/screenshots');
        await directory.create(recursive: true);
        await File('${directory.path}/$name.png')
            .writeAsBytes(data.buffer.asUint8List());
        image.dispose();
      });
    }

    await save('workbench');
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('Canvas width')));
    await tester.pumpAndSettle();
    final slider = find.byKey(const ValueKey('Canvas width'));
    tester.widget<Slider>(slider).onChanged!(520);
    await tester.pumpAndSettle();
    await save('workbench-mobile');
  }, skip: !capture || sdk.isEmpty);
}
