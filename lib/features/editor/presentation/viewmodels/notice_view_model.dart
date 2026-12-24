import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';

final noticeViewModelProvider = NotifierProvider<NoticeViewModel, AppFailure?>(
  NoticeViewModel.new,
);

/// What went wrong just now, shown for a moment at the top of the screen.
class NoticeViewModel extends Notifier<AppFailure?> {
  static const Duration visibleTime = Duration(milliseconds: 3200);

  Timer? _timer;

  @override
  AppFailure? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(AppFailure failure) {
    _timer?.cancel();
    state = failure;
    _timer = Timer(visibleTime, () => state = null);
  }
}
