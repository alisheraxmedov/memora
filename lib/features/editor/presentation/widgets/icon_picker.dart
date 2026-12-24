import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/overlay_icons.dart';

/// All icons. Closes with the one that was tapped.
class IconPicker extends StatelessWidget {
  const IconPicker({super.key});

  static const double _iconSize = 32;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
          child: Text(
            context.l10n.chooseIcon,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        Flexible(
          child: GridView.count(
            shrinkWrap: true,
            crossAxisCount: 6,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              for (final icon in overlayIcons)
                Semantics(
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pop(context, icon),
                    child: Center(
                      child: Text(
                        icon,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: _iconSize),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
