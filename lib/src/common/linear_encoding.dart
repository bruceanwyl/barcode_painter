/// Pure Dart representation of an encoded linear barcode.
/// Modules exclude quiet zones; renderers reserve the declared quiet zones.
abstract class LinearEncoding {
  final String data;
  LinearEncoding(this.data);

  String get encodedData;
  String get lastErrorMessage;
  bool get hasError => lastErrorMessage.isNotEmpty;
  List<bool> getLinesAsBool();
  int get leftQuietZone;
  int get rightQuietZone;
  int? get checksum;
}
