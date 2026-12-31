// Symbol table adapted from barcode.flutter (BSD-2-Clause).
// See licenses/barcode.flutter-BSD-2-Clause.txt.
import '../common/linear_encoding.dart';

enum _CodeSet { a, b, c }

/// Code 128 for ASCII data (sets A/B/C), including the modulo-103 checksum.
/// Numeric runs are compacted with set C. GS1 FNC symbols are not accepted
/// as data; this is plain Code 128, not GS1-128.
class Code128 extends LinearEncoding {
  late final List<int> _words;
  String _error = '';

  Code128(super.data) {
    if (data.isEmpty || data.codeUnits.any((unit) => unit > 127)) {
      _error = 'Code 128 requires nonempty ASCII data (0–127).';
      _words = const [];
      return;
    }
    _words = List.unmodifiable(_encode());
  }

  @override
  String get encodedData => data;
  @override
  String get lastErrorMessage => _error;
  @override
  int get leftQuietZone => 10;
  @override
  int get rightQuietZone => 10;
  @override
  int? get checksum => hasError ? null : _words[_words.length - 2];

  /// Includes the start, data, any switches, checksum and stop.
  List<int> get codewords => _words;

  int _digitRun(int start) {
    int end = start;
    while (end < data.length &&
        data.codeUnitAt(end) >= 48 &&
        data.codeUnitAt(end) <= 57) {
      end++;
    }
    return end - start;
  }

  List<int> _encode() {
    final firstRun = _digitRun(0);
    var set = (firstRun >= 4 || (firstRun == data.length && firstRun.isEven))
        ? _CodeSet.c
        : data.codeUnitAt(0) < 32
        ? _CodeSet.a
        : _CodeSet.b;
    final words = <int>[103 + set.index];
    var pos = 0;
    while (pos < data.length) {
      final digitRun = _digitRun(pos);
      final unit = data.codeUnitAt(pos);
      if (set == _CodeSet.c && digitRun >= 2) {
        words.add(int.parse(data.substring(pos, pos + 2)));
        pos += 2;
        continue;
      }
      // Leave an odd leading digit in A/B before packing pairs.
      if (set != _CodeSet.c && digitRun >= 4 && digitRun.isEven) {
        words.add(99);
        set = _CodeSet.c;
        continue;
      }
      final needed = unit < 32
          ? _CodeSet.a
          : unit >= 96
          ? _CodeSet.b
          : set;
      if (set == _CodeSet.c || needed != set) {
        set = unit < 32 ? _CodeSet.a : _CodeSet.b;
        words.add(set == _CodeSet.a ? 101 : 100);
      }
      words.add(unit < 32 ? unit + 64 : unit - 32);
      pos++;
    }
    var sum = words.first;
    for (var i = 1; i < words.length; i++) {
      sum += i * words[i];
    }
    return [...words, sum % 103, 106];
  }

  @override
  List<bool> getLinesAsBool() {
    if (hasError) return const [];
    return List.unmodifiable([
      for (final word in _words)
        for (var bit = word == 106 ? 12 : 10; bit >= 0; bit--)
          (_patterns[word] & (1 << bit)) != 0,
    ]);
  }

  // Standard 11-module symbol values (stop is 13 modules). Value 102 is
  // 411131, binary 11110101110, even if it occurs only as a checksum.
  static const _patterns = <int>[
    0x6cc,
    0x66c,
    0x666,
    0x498,
    0x48c,
    0x44c,
    0x4c8,
    0x4c4,
    0x464,
    0x648,
    0x644,
    0x624,
    0x59c,
    0x4dc,
    0x4ce,
    0x5cc,
    0x4ec,
    0x4e6,
    0x672,
    0x65c,
    0x64e,
    0x6e4,
    0x674,
    0x76e,
    0x74c,
    0x72c,
    0x726,
    0x764,
    0x734,
    0x732,
    0x6d8,
    0x6c6,
    0x636,
    0x518,
    0x458,
    0x446,
    0x588,
    0x468,
    0x462,
    0x688,
    0x628,
    0x622,
    0x5b8,
    0x58e,
    0x46e,
    0x5d8,
    0x5c6,
    0x476,
    0x776,
    0x68e,
    0x62e,
    0x6e8,
    0x6e2,
    0x6ee,
    0x758,
    0x746,
    0x716,
    0x768,
    0x762,
    0x71a,
    0x77a,
    0x642,
    0x78a,
    0x530,
    0x50c,
    0x4b0,
    0x486,
    0x42c,
    0x426,
    0x590,
    0x584,
    0x4d0,
    0x4c2,
    0x434,
    0x432,
    0x612,
    0x650,
    0x7ba,
    0x614,
    0x47a,
    0x53c,
    0x4bc,
    0x49e,
    0x5e4,
    0x4f4,
    0x4f2,
    0x7a4,
    0x794,
    0x792,
    0x6de,
    0x6f6,
    0x7b6,
    0x578,
    0x51e,
    0x45e,
    0x5e8,
    0x5e2,
    0x7a8,
    0x7a2,
    0x5de,
    0x5ee,
    0x75e,
    0x7ae,
    0x684,
    0x690,
    0x69c,
    0x18eb,
  ];
}
