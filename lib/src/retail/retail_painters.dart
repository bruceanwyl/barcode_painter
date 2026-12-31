import '../common/linear_barcode_painter.dart';
import 'retail_encoding.dart';

/// Painter for the Ean8 symbology with the common linear rendering options.
class Ean8Painter extends LinearBarcodePainter {
  Ean8Painter({
    required String data,
    super.lineWidth,
    super.height,
    super.foregroundColor,
    super.backgroundColor,
    super.showText,
    super.fontSize,
    super.horizontalAlignment,
    super.verticalAlignment,
    super.onError,
  }) : super(encoding: Ean8(data));
}

/// Painter for the Ean13 symbology with the common linear rendering options.
class Ean13Painter extends LinearBarcodePainter {
  Ean13Painter({
    required String data,
    super.lineWidth,
    super.height,
    super.foregroundColor,
    super.backgroundColor,
    super.showText,
    super.fontSize,
    super.horizontalAlignment,
    super.verticalAlignment,
    super.onError,
  }) : super(encoding: Ean13(data));
}

/// Painter for the UpcA symbology with the common linear rendering options.
class UpcAPainter extends LinearBarcodePainter {
  UpcAPainter({
    required String data,
    super.lineWidth,
    super.height,
    super.foregroundColor,
    super.backgroundColor,
    super.showText,
    super.fontSize,
    super.horizontalAlignment,
    super.verticalAlignment,
    super.onError,
  }) : super(encoding: UpcA(data));
}

/// Painter for the UpcE symbology with the common linear rendering options.
class UpcEPainter extends LinearBarcodePainter {
  UpcEPainter({
    required String data,
    super.lineWidth,
    super.height,
    super.foregroundColor,
    super.backgroundColor,
    super.showText,
    super.fontSize,
    super.horizontalAlignment,
    super.verticalAlignment,
    super.onError,
  }) : super(encoding: UpcE(data));
}
