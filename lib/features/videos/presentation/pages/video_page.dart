import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/failure_snack_bar.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../../domain/entities/saved_video.dart';
import '../viewmodels/videos_view_model.dart';
import '../widgets/video_player_view.dart';

/// Plays one video, shares it or deletes it.
class VideoPage extends ConsumerWidget {
  const VideoPage({super.key, required this.video});

  static Route<void> route(SavedVideo video) =>
      MaterialPageRoute(builder: (_) => VideoPage(video: video));

  final SavedVideo video;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final failure = await ref
        .read(videosViewModelProvider.notifier)
        .share(video);
    if (failure != null && context.mounted) showFailure(context, failure);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final isSure = await showDialog<bool>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => ConfirmDialog(
        title: l10n.deleteVideoTitle,
        text: l10n.deleteVideoText,
        confirmLabel: l10n.delete,
        cancelLabel: l10n.keep,
      ),
    );
    if (isSure != true || !context.mounted) return;
    final failure = await ref
        .read(videosViewModelProvider.notifier)
        .delete(video);
    if (!context.mounted) return;
    if (failure == null) {
      Navigator.pop(context);
    } else {
      showFailure(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the list alive while its video is open.
    ref.watch(videosViewModelProvider.select((_) => null));
    final l10n = context.l10n;
    return AppPage(
      title: l10n.myVideos,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          children: [
            Expanded(child: VideoPlayerView(path: video.path)),
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: PillButton.primary(
                    label: l10n.share,
                    onPressed: () => _share(context, ref),
                  ),
                ),
                Expanded(
                  child: PillButton(
                    label: l10n.delete,
                    onPressed: () => _delete(context, ref),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
