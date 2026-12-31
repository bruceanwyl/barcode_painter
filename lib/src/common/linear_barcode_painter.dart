import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import 'barcode_painter.dart';
import 'linear_encoding.dart';

/// Shared presentation for the linear symbologies with defined quiet zones.
class LinearBarcodePainter extends BarcodePainter {
  final LinearEncoding encoding;
  final double lineWidth;
  final Color foregroundColor;
  final Color backgroundColor;
  final bool showText;
  final double fontSize;
  final BarcodeAlignment horizontalAlignment;
  final BarcodeAlignment verticalAlignment;
  final BarcodeError? onError;

  LinearBarcodePainter({
    required this.encoding,
    this.lineWidth = 2,
    double height = 100,
    this.foregroundColor = const Color(0xff000000),
    this.backgroundColor = const Color(0xffffffff),
    this.showText = false,
    this.fontSize = 15,
    this.horizontalAlignment = BarcodeAlignment.start,
    this.verticalAlignment = BarcodeAlignment.start,
    this.onError,
  }) : super(height: height);

  String get data => encoding.data;
  @override
  bool get hasError => encoding.hasError;
  @override
  String get lastErrorMessage => encoding.lastErrorMessage;

  @override
  double get width =>
      (encoding.getLinesAsBool().length +
          encoding.leftQuietZone +
          encoding.rightQuietZone) *
      lineWidth;

  double _offset(double spare, BarcodeAlignment alignment) =>
      switch (alignment) {
        BarcodeAlignment.start => 0,
        BarcodeAlignment.center => spare / 2,
        BarcodeAlignment.end => spare,
      };

  @override
  void paint(Canvas canvas, Size size) {
    if (hasError || size.isEmpty || lineWidth <= 0 || height <= 0) return;
    final modules = encoding.getLinesAsBool();
    if (modules.isEmpty) return;
    final paintWidth = math.min(width, size.width);
    final paintHeight = math.min(height, size.height);
    final pitch =
        paintWidth /
        (modules.length + encoding.leftQuietZone + encoding.rightQuietZone);
    final left = _offset(size.width - paintWidth, horizontalAlignment);
    final top = _offset(size.height - paintHeight, verticalAlignment);
    final barsLeft = left + encoding.leftQuietZone * pitch;
    final barsWidth = modules.length * pitch;
    final textHeight = showText
        ? math.min(fontSize * 1.4, paintHeight / 3)
        : 0.0;
    final barHeight = paintHeight - textHeight;
    final paint = Paint()..color = backgroundColor;
    canvas.drawRect(Rect.fromLTWH(left, top, paintWidth, paintHeight), paint);
    paint.color = foregroundColor;
    // Calculate each edge from the original offset (no accumulated drift).
    for (var i = 0; i < modules.length; i++) {
      if (modules[i]) {
        canvas.drawRect(
          Rect.fromLTWH(barsLeft + i * pitch, top, pitch, barHeight),
          paint,
        );
      }
    }
    if (showText && textHeight > 0 && fontSize > 0) {
      // For ASCII controls, show a visible replacement instead of embedding
      // control characters into the label; the encoded payload is unchanged.
      final label = String.fromCharCodes(
        encoding.encodedData.codeUnits.map(
          (unit) => unit < 32 || unit == 127 ? 0x00b7 : unit,
        ),
      );
      final painter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: foregroundColor,
            fontSize: math.min(fontSize, textHeight / 1.2),
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();
      if (painter.width > 0 && painter.height > 0) {
        final scale = math.min(
          1.0,
          math.min(barsWidth / painter.width, textHeight / painter.height),
        );
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(left, top, paintWidth, paintHeight));
        canvas.translate(
          barsLeft + (barsWidth - scale * painter.width) / 2,
          top + barHeight + (textHeight - scale * painter.height) / 2,
        );
        canvas.scale(scale);
        painter.paint(canvas, Offset.zero);
        canvas.restore();
      }
      painter.dispose();
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) =>
      oldDelegate is! LinearBarcodePainter ||
      oldDelegate.encoding.runtimeType != encoding.runtimeType ||
      oldDelegate.data != data ||
      oldDelegate.lineWidth != lineWidth ||
      oldDelegate.height != height ||
      oldDelegate.foregroundColor != foregroundColor ||
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.showText != showText ||
      oldDelegate.fontSize != fontSize ||
      oldDelegate.horizontalAlignment != horizontalAlignment ||
      oldDelegate.verticalAlignment != verticalAlignment;
}
