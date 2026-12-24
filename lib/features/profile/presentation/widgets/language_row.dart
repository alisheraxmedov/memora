import 'package:material_ui/material_ui.dart';

/// A language to choose.
class LanguageRow extends StatelessWidget {
  const LanguageRow({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isSelected ? colors.primary : colors.onSurface,
                  ),
                ),
              ),
              Icon(
                Icons.check_rounded,
                color: isSelected ? colors.primary : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
