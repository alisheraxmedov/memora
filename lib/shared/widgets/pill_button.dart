import 'package:material_ui/material_ui.dart';

/// A rounded text button. [PillButton.primary] is the main action of a page,
/// [PillButton.text] the quietest one.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
  }) : _kind = _PillKind.secondary;

  const PillButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
  }) : _kind = _PillKind.primary;

  const PillButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.style,
  }) : _kind = _PillKind.text;

  /// The height of a button across the page.
  static const double height = 58;

  final String label;
  final VoidCallback? onPressed;

  /// Overrides the looks where a button differs from the others.
  final ButtonStyle? style;
  final _PillKind _kind;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (_kind) {
      _PillKind.primary => (colors.primary, colors.onPrimary),
      _PillKind.secondary => (colors.surfaceContainerHighest, colors.onSurface),
      _PillKind.text => (Colors.transparent, colors.primary),
    };
    final base = FilledButton.styleFrom(
      minimumSize: const Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: const StadiumBorder(),
      textStyle: Theme.of(context).textTheme.labelLarge,
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: colors.surfaceContainerHighest,
      disabledForegroundColor: colors.onSurfaceVariant,
    );
    return FilledButton(
      style: style?.merge(base) ?? base,
      onPressed: onPressed,
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

enum _PillKind { primary, secondary, text }
