import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/message_view.dart';

/// Plays the video at [path] again and again. A tap pauses it.
class VideoPlayerView extends StatefulWidget {
  const VideoPlayerView({super.key, required this.path});

  final String path;

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView> {
  late final VideoPlayerController _player = VideoPlayerController.file(
    File(widget.path),
  );
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    super.dispose();
  }

  Future<void> _open() async {
    try {
      await _player.initialize();
      if (!mounted) return;
      await _player.setLooping(true);
      if (!mounted) return;
      await _player.play();
    } on Exception {
      if (mounted) setState(() => _hasFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_hasFailed) {
      return MessageView(
        icon: Icons.error_outline_rounded,
        title: context.l10n.videoUnplayable,
      );
    }
    final colors = Theme.of(context).colorScheme;
    return ValueListenableBuilder(
      valueListenable: _player,
      builder: (context, player, video) {
        if (!player.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: AspectRatio(
            aspectRatio: player.aspectRatio,
            child: Semantics(
              button: true,
              label: player.isPlaying ? context.l10n.pause : context.l10n.play,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: player.isPlaying ? _player.pause : _player.play,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      video!,
                      if (!player.isPlaying)
                        Center(
                          child: Icon(
                            Icons.play_arrow_rounded,
                            size: 72,
                            color: colors.onSurface,
                          ),
                        ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: VideoProgressIndicator(
                          _player,
                          allowScrubbing: true,
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                          colors: VideoProgressColors(
                            playedColor: colors.primary,
                            bufferedColor: Colors.transparent,
                            backgroundColor: colors.onSurface.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: VideoPlayer(_player),
    );
  }
}
