import '../common/linear_encoding.dart';

/// GS1 EAN/UPC check digit: rightmost payload digit has weight three.
int retailCheckDigit(String payload) {
  var sum = 0;
  var weight = 3;
  for (final unit in payload.codeUnits.reversed) {
    if (unit < 48 || unit > 57) {
      throw FormatException('Retail input contains a nondigit.');
    }
    sum += (unit - 48) * weight;
    weight = 4 - weight;
  }
  return (10 - sum % 10) % 10;
}

bool _digitsOnly(String value) =>
    value.isNotEmpty &&
    value.codeUnits.every((unit) => unit >= 48 && unit <= 57);

/// Pure Dart EAN/UPC encoding. Accepts a payload without its check digit,
/// or a complete value with a verified check digit.
abstract class RetailEncoding extends LinearEncoding {
  final int payloadLength;
  final String formatName;
  @override
  final int leftQuietZone;
  @override
  final int rightQuietZone;

  late final String encodedData;
  late final String lastErrorMessage;
  late final List<bool> _modules;

  RetailEncoding(
    super.data, {
    required this.payloadLength,
    required this.formatName,
    required this.leftQuietZone,
    required this.rightQuietZone,
  }) {
    try {
      if (!_digitsOnly(data) ||
          (data.length != payloadLength && data.length != payloadLength + 1)) {
        throw FormatException(
          '$formatName requires $payloadLength or ${payloadLength + 1} digits.',
        );
      }
      final payload = data.substring(0, payloadLength);
      final check = calculateChecksum(payload);
      if (data.length == payloadLength + 1 &&
          data.codeUnitAt(payloadLength) - 48 != check) {
        throw FormatException('$formatName check digit must be $check.');
      }
      final full = '$payload$check';
      final modules = encodeModules(full);
      encodedData = full;
      lastErrorMessage = '';
      _modules = List.unmodifiable(modules);
    } on FormatException catch (error) {
      encodedData = '';
      lastErrorMessage = error.message;
      _modules = const [];
    }
  }

  int calculateChecksum(String payload) => retailCheckDigit(payload);
  List<bool> encodeModules(String complete);

  @override
  int? get checksum =>
      hasError ? null : int.parse(encodedData[encodedData.length - 1]);
  @override
  List<bool> getLinesAsBool() => _modules;

  static const _left = [
    '0001101',
    '0011001',
    '0010011',
    '0111101',
    '0100011',
    '0110001',
    '0101111',
    '0111011',
    '0110111',
    '0001011',
  ];

  static String odd(String digit) => _left[int.parse(digit)];
  static String right(String digit) =>
      odd(digit).split('').map((bit) => bit == '1' ? '0' : '1').join();
  static String even(String digit) => right(digit).split('').reversed.join();

  static List<bool> bits(String pattern) =>
      pattern.split('').map((bit) => bit == '1').toList();

  static String leftGroup(String digits, String parity) {
    return [
      for (var i = 0; i < digits.length; i++)
        parity[i] == 'L' ? odd(digits[i]) : even(digits[i]),
    ].join();
  }

  static String rightGroup(String digits) => digits.split('').map(right).join();

  static const ean13Parity = [
    'LLLLLL',
    'LLGLGG',
    'LLGGLG',
    'LLGGGL',
    'LGLLGG',
    'LGGLLG',
    'LGGGLL',
    'LGLGLG',
    'LGLGGL',
    'LGGLGL',
  ];

  static List<bool> encodeEan13(String complete) {
    final parity = ean13Parity[int.parse(complete[0])];
    final left = leftGroup(complete.substring(1, 7), parity);
    final right = rightGroup(complete.substring(7));
    return bits('101${left}01010${right}101');
  }
}

class Ean8 extends RetailEncoding {
  Ean8(String data)
    : super(
        data,
        payloadLength: 7,
        formatName: 'EAN-8',
        leftQuietZone: 7,
        rightQuietZone: 7,
      );

  @override
  List<bool> encodeModules(String complete) {
    final left = RetailEncoding.leftGroup(complete.substring(0, 4), 'LLLL');
    final right = RetailEncoding.rightGroup(complete.substring(4));
    return RetailEncoding.bits('101${left}01010${right}101');
  }
}

class Ean13 extends RetailEncoding {
  Ean13(String data)
    : super(
        data,
        payloadLength: 12,
        formatName: 'EAN-13',
        leftQuietZone: 11,
        rightQuietZone: 7,
      );

  @override
  List<bool> encodeModules(String complete) =>
      RetailEncoding.encodeEan13(complete);
}

class UpcA extends RetailEncoding {
  UpcA(String data)
    : super(
        data,
        payloadLength: 11,
        formatName: 'UPC-A',
        leftQuietZone: 9,
        rightQuietZone: 9,
      );

  @override
  List<bool> encodeModules(String complete) =>
      RetailEncoding.encodeEan13('0$complete');
}

class UpcE extends RetailEncoding {
  UpcE(String data)
    : super(
        data,
        payloadLength: 7,
        formatName: 'UPC-E',
        leftQuietZone: 9,
        rightQuietZone: 7,
      );

  /// Expand number system and six compressed digits to an 11-digit UPC-A
  /// payload, preserving the number system. UPC-E supports 0 and 1.
  static String expandPayload(String payload) {
    if (payload.length != 7 ||
        !_digitsOnly(payload) ||
        (payload[0] != '0' && payload[0] != '1')) {
      throw const FormatException(
        'UPC-E requires number system 0 or 1 plus six digits.',
      );
    }
    final ns = payload[0];
    final digits = payload.substring(1);
    final last = digits[5];
    // Reject noncanonical zero-suppressed forms.
    if ((last == '3' && int.parse(digits[2]) < 3) ||
        (last == '4' && digits[3] == '0') ||
        (int.parse(last) >= 5 && digits[4] == '0')) {
      throw const FormatException('UPC-E zero suppression is not canonical.');
    }
    return switch (last) {
      '0' ||
      '1' ||
      '2' => '$ns${digits.substring(0, 2)}${last}0000${digits.substring(2, 5)}',
      '3' => '$ns${digits.substring(0, 3)}00000${digits.substring(3, 5)}',
      '4' => '$ns${digits.substring(0, 4)}00000${digits[4]}',
      _ => '$ns${digits.substring(0, 5)}0000$last',
    };
  }

  @override
  int calculateChecksum(String payload) =>
      retailCheckDigit(expandPayload(payload));

  /// Full UPC-A number represented by this compressed UPC-E.
  String get expandedUpcA => hasError
      ? ''
      : '${expandPayload(encodedData.substring(0, 7))}${encodedData[7]}';

  static const _systemZeroParity = [
    'GGGLLL',
    'GGLGLL',
    'GGLLGL',
    'GGLLLG',
    'GLGGLL',
    'GLLGGL',
    'GLLLGG',
    'GLGLGL',
    'GLGLLG',
    'GLLGLG',
  ];

  @override
  List<bool> encodeModules(String complete) {
    var parity = _systemZeroParity[int.parse(complete[7])];
    if (complete[0] == '1') {
      parity = parity.split('').map((p) => p == 'L' ? 'G' : 'L').join();
    }
    final digits = RetailEncoding.leftGroup(complete.substring(1, 7), parity);
    return RetailEncoding.bits('101${digits}010101');
  }
}
