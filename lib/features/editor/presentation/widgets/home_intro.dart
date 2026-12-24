import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../viewmodels/photos_view_model.dart';
import 'sample_photos.dart';

/// Says what the app does and starts a new video.
class HomeIntro extends ConsumerWidget {
  const HomeIntro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Expanded(child: Center(child: SamplePhotos())),
        const SizedBox(height: 16),
        Text(context.l10n.homeTitle, style: theme.textTheme.displaySmall),
        const SizedBox(height: 10),
        Text(
          context.l10n.homeText,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        PillButton.primary(
          label: context.l10n.pickPhotos,
          onPressed: ref.read(photosViewModelProvider.notifier).pick,
        ),
      ],
    );
  }
}
