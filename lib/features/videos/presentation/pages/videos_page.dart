import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_page.dart';
import '../../../../shared/widgets/message_view.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/videos_view_model.dart';
import '../widgets/video_grid.dart';

/// The videos made in this app.
class VideosPage extends ConsumerWidget {
  const VideosPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const VideosPage());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.myVideos,
      child: switch (ref.watch(videosViewModelProvider)) {
        AsyncValue(value: final state?) when state.isEmpty => MessageView(
          icon: Icons.video_library_outlined,
          title: l10n.videosEmptyTitle,
          text: l10n.videosEmptyText,
        ),
        AsyncValue(value: final state?) => VideoGrid(videos: state.videos),
        AsyncValue(:final error?) => MessageView(
          icon: Icons.error_outline_rounded,
          title: switch (error) {
            final AppFailure failure => failure.text(l10n),
            _ => l10n.failureUnexpected,
          },
          action: PillButton(
            label: l10n.tryAgain,
            onPressed: () => ref.invalidate(videosViewModelProvider),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
