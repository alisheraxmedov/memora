import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/music_track.dart';
import '../viewmodels/music_view_model.dart';
import 'choice_pill.dart';
import 'online_music.dart';
import 'sheet_frame.dart';
import 'track_row.dart';

/// Music from the phone and from the internet.
class MusicSheet extends ConsumerWidget {
  const MusicSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneTrack = ref.watch(
      musicViewModelProvider.select((music) => music.phoneTrack),
    );
    return SheetFrame(
      title: context.l10n.music,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          10,
          0,
          10,
          14 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: ChoicePill(
              label: context.l10n.musicFromPhone,
              onTap: ref.read(musicViewModelProvider.notifier).pickFromPhone,
            ),
          ),
          if (phoneTrack != null) TrackRow(track: phoneTrack),
          const TrackRow(track: MusicTrack.silent),
          const OnlineMusic(),
        ],
      ),
    );
  }
}
