import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/failure_text.dart';
import '../../../../l10n/l10n.dart';
import '../../../../core/constants/app_motion.dart';
import '../viewmodels/notice_view_model.dart';

class NoticeBanner extends ConsumerWidget {
  const NoticeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(noticeViewModelProvider);
    final theme = Theme.of(context);
    return IgnorePointer(
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.fade),
        child: notice == null
            ? const SizedBox.shrink()
            : Semantics(
                key: ValueKey(notice),
                liveRegion: true,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.inverseSurface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    notice.text(context.l10n),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onInverseSurface,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
