import '../common/linear_barcode_painter.dart';
import 'code_128.dart';

/// Painter for the Code128 symbology with the common linear rendering options.
class Code128Painter extends LinearBarcodePainter {
  Code128Painter({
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
  }) : super(encoding: Code128(data));
}
