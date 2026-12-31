import 'dart:math' as math;

import 'package:barcode_painter/barcode_painter.dart';
import 'package:flutter/material.dart';

import '../../i18n/labels.dart';

/// Shows true logical canvas dimensions at a stable scale for the available
/// viewport. Changing a canvas dimension never resizes the viewport itself.
class CanvasViewport extends StatelessWidget {
  const CanvasViewport({
    super.key,
    required this.painter,
    required this.canvasWidth,
    required this.canvasHeight,
    required this.viewportHeight,
    required this.maxCanvasWidth,
    required this.maxCanvasHeight,
    required this.compact,
  });

  final BarcodePainter painter;
  final double canvasWidth;
  final double canvasHeight;
  final double viewportHeight;
  final double maxCanvasWidth;
  final double maxCanvasHeight;
  final bool compact;

  @override
  Widget build(BuildContext context) => SizedBox(
    key: const Key('preview-viewport'),
    height: viewportHeight,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final inset = compact ? 8.0 : 16.0;
        // Reserve the readout independently of the canvas height.
        final availableWidth = math.max(0.0, constraints.maxWidth - 2 * inset);
        final availableHeight = math.max(
          0.0,
          constraints.maxHeight - 2 * inset - 20,
        );
        final scale = math.min(
          1.0,
          math.min(
            availableWidth / maxCanvasWidth,
            availableHeight / maxCanvasHeight,
          ),
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xffeef3f1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(inset),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SizedBox(
                      key: const Key('rendered-canvas'),
                      width: canvasWidth * scale,
                      height: canvasHeight * scale,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(color: Color(0x22000000), blurRadius: 4),
                          ],
                        ),
                        child: FittedBox(
                          fit: BoxFit.contain,
                          child: SizedBox(
                            key: const Key('logical-canvas'),
                            width: canvasWidth,
                            height: canvasHeight,
                            child: ColoredBox(
                              color: Colors.white,
                              child: painter.hasError
                                  ? const SizedBox.shrink()
                                  : BarcodeCanvas(painter: painter),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                  child: Center(
                    child: Text(
                      Labels.canvasSize(
                        canvasWidth.round(),
                        canvasHeight.round(),
                        (scale * 100).round(),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
