import 'dart:async';
import 'dart:io';

/// A real web host on this computer that answers by path.
class MusicHost {
  MusicHost._(this._server) {
    unawaited(_server.forEach(_answer));
  }

  static Future<MusicHost> start() async =>
      MusicHost._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _server;

  /// What is at each path. Anything else is not found.
  final Map<String, String> files = {};

  /// Paths answered with a status instead of a file.
  final Map<String, int> statuses = {};

  String address(String path) => 'http://127.0.0.1:${_server.port}$path';

  Future<void> stop() => _server.close(force: true);

  Future<void> _answer(HttpRequest request) async {
    final file = files[request.uri.path];
    if (file == null) {
      request.response.statusCode =
          statuses[request.uri.path] ?? HttpStatus.notFound;
    } else {
      request.response.write(file);
    }
    await request.response.close();
  }
}
