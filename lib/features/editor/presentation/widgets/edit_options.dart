import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/editor_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'choice_pill.dart';
import 'overlay_prompts.dart';

/// Everything that can be added to the video, always in the same place.
class EditOptions extends ConsumerWidget {
  const EditOptions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final editor = ref.read(editorViewModelProvider.notifier);

    void decorate(Future<void> Function(BuildContext, WidgetRef) ask) {
      if (ref.read(photosViewModelProvider).isEmpty) return;
      editor.openDecor();
      ask(context, ref);
    }

    final rows = [
      [
        (l10n.text, () => decorate(askForNewText)),
        (l10n.icon, () => decorate(askForNewIcon)),
        (l10n.music, editor.openMusic),
      ],
      [
        (l10n.filter, editor.openFilter),
        (l10n.frame, editor.openFrame),
        (l10n.animation, editor.openAnimation),
      ],
    ];
    return Column(
      spacing: 8,
      children: [
        for (final row in rows)
          Row(
            spacing: 8,
            children: [
              for (final (label, onTap) in row)
                Expanded(
                  child: ChoicePill(label: label, onTap: onTap),
                ),
            ],
          ),
      ],
    );
  }
}
