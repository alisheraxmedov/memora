/// The internet did not give what was asked for.
class WebException implements Exception {
  const WebException({this.isMissing = false});

  /// The host answered that there is nothing at the address.
  final bool isMissing;
}
