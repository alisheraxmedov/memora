import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/photo_look.dart';

/// Makes the photo darker to the left and brighter to the right.
class BrightnessSlider extends StatelessWidget {
  const BrightnessSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final void Function(int value) onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Icon(
            Icons.light_mode_outlined,
            size: 22,
            color: colors.onSurfaceVariant,
          ),
          Expanded(
            child: Slider(
              value: value.toDouble(),
              min: -PhotoLook.maxBrightness.toDouble(),
              max: PhotoLook.maxBrightness.toDouble(),
              semanticFormatterCallback: (value) =>
                  '${context.l10n.brightness} ${value.round()}',
              onChanged: (next) {
                final rounded = next.round();
                if (rounded == value) return;
                if (rounded == 0) unawaited(HapticFeedback.lightImpact());
                onChanged(rounded);
              },
            ),
          ),
          SizedBox(
            width: 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value > 0 ? '+$value' : '$value',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
