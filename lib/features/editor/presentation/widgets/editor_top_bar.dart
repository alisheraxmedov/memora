import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../videos/presentation/pages/videos_page.dart';
import '../viewmodels/editor_stage.dart';
import '../viewmodels/editor_view_model.dart';

class EditorTopBar extends ConsumerWidget {
  const EditorTopBar({super.key, required this.onBack});

  static const double height = 48;

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stage = ref.watch(editorViewModelProvider);
    final isHome = stage == EditorStage.home;
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (stage == EditorStage.edit)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                tooltip: context.l10n.back,
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: onBack,
              ),
            ),
          if (isHome)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  IconButton(
                    tooltip: context.l10n.myVideos,
                    icon: const Icon(Icons.video_library_outlined),
                    onPressed: () =>
                        Navigator.push(context, VideosPage.route()),
                  ),
                  IconButton(
                    tooltip: context.l10n.profile,
                    icon: const Icon(Icons.person_outline_rounded),
                    onPressed: () =>
                        Navigator.push(context, ProfilePage.route()),
                  ),
                ],
              ),
            ),
          Align(
            alignment: isHome
                ? AlignmentDirectional.centerStart
                : Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Semantics(
                header: true,
                child: Text(
                  switch (stage) {
                    EditorStage.home => 'Memora',
                    EditorStage.edit ||
                    EditorStage.music ||
                    EditorStage.animation ||
                    EditorStage.filter ||
                    EditorStage.frame ||
                    EditorStage.decor => context.l10n.newVideo,
                    // The page itself says these.
                    EditorStage.exporting || EditorStage.failed => '',
                    EditorStage.done => context.l10n.videoReady,
                  },
                  style: isHome
                      ? theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        )
                      : theme.textTheme.titleMedium,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
