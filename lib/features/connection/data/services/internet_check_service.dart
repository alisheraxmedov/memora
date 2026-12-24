import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Asks two well-known hosts whether they answer. Nothing about the person is
/// sent. One answer is enough, so one host that is down does no harm.
interface class InternetCheckService {
  InternetCheckService() : this.on(_defaultConnection());

  InternetCheckService.on(this._connection);

  /// How soon a lost connection is noticed.
  static const Duration onlineInterval = Duration(seconds: 3);

  /// How soon a connection that is back is noticed.
  static const Duration offlineInterval = Duration(seconds: 2);

  static const Duration _patience = Duration(seconds: 4);

  final InternetConnection _connection;

  Stream<bool> watch() => _connection.onStatusChange.map((status) {
    final isOnline = status == InternetStatus.connected;
    _connection.setIntervalAndResetTimer(
      isOnline ? onlineInterval : offlineInterval,
    );
    return isOnline;
  });

  Future<bool> isOnline() => _connection.hasInternetAccess;

  Future<void> dispose() => _connection.dispose();

  static InternetConnection _defaultConnection() =>
      InternetConnection.createInstance(
        checkInterval: onlineInterval,
        useDefaultOptions: false,
        customCheckOptions: [
          for (final address in [
            'https://one.one.one.one',
            'https://captive.apple.com/internet-check',
          ])
            InternetCheckOption(uri: Uri.parse(address), timeout: _patience),
        ],
      );
}
