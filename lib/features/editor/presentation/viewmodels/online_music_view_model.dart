import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../../connection/presentation/viewmodels/connection_view_model.dart';
import '../../domain/entities/music_track.dart';
import '../../editor_providers.dart';

final onlineMusicViewModelProvider =
    AsyncNotifierProvider<OnlineMusicViewModel, List<MusicTrack>>(
      OnlineMusicViewModel.new,
      retry: (_, _) => null,
    );

/// The list of music on the internet, read when it is first shown.
class OnlineMusicViewModel extends AsyncNotifier<List<MusicTrack>> {
  @override
  Future<List<MusicTrack>> build() async {
    ref.onInternetReturn(() {
      if (state.hasError) tryAgain();
    });
    switch (await ref.watch(onlineMusicRepositoryProvider).tracks()) {
      case Ok(:final value):
        return value;
      case Error(:final error):
        if (error is NoInternetFailure && ref.mounted) {
          // Tells the whole app at once, not only this list.
          unawaited(ref.read(connectionViewModelProvider.notifier).check());
        }
        throw error;
    }
  }

  void tryAgain() => ref.invalidateSelf();
}
