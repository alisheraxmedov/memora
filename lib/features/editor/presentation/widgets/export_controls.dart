import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/export_view_model.dart';

/// How far the video is, and the button that stops it.
class ExportControls extends ConsumerWidget {
  const ExportControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(exportViewModelProvider);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                Text(
                  '${(state.progress * 100).floor()}%',
                  style: theme.textTheme.displayMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.exportTitle,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  context.l10n.exportText,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        PillButton(
          label: context.l10n.cancel,
          onPressed: state.canCancel
              ? ref.read(exportViewModelProvider.notifier).cancel
              : null,
        ),
      ],
    );
  }
}
