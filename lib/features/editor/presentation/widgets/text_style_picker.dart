import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/overlay_font.dart';
import '../../domain/entities/overlay_palette.dart';
import '../../domain/entities/photo_overlay.dart';
import '../l10n/font_text.dart';
import '../viewmodels/overlays_view_model.dart';
import 'choice_pill.dart';
import 'color_dot.dart';

/// The letters and the colours a text can have.
class TextStylePicker extends ConsumerWidget {
  const TextStylePicker({super.key, required this.overlay});

  static const EdgeInsets _margin = EdgeInsets.symmetric(horizontal: 20);

  /// The selected text.
  final PhotoOverlay overlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.read(overlaysViewModelProvider.notifier);
    final l10n = context.l10n;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Padding(
          padding: _margin,
          child: Row(
            spacing: 8,
            children: [
              for (final font in OverlayFont.values)
                Expanded(
                  child: ChoicePill(
                    label: font.label(l10n),
                    fontFamily: font.family,
                    isSelected: font == overlay.font,
                    onTap: () => viewModel.setFont(font),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: _margin,
          child: Row(
            children: [
              for (final (index, color) in overlayPalette.indexed)
                Expanded(
                  child: ColorDot(
                    color: Color(color),
                    label: l10n.textColor(index + 1),
                    isSelected: color == overlay.color,
                    onTap: () => viewModel.setColor(color),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
