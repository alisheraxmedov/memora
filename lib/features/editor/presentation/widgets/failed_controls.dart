import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/export_view_model.dart';

/// Says why the video was not saved and offers another try.
class FailedControls extends ConsumerWidget {
  const FailedControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failure = ref.watch(
      exportViewModelProvider.select((export) => export.failure),
    );
    final viewModel = ref.read(exportViewModelProvider.notifier);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            context.l10n.failedTitle,
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Text(
            failure?.text(context.l10n) ?? '',
            textAlign: TextAlign.center,
            overflow: TextOverflow.fade,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        PillButton.primary(
          label: context.l10n.tryAgain,
          onPressed: viewModel.start,
        ),
        const SizedBox(height: 6),
        PillButton.text(
          label: context.l10n.backToEdit,
          onPressed: viewModel.returnToEdit,
        ),
      ],
    );
  }
}
