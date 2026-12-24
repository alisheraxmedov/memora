import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import 'pill_button.dart';

/// Shows a [ConfirmDialog]. True only when the person chose to go on.
Future<bool> askToConfirm(
  BuildContext context, {
  required String title,
  required String text,
  required String confirmLabel,
  required String cancelLabel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        text: text,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
    ) ??
    false;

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
      insetPadding: const EdgeInsets.symmetric(horizontal: 34),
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
