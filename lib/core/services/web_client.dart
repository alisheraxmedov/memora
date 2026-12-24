import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'web_exception.dart';

/// Reads from the internet. Every problem on the way is a [WebException].
interface class WebClient {
  WebClient() : _client = HttpClient()..connectionTimeout = _patience;

  /// How long to wait for an answer, and for each next part of it.
  static const Duration _patience = Duration(seconds: 15);

  final HttpClient _client;

  Future<String> read(Uri address) =>
      _guard(() async => utf8.decodeStream(await _open(address)));

  /// Saves what is at [address] as the file [path].
  Future<void> download(Uri address, String path) =>
      _guard(() async => (await _open(address)).pipe(File(path).openWrite()));

  void dispose() => _client.close(force: true);

  Future<Stream<List<int>>> _open(Uri address) async {
    final request = await _client.getUrl(address);
    final response = await request.close().timeout(_patience);
    if (response.statusCode == HttpStatus.notFound) {
      throw const WebException(isMissing: true);
    }
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Status ${response.statusCode}');
    }
    return response.timeout(_patience);
  }

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FileSystemException {
      rethrow; // The phone's fault, not the network's.
    } on IOException {
      throw const WebException();
    } on TimeoutException {
      throw const WebException();
    }
  }
}
