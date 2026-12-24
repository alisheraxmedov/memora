import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../viewmodels/online_music_view_model.dart';
import 'choice_pill.dart';
import 'track_row.dart';

/// The music on the internet. It takes no room while there is none.
class OnlineMusic extends ConsumerWidget {
  const OnlineMusic({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final hint = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final music = ref.watch(onlineMusicViewModelProvider);
    if (music.value?.isEmpty ?? false) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 8),
          child: Text(l10n.musicOnline, style: hint),
        ),
        ...switch (music) {
          AsyncValue(isLoading: true) => const [
            Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          AsyncError(:final error) => [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Text(
                (error is AppFailure ? error : const UnexpectedFailure()).text(
                  l10n,
                ),
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: ChoicePill(
                label: l10n.tryAgain,
                onTap: ref.read(onlineMusicViewModelProvider.notifier).tryAgain,
              ),
            ),
          ],
          AsyncValue(:final value) => [
            for (final track in value ?? const [])
              TrackRow(key: ValueKey(track.path), track: track),
          ],
        },
      ],
    );
  }
}
