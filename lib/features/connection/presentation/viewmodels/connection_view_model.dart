import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../connection_providers.dart';
import '../../domain/entities/connection_status.dart';

final connectionViewModelProvider =
    NotifierProvider<ConnectionViewModel, ConnectionStatus>(
      ConnectionViewModel.new,
    );

/// Follows the internet connection while the app is on screen.
class ConnectionViewModel extends Notifier<ConnectionStatus> {
  StreamSubscription<bool>? _watching;

  @override
  ConnectionStatus build() {
    ref.onDispose(pause);
    return ConnectionStatus.unknown;
  }

  /// Starts to follow, with a check right away.
  void resume() =>
      _watching ??= ref.read(connectionRepositoryProvider).watch().listen(_set);

  /// Stops, so that nothing is sent while the app is in the background.
  void pause() {
    unawaited(_watching?.cancel());
    _watching = null;
  }

  /// Checks right now, for when something on the internet did not work.
  Future<bool> check() async {
    final isOnline = await ref.read(connectionRepositoryProvider).isOnline();
    if (ref.mounted) _set(isOnline);
    return isOnline;
  }

  void _set(bool isOnline) =>
      state = isOnline ? ConnectionStatus.online : ConnectionStatus.offline;
}

extension InternetReturn on Ref {
  /// Runs [action] each time the internet is back after it was gone.
  void onInternetReturn(void Function() action) =>
      listen(connectionViewModelProvider, (before, now) {
        if (before == ConnectionStatus.offline &&
            now == ConnectionStatus.online) {
          action();
        }
      });
}
