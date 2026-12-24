import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/result.dart';
import '../../domain/entities/saved_video.dart';
import '../../videos_providers.dart';
import 'videos_state.dart';

/// Read again every time a page that shows the videos opens, because a new one
/// may have been made since.
final videosViewModelProvider =
    AsyncNotifierProvider.autoDispose<VideosViewModel, VideosState>(
      VideosViewModel.new,
      retry: (_, _) => null,
    );

/// The videos made in this app.
class VideosViewModel extends AsyncNotifier<VideosState> {
  @override
  Future<VideosState> build() async =>
      switch (await ref.watch(savedVideoRepositoryProvider).all()) {
        Ok(:final value) => VideosState(value),
        Error(:final error) => throw error,
      };

  /// Null when [video] is gone.
  Future<AppFailure?> delete(SavedVideo video) async {
    final result = await ref.read(savedVideoRepositoryProvider).delete(video);
    if (!ref.mounted) return null;
    switch (result) {
      case Ok():
        state = AsyncData(
          VideosState([
            for (final other in state.value?.videos ?? const <SavedVideo>[])
              if (other.path != video.path) other,
          ]),
        );
        return null;
      case Error(:final error):
        return error;
    }
  }

  /// Null when the share sheet was opened.
  Future<AppFailure?> share(SavedVideo video) async =>
      switch (await ref.read(savedVideoRepositoryProvider).share(video)) {
        Ok() => null,
        Error(:final error) => error,
      };
}
