import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/connection_status.dart';
import 'connection_view_model.dart';

final connectionNoticeViewModelProvider =
    NotifierProvider<ConnectionNoticeViewModel, ConnectionStatus?>(
      ConnectionNoticeViewModel.new,
    );

/// What the snackbar says about the internet: that it is gone or that it is
/// back. Null when there is nothing to say.
class ConnectionNoticeViewModel extends Notifier<ConnectionStatus?> {
  static const Duration offlineTime = Duration(seconds: 5);
  static const Duration onlineTime = Duration(milliseconds: 2500);

  Timer? _timer;

  @override
  ConnectionStatus? build() {
    ref
      ..onDispose(() => _timer?.cancel())
      ..listen(connectionViewModelProvider, (before, now) {
        // That the internet is there is news only after it was gone.
        final isNews =
            now == ConnectionStatus.offline ||
            before == ConnectionStatus.offline;
        if (isNews) _show(now);
      });
    return null;
  }

  void dismiss() {
    _timer?.cancel();
    state = null;
  }

  void _show(ConnectionStatus status) {
    _timer?.cancel();
    state = status;
    _timer = Timer(
      status == ConnectionStatus.offline ? offlineTime : onlineTime,
      () => state = null,
    );
  }
}
