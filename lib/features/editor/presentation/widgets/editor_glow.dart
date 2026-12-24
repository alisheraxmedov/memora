import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_motion.dart';
import '../viewmodels/editor_stage.dart';
import 'pulsing_glow.dart';

/// The light under the home screen, or behind a video that is being made.
class EditorGlow extends StatelessWidget {
  const EditorGlow({super.key, required this.stage});

  final EditorStage stage;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      return AnimatedSwitcher(
        duration: AppMotion.of(context, AppMotion.morph),
        child: switch (stage) {
          EditorStage.home => _GlowBox(
            key: const ValueKey(EditorStage.home),
            size: size,
            top: size.height * 0.5,
            height: size.height * 0.74,
          ),
          EditorStage.exporting => _GlowBox(
            key: const ValueKey(EditorStage.exporting),
            size: size,
            top: size.height * 0.03,
            height: size.height * 0.66,
          ),
          _ => const SizedBox.shrink(),
        },
      );
    },
  );
}

class _GlowBox extends StatelessWidget {
  const _GlowBox({
    super.key,
    required this.size,
    required this.top,
    required this.height,
  });

  final Size size;
  final double top;
  final double height;

  @override
  Widget build(BuildContext context) {
    final overhang = size.width * 0.32;
    return SizedBox.fromSize(
      size: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -overhang,
            right: -overhang,
            top: top,
            height: height,
            child: const PulsingGlow(),
          ),
        ],
      ),
    );
  }
}
