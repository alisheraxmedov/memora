import 'dart:io';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/saved_video.dart';
import 'video_length_label.dart';

/// The first picture of a video, how long it is and when it was made.
class VideoTile extends StatelessWidget {
  const VideoTile({super.key, required this.video, required this.onTap});

  /// Enough for a tile on any phone.
  static const int _decodeWidth = 324;

  final SavedVideo video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ColoredBox(
                  color: colors.surfaceContainerHigh,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(video.thumbnailPath),
                        fit: BoxFit.cover,
                        cacheWidth: _decodeWidth,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.movie_outlined),
                      ),
                      Align(
                        alignment: AlignmentDirectional.bottomEnd,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: VideoLengthLabel(length: video.length),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              DateFormat.MMMd(context.l10n.localeName)
                  .add_Hm()
                  .format(video.createdAt),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
