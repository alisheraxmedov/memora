import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/photo_overlay.dart';
import '../viewmodels/overlays_view_model.dart';
import 'icon_picker.dart';
import 'text_dialog.dart';

// The view model is read before the wait: the button that asked may be gone by
// the time the person answers.

/// Asks for a text and puts it on the selected photo.
Future<void> askForNewText(BuildContext context, WidgetRef ref) async {
  final overlays = ref.read(overlaysViewModelProvider.notifier);
  final text = await _askForText(context, '');
  if (text != null) overlays.addText(text);
}

/// Asks for another wording of [overlay], the selected text.
Future<void> askForOtherText(
  BuildContext context,
  WidgetRef ref,
  PhotoOverlay overlay,
) async {
  final overlays = ref.read(overlaysViewModelProvider.notifier);
  final text = await _askForText(context, overlay.content);
  if (text != null) overlays.setText(text);
}

/// Asks for an icon and puts it on the selected photo.
Future<void> askForNewIcon(BuildContext context, WidgetRef ref) async {
  final overlays = ref.read(overlaysViewModelProvider.notifier);
  final icon = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
    barrierColor: Theme.of(context).colorScheme.scrim,
    isScrollControlled: true,
    builder: (_) => const IconPicker(),
  );
  if (icon != null) overlays.addIcon(icon);
}

Future<String?> _askForText(BuildContext context, String text) =>
    showDialog<String>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => TextDialog(text: text),
    );
