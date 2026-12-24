import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import 'overlay_frame.dart';
import 'overlay_handle.dart';
import 'overlay_outline_painter.dart';

/// The outline of the selected text or icon with a round handle at three of
/// its corners. The canvas around it takes the touches; the callbacks are for
/// screen readers.
class OverlayHandles extends StatelessWidget {
  const OverlayHandles({
    super.key,
    required this.frame,
    required this.onDelete,
    required this.onEdit,
  });

  static const double _size = 30;

  /// How far from the middle of a handle a finger still catches it.
  static const double touchRadius = 24;

  final OverlayFrame frame;
  final VoidCallback onDelete;

  /// Null when there is nothing to write, as in an icon.
  final VoidCallback? onEdit;

  /// The middle of every handle on a canvas of [size]. They never leave it,
  /// however large the text is.
  static Map<OverlayHandle, Offset> places(
    OverlayFrame frame,
    Size size, {
    required bool canEdit,
  }) {
    Offset inside(Offset corner) => Offset(
      corner.dx.clamp(_size / 2, size.width - _size / 2),
      corner.dy.clamp(_size / 2, size.height - _size / 2),
    );
    return {
      OverlayHandle.resize: inside(frame.bottomRight),
      OverlayHandle.delete: inside(frame.topLeft),
      if (canEdit) OverlayHandle.edit: inside(frame.topRight),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) => CustomPaint(
        painter: OverlayOutlinePainter(frame, colors.onSurface),
        child: Stack(
          children: [
            for (final MapEntry(key: handle, value: place) in places(
              frame,
              constraints.biggest,
              canEdit: onEdit != null,
            ).entries)
              Positioned.fromRect(
                key: ValueKey(handle),
                rect: Rect.fromCircle(center: place, radius: _size / 2),
                child: Semantics(
                  button: true,
                  label: switch (handle) {
                    OverlayHandle.delete => l10n.delete,
                    OverlayHandle.edit => l10n.editText,
                    OverlayHandle.resize => l10n.resizeAndTurn,
                  },
                  onTap: switch (handle) {
                    OverlayHandle.delete => onDelete,
                    OverlayHandle.edit => onEdit,
                    OverlayHandle.resize => null,
                  },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.inverseSurface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: colors.scrim, blurRadius: 6),
                      ],
                    ),
                    child: Icon(
                      switch (handle) {
                        OverlayHandle.delete => Icons.close_rounded,
                        OverlayHandle.edit => Icons.edit_rounded,
                        OverlayHandle.resize => Icons.sync_rounded,
                      },
                      size: 18,
                      color: colors.onInverseSurface,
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
