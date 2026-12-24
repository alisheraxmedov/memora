import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/slide.dart';
import '../../domain/entities/slideshow_timeline.dart';
import '../../drawing/frames/frame_art.dart';
import '../viewmodels/editor_view_model.dart';
import '../viewmodels/photos_state.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/playback_view_model.dart';
import '../viewmodels/preview_running_provider.dart';
import '../viewmodels/seek_request.dart';
import '../viewmodels/slideshow_provider.dart';
import 'photo_image.dart';
import 'preview_controls.dart';
import 'slideshow_view.dart';

/// The video before it is made. A tap plays or pauses it.
class PreviewPlayer extends ConsumerStatefulWidget {
  const PreviewPlayer({super.key});

  @override
  ConsumerState<PreviewPlayer> createState() => _PreviewPlayerState();
}

class _PreviewPlayerState extends ConsumerState<PreviewPlayer>
    with SingleTickerProviderStateMixin {
  /// Runs from 0 to 1 over the whole video.
  late final AnimationController _position;

  @override
  void initState() {
    super.initState();
    _position = AnimationController(
      vsync: this,
      duration: SlideshowTimeline.slot,
      // The video keeps its pace; less motion only stops it from starting by
      // itself.
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_onStatus);
    _setCount(ref.read(photosViewModelProvider).photos.length);
    ref
      ..listenManual(photosViewModelProvider, _onPhotos)
      ..listenManual<SeekRequest?>(
        playbackViewModelProvider.select((playback) => playback.previewSeek),
        _onSeek,
      )
      ..listenManual(
        previewRunningProvider,
        (_, isRunning) => _setRunning(isRunning),
        fireImmediately: true,
      );
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _setRunning(bool isRunning) {
    if (isRunning) {
      unawaited(_position.forward());
    } else {
      _position.stop();
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    ref.read(playbackViewModelProvider.notifier).onPreviewLooped();
    unawaited(_position.forward(from: 0));
  }

  void _onPhotos(PhotosState? previous, PhotosState next) {
    if (previous?.photos.length != next.photos.length) {
      _setCount(next.photos.length);
    }
  }

  /// Changes how long the video is and stays at the same moment of it.
  void _setCount(int count) {
    if (count == 0) return;
    final elapsed = _position.duration! * _position.value;
    _position.duration = SlideshowTimeline.lengthOf(count);
    _moveTo(elapsed);
  }

  void _onSeek(SeekRequest? previous, SeekRequest? next) {
    if (next != null) _moveTo(next.position);
  }

  void _moveTo(Duration elapsed) {
    final total = _position.duration!;
    // Setting the value also stops the controller.
    _position.value = elapsed < total
        ? elapsed.inMicroseconds / total.inMicroseconds
        : 0;
    if (ref.read(previewRunningProvider)) unawaited(_position.forward());
  }

  /// Decodes the next photo while this one is shown, so that it is ready.
  void _loadNext(List<Slide> slides, int index) {
    final next = slides[(index + 1) % slides.length];
    final art = FrameArt.of(next.frame, next.caption);
    for (final height in [
      PhotoImage.previewHeight,
      if (art?.hasBackdrop ?? false) FrameArt.backdropHeight,
    ]) {
      unawaited(
        precacheImage(
          PhotoImage.provider(next.path, height),
          context,
          onError: (_, _) {}, // PhotoImage shows that it cannot be read.
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slideshow = ref.watch(slideshowProvider);
    final isPlaying = ref.watch(
      playbackViewModelProvider.select((playback) => playback.isPlaying),
    );
    final hasControls = ref.watch(
      editorViewModelProvider.select((stage) => stage.hasPreview),
    );
    final mayBeCovered = ref.watch(
      editorViewModelProvider.select((stage) => !stage.isAboutLooks),
    );
    final colors = Theme.of(context).colorScheme;
    if (slideshow.isEmpty) {
      return ColoredBox(color: colors.surfaceContainerHigh);
    }
    final timeline = slideshow.timeline;
    var loaded = -1;
    return Semantics(
      button: true,
      label: isPlaying ? context.l10n.pause : context.l10n.play,
      child: GestureDetector(
        onTap: hasControls
            ? ref.read(playbackViewModelProvider.notifier).toggle
            : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: _position,
                builder: (context, _) {
                  final moment = timeline.at(timeline.total * _position.value);
                  if (loaded != moment.index) {
                    loaded = moment.index;
                    ref.read(playbackViewModelProvider.notifier).shownPhoto =
                        moment.index;
                    _loadNext(slideshow.slides, moment.index);
                  }
                  return SlideshowView(
                    slideshow: slideshow,
                    moment: moment,
                    decodeHeight: PhotoImage.previewHeight,
                  );
                },
              ),
            ),
            if (hasControls && mayBeCovered)
              PreviewControls(position: _position, isPlaying: isPlaying),
          ],
        ),
      ),
    );
  }
}
