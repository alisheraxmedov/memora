import 'package:material_ui/material_ui.dart';

/// The play sign and the progress line over the preview.
class PreviewControls extends StatelessWidget {
  const PreviewControls({
    super.key,
    required this.position,
    required this.isPlaying,
  });

  /// From 0 to 1.
  final Animation<double> position;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        if (!isPlaying)
          Center(
            child: CircleAvatar(
              radius: 32,
              backgroundColor: colors.surfaceContainer,
              foregroundColor: colors.onSurface,
              child: const Icon(Icons.play_arrow_rounded, size: 36),
            ),
          ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 14,
          child: ExcludeSemantics(
            child: AnimatedBuilder(
              animation: position,
              builder: (context, _) => LinearProgressIndicator(
                value: position.value,
                minHeight: 3,
                borderRadius: BorderRadius.circular(2),
                color: Colors.white,
                backgroundColor: colors.surface.withValues(alpha: 0.4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
