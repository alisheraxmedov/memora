import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/clock_text.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/music_track.dart';
import '../l10n/track_text.dart';
import '../viewmodels/music_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/playback_view_model.dart';
import 'music_row.dart';

/// A track to choose. The chosen one shows whether it is heard now.
class TrackRow extends ConsumerWidget {
  const TrackRow({super.key, required this.track});

  final MusicTrack track;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final music = ref.watch(musicViewModelProvider);
    final video = ref.watch(
      photosViewModelProvider.select((photos) => photos.videoLength),
    );
    final isSelected = music.track == track;
    final isPlaying = ref.watch(
      playbackViewModelProvider.select((playback) => playback.isPlaying),
    );
    return MusicRow(
      name: track.title(context.l10n),
      // A short track is played again until the video ends.
      detail: isSelected && music.repeatsIn(video)
          ? context.l10n.musicRepeats(music.length!.clock)
          : track.subtitle(context.l10n),
      icon: !isSelected
          ? null
          : isPlaying && !track.isSilent
          ? Icons.graphic_eq_rounded
          : Icons.check_rounded,
      isSelected: isSelected,
      onTap: () => ref.read(musicViewModelProvider.notifier).select(track),
    );
  }
}
