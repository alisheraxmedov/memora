import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../viewmodels/overlays_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'choice_pill.dart';
import 'decor_photos.dart';
import 'overlay_prompts.dart';
import 'sheet_frame.dart';
import 'text_style_picker.dart';

/// Adds texts and icons to the photos and changes how a text looks.
class DecorSheet extends ConsumerWidget {
  const DecorSheet({super.key, required this.bottomInset});

  /// The space to leave under the last button.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watched for the rebuild: what is selected depends on both.
    ref
      ..watch(overlaysViewModelProvider)
      ..watch(photosViewModelProvider);
    final selected = ref.read(overlaysViewModelProvider.notifier).selected;
    return SheetFrame(
      title: context.l10n.textAndIcon,
      child: Column(
        children: [
          Expanded(
            child: selected == null || selected.isIcon
                ? const Center(child: DecorPhotos())
                : TextStylePicker(overlay: selected),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, bottomInset),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: ChoicePill(
                    label: context.l10n.addText,
                    onTap: () => askForNewText(context, ref),
                  ),
                ),
                Expanded(
                  child: ChoicePill(
                    label: context.l10n.addIcon,
                    onTap: () => askForNewIcon(context, ref),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
