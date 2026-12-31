import 'package:flutter/material.dart';

import 'features/workbench/index.dart';

class BarcodePainterApp extends StatelessWidget {
  const BarcodePainterApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Barcode Painter',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff1f746b)),
      scaffoldBackgroundColor: const Color(0xfff3f7f5),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    ),
    home: const BarcodeWorkbench(),
  );
}
