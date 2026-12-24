import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// A word in a rounded box, to choose or to open something. In a row these
/// share the width equally, so a long word is made smaller to fit.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.fontFamily,
  });

  static const double height = 48;

  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  /// Shows the word in the letters it stands for.
  final String? fontFamily;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected
            ? theme.extension<AppTokens>()!.selected
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: fontFamily,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? colors.primary : colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
