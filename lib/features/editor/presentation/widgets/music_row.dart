import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

class MusicRow extends StatelessWidget {
  const MusicRow({
    super.key,
    required this.name,
    required this.onTap,
    this.icon,
    this.detail,
    this.isSelected = false,
  });

  /// What the chosen track is doing; shown for that one only.
  final IconData? icon;
  final String name;
  final String? detail;
  final bool isSelected;
  final VoidCallback onTap;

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
            : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              spacing: 14,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (detail case final detail?)
                        Text(
                          detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (icon case final icon?) Icon(icon, color: colors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
