import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/export_view_model.dart';

/// Says that the video is saved, and shares it or starts another one.
class DoneControls extends ConsumerWidget {
  const DoneControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(exportViewModelProvider.notifier);
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(Icons.check_rounded, color: theme.colorScheme.primary),
            Text(
              context.l10n.savedToGallery,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        PillButton.primary(
          label: context.l10n.share,
          onPressed: viewModel.share,
        ),
        PillButton.text(
          label: context.l10n.newVideo,
          onPressed: viewModel.startNewVideo,
        ),
      ],
    );
  }
}
