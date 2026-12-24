import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../core/constants/app_motion.dart';
import '../viewmodels/export_view_model.dart';
import 'editor_layout.dart';

/// The progress line around the photo. It turns red when the video fails.
class ExportRing extends ConsumerWidget {
  const ExportRing({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exportViewModelProvider);
    final colors = Theme.of(context).colorScheme;
    final hasFailed = state.failure != null;
    return TweenAnimationBuilder(
      tween: Tween(end: hasFailed ? 1.0 : state.progress),
      duration: AppMotion.of(context, AppMotion.fade),
      builder: (context, progress, _) => CircularProgressIndicator(
        value: progress,
        strokeWidth: EditorLayout.ringWidth,
        strokeAlign: BorderSide.strokeAlignInside,
        strokeCap: StrokeCap.round,
        color: hasFailed ? colors.error : colors.primary,
        backgroundColor: colors.surfaceContainerHighest,
        semanticsLabel: context.l10n.exportProgress,
      ),
    );
  }
}
