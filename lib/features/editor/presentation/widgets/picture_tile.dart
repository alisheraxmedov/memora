import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'selection_ring.dart';

/// A picture to choose with its name under it.
class PictureTile extends StatelessWidget {
  const PictureTile({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.child,
  });

  /// The name does not grow beyond this, or it would not fit under a picture.
  static const double _maxTextScale = 1.3;
  static const double _radius = 14;

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        child: Column(
          spacing: 7,
          children: [
            Expanded(
              child: SelectionRing(
                isSelected: isSelected,
                radius: _radius,
                background: colors.surfaceContainer,
                child: SizedBox.expand(child: RepaintBoundary(child: child)),
              ),
            ),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: _maxTextScale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isSelected ? colors.primary : colors.onSurface,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
