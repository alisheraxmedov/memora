import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import 'pill_button.dart';

/// Asks before something is lost. Closes with true to go on.
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.text,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final String text;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Dialog(
      backgroundColor: colors.surfaceContainerHigh,
      insetPadding: const EdgeInsets.symmetric(horizontal: 34),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 26, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: PillButton(
                    label: confirmLabel,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                      backgroundColor: theme
                          .extension<AppTokens>()!
                          .dialogAction,
                      foregroundColor: colors.error,
                    ),
                    onPressed: () => Navigator.pop(context, true),
                  ),
                ),
                Expanded(
                  child: PillButton.primary(
                    label: cancelLabel,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: () => Navigator.pop(context, false),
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
