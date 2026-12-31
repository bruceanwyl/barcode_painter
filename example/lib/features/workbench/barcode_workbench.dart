import 'package:barcode_painter/barcode_painter.dart';
import 'package:flutter/material.dart';

import '../../i18n/labels.dart';

enum _Format {
  code39(Labels.code39, ['STAY-2027', 'TEST39', '1234567890', 'invalid?']),
  code93(Labels.code93, ['STAY-2027', 'TEST93', '1234567890', 'invalid?']),
  code128(Labels.code128, ['Stay-2027', '12345678', 'A123456B', 'ภาษาไทย']),
  ean8(Labels.ean8, ['5512345', '55123457', '1234567', 'invalid?']),
  ean13(Labels.ean13, [
    '400638133393',
    '4006381333931',
    '590123412345',
    'invalid?',
  ]),
  upcA(Labels.upcA, ['03600029145', '036000291452', '01234567890', 'invalid?']),
  upcE(Labels.upcE, ['0425261', '04252614', '1234567', 'invalid?']);

  final String label;
  final List<String> examples;
  const _Format(this.label, this.examples);
}

class BarcodeWorkbench extends StatefulWidget {
  const BarcodeWorkbench({super.key});

  @override
  State<BarcodeWorkbench> createState() => _BarcodeWorkbenchState();
}

class _BarcodeWorkbenchState extends State<BarcodeWorkbench> {
  final _data = TextEditingController(text: 'STAY-2027');
  _Format _format = _Format.code93;
  bool _showText = true;
  double _moduleWidth = 2;
  double _barHeight = 100;
  double _canvasWidth = 420;
  BarcodeAlignment _alignment = BarcodeAlignment.center;
  BarcodeAlignment _verticalAlignment = BarcodeAlignment.center;
  Color _foreground = const Color(0xff142822);

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  void _reset() => setState(() {
    _data.text = 'STAY-2027';
    _format = _Format.code93;
    _showText = true;
    _moduleWidth = 2;
    _barHeight = 100;
    _canvasWidth = 420;
    _alignment = BarcodeAlignment.center;
    _verticalAlignment = BarcodeAlignment.center;
    _foreground = const Color(0xff142822);
  });

  LinearEncoding _linearEncoding() => switch (_format) {
    _Format.code128 => Code128(_data.text),
    _Format.ean8 => Ean8(_data.text),
    _Format.ean13 => Ean13(_data.text),
    _Format.upcA => UpcA(_data.text),
    _Format.upcE => UpcE(_data.text),
    _ => throw StateError('Legacy encoder has a dedicated painter.'),
  };

  BarcodePainter _painter() {
    final value = _data.text;
    if (_format == _Format.code93) {
      return Code93Painter(
        data: value,
        lineWidth: _moduleWidth,
        height: _barHeight,
        showText: _showText,
        foregroundColor: _foreground,
        backgroundColor: Colors.white,
        horizontalAlignment: _alignment,
        verticalAlignment: _verticalAlignment,
      );
    }
    if (_format == _Format.code39) {
      return Code39Painter(
        data: value,
        lineWidth: _moduleWidth,
        height: _barHeight,
        showText: _showText,
        foregroundColor: _foreground,
        backgroundColor: Colors.white,
        horizontalAlignment: _alignment,
        verticalAlignment: _verticalAlignment,
      );
    }
    return LinearBarcodePainter(
      encoding: _linearEncoding(),
      lineWidth: _moduleWidth,
      height: _barHeight,
      showText: _showText,
      foregroundColor: _foreground,
      backgroundColor: Colors.white,
      horizontalAlignment: _alignment,
      verticalAlignment: _verticalAlignment,
    );
  }

  Widget _surface(BuildContext context, Widget child) => Card(
    elevation: 0,
    margin: EdgeInsets.zero,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );

  Widget _slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value.toStringAsFixed(label == Labels.module ? 1 : 0)),
        ],
      ),
      Slider(value: value, min: min, max: max, onChanged: onChanged),
    ],
  );

  Widget _alignControl(
    String label,
    BarcodeAlignment value,
    ValueChanged<BarcodeAlignment> onChanged,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      const SizedBox(height: 8),
      SegmentedButton<BarcodeAlignment>(
        segments: const [
          ButtonSegment(
            value: BarcodeAlignment.start,
            label: Text(Labels.start),
          ),
          ButtonSegment(
            value: BarcodeAlignment.center,
            label: Text(Labels.center),
          ),
          ButtonSegment(value: BarcodeAlignment.end, label: Text(Labels.end)),
        ],
        selected: {value},
        onSelectionChanged: (selected) => onChanged(selected.first),
        showSelectedIcon: false,
      ),
    ],
  );

  Widget _controls(BuildContext context) => _surface(
    context,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(Labels.configure, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        DropdownButtonFormField<_Format>(
          key: ValueKey(_format),
          initialValue: _format,
          isExpanded: true,
          decoration: const InputDecoration(labelText: Labels.format),
          items: [
            for (final format in _Format.values)
              DropdownMenuItem(value: format, child: Text(format.label)),
          ],
          onChanged: (value) {
            if (value != null && value != _format) {
              setState(() {
                _format = value;
                _data.text = value.examples.first;
              });
            }
          },
        ),
        const SizedBox(height: 20),
        TextField(
          key: const Key('barcode-input'),
          controller: _data,
          maxLength: 40,
          decoration: const InputDecoration(labelText: Labels.data),
          onChanged: (_) => setState(() {}),
        ),
        Text(Labels.examples),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: _format.examples
              .map(
                (sample) => ActionChip(
                  label: Text(sample),
                  onPressed: () => setState(() => _data.text = sample),
                ),
              )
              .toList(),
        ),
        const Divider(height: 36),
        _slider(
          Labels.module,
          _moduleWidth,
          0.8,
          4,
          (value) => setState(() => _moduleWidth = value),
        ),
        _slider(
          Labels.height,
          _barHeight,
          55,
          160,
          (value) => setState(() => _barHeight = value),
        ),
        _slider(
          Labels.width,
          _canvasWidth,
          180,
          600,
          (value) => setState(() => _canvasWidth = value),
        ),
        _alignControl(
          Labels.align,
          _alignment,
          (value) => setState(() => _alignment = value),
        ),
        const SizedBox(height: 16),
        _alignControl(
          Labels.alignVertical,
          _verticalAlignment,
          (value) => setState(() => _verticalAlignment = value),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(Labels.human),
          value: _showText,
          onChanged: (value) => setState(() => _showText = value),
        ),
        Text(Labels.ink),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          children:
              [
                    const Color(0xff142822),
                    const Color(0xff0a4592),
                    const Color(0xff7e263c),
                    Colors.black,
                  ]
                  .map(
                    (color) => InkWell(
                      onTap: () => setState(() => _foreground = color),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          border: Border.all(
                            color: _foreground == color
                                ? const Color(0xff7fbead)
                                : Colors.white,
                            width: 3,
                          ),
                        ),
                        child: _foreground == color
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                  )
                  .toList(),
        ),
      ],
    ),
  );

  Widget _metric(String name, String value) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xfff3f7f5),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _preview(BuildContext context) {
    final painter = _painter();
    final code93 = _format == _Format.code93 ? Code93(_data.text) : null;
    final linear = painter is LinearBarcodePainter ? painter.encoding : null;
    final lines =
        code93?.getLinesAsBool() ??
        linear?.getLinesAsBool() ??
        Code39(_data.text).getLinesAsBool();
    final ok = !painter.hasError;
    final statusColor = ok ? const Color(0xff196753) : const Color(0xffa52b3d);
    return _surface(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Labels.preview,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              Chip(
                label: Text(
                  ok ? Labels.valid : Labels.invalid,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
                backgroundColor: ok
                    ? const Color(0xffe7f5ed)
                    : const Color(0xffffe8ec),
                side: BorderSide.none,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xffeef3f1),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
            child: Center(
              child: LayoutBuilder(
                builder: (context, constraints) => SizedBox(
                  width: _canvasWidth.clamp(0.0, constraints.maxWidth),
                  height: 210,
                  child: ColoredBox(
                    color: Colors.white,
                    child: ok
                        ? BarcodeCanvas(painter: painter)
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                painter.lastErrorMessage,
                                textAlign: TextAlign.center,
                                style: TextStyle(color: statusColor),
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final columnWidth = constraints.maxWidth >= 320
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: columnWidth,
                    child: _metric(
                      Labels.moduleCount,
                      ok ? '${lines.length}' : '—',
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: _metric(
                      Labels.preferredWidth,
                      ok ? '${painter.width.toStringAsFixed(0)} px' : '—',
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: _metric(
                      code93 != null ? Labels.checksumC : Labels.checksum,
                      !ok
                          ? '—'
                          : code93 != null
                          ? '${code93.checkSumC}'
                          : linear?.checksum?.toString() ?? Labels.noChecksum,
                    ),
                  ),
                  SizedBox(
                    width: columnWidth,
                    child: _metric(
                      code93 != null ? Labels.checksumK : Labels.encodedValue,
                      !ok
                          ? '—'
                          : code93 != null
                          ? '${code93.checkSumK}'
                          : linear?.encodedData ?? _data.text,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          Text(Labels.note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        Labels.title,
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        TextButton.icon(
          onPressed: _reset,
          icon: const Icon(Icons.refresh),
          label: const Text(Labels.reset),
        ),
        const SizedBox(width: 12),
      ],
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1160),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Labels.subtitle,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  Labels.footer,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 800) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 340, child: _controls(context)),
                          const SizedBox(width: 20),
                          Expanded(child: _preview(context)),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _preview(context),
                        const SizedBox(height: 20),
                        _controls(context),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
