import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_hold.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_state.dart';
import 'package:memora/features/editor/presentation/viewmodels/playback_view_model.dart';
import 'package:memora/features/editor/presentation/viewmodels/preview_running_provider.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('PlaybackViewModel', () {
    late EditorFakes fakes;
    late ProviderContainer container;
    late PlaybackViewModel viewModel;

    PlaybackState state() => container.read(playbackViewModelProvider);

    setUp(() {
      fakes = EditorFakes();
      container = fakes.container();
      viewModel = container.read(playbackViewModelProvider.notifier);
    });

    test('should wait for a tap when the phone asks for less motion', () {
      // Act
      viewModel
        ..startsByItself = false
        ..restart();

      // Assert
      expect(state().isPlaying, isFalse);
    });

    test('should move the music only when the preview loops', () {
      // Act
      viewModel
        ..seek(const Duration(seconds: 4))
        ..onPreviewLooped();

      // Assert
      expect(state().previewSeek?.position, const Duration(seconds: 4));
      expect(state().musicSeek?.position, Duration.zero);
    });

    test('should wait until every hold is released', () async {
      // Arrange
      await fakes.pickPhotos(container, 2);
      viewModel
        ..hold(PlaybackHold.dialog)
        ..hold(PlaybackHold.background)
        ..release(PlaybackHold.background);
      final whileDialogIsOpen = container.read(previewRunningProvider);

      // Act
      viewModel.release(PlaybackHold.dialog);

      // Assert
      expect(whileDialogIsOpen, isFalse);
      expect(container.read(previewRunningProvider), isTrue);
    });
  });
}
