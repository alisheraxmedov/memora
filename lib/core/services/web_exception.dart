import 'dart:io';

/// The internet did not give what was asked for.
class WebException implements Exception {
  const WebException({this.status});

  /// What the host answered; null when it was not reached.
  final int? status;

  /// The host answered that there is nothing at the address.
  bool get isMissing => status == HttpStatus.notFound;
}
