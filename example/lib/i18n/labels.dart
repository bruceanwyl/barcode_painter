/// English labels for the interactive portfolio example.
abstract final class Labels {
  static const title = 'Barcode Painter';
  static const subtitle = 'Interactive rendering workbench';
  static const configure = 'Configure barcode';
  static const preview = 'Live preview';
  static const code39 = 'CODE 39';
  static const code93 = 'CODE 93';
  static const code128 = 'CODE 128';
  static const ean8 = 'EAN-8';
  static const ean13 = 'EAN-13';
  static const upcA = 'UPC-A';
  static const upcE = 'UPC-E';
  static const format = 'Barcode format';
  static const checksum = 'Checksum / check digit';
  static const encodedValue = 'Encoded value';
  static const data = 'Barcode data';
  static const examples = 'Examples';
  static const module = 'Module width';
  static const height = 'Bar height';
  static const width = 'Canvas width';
  static const canvasHeight = 'Canvas height';
  static const details = 'Encoding details';
  static String canvasSize(int width, int height, int scale) =>
      '$width × $height px · $scale% scale';
  static const align = 'Horizontal alignment';
  static const alignVertical = 'Vertical alignment';
  static const human = 'Show human-readable text';
  static const ink = 'Ink colour';
  static const valid = 'VALID ENCODING';
  static const invalid = 'INVALID INPUT';
  static const moduleCount = 'Encoded modules';
  static const preferredWidth = 'Preferred width';
  static const checksumC = 'Checksum C';
  static const checksumK = 'Checksum K';
  static const noChecksum = 'Not used';
  static const footer =
      'Flutter CustomPainter · 7 linear barcode formats · responsive canvas';
  static const note =
      'The preview demonstrates drawing and encoding. Scanner performance depends on print scale, contrast and quiet zones.';
  static const start = 'Start';
  static const center = 'Centre';
  static const end = 'End';
  static const reset = 'Reset';
}
