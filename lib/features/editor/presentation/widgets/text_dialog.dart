import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';

/// Takes the words of a text. Closes with them, or with null when there are
/// none.
class TextDialog extends StatefulWidget {
  const TextDialog({super.key, required this.text});

  /// The words to start with.
  final String text;

  @override
  State<TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<TextDialog> {
  static const int _maxLength = 80;

  late final TextEditingController _text = TextEditingController(
    text: widget.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _text.text.trim();
    Navigator.pop(context, text.isEmpty ? null : text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Dialog(
      backgroundColor: colors.surfaceContainerHigh,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 1,
              maxLines: 3,
              maxLength: _maxLength,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.sentences,
              style: theme.textTheme.titleLarge,
              decoration: InputDecoration(
                hintText: context.l10n.textFieldHint,
                counterText: '',
                filled: true,
                fillColor: colors.surfaceContainer,
                contentPadding: const EdgeInsets.all(18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: PillButton.text(
                    label: context.l10n.cancel,
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: PillButton.primary(
                    label: context.l10n.done,
                    onPressed: _submit,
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
