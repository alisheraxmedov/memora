import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';

/// A soft light that slowly gets brighter and dimmer.
class PulsingGlow extends StatefulWidget {
  const PulsingGlow({super.key});

  @override
  State<PulsingGlow> createState() => _PulsingGlowState();
}

class _PulsingGlowState extends State<PulsingGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1850),
    );
    _opacity = _pulse
        .drive(CurveTween(curve: Curves.easeInOut))
        .drive(Tween(begin: 0.6, end: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.value = 0.5;
    } else {
      unawaited(_pulse.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final glow = Theme.of(context).extension<AppTokens>()!.glow;
    return IgnorePointer(
      child: RepaintBoundary(
        child: FadeTransition(
          opacity: _opacity,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: const OvalBorder(),
              gradient: RadialGradient(
                colors: [
                  glow.withValues(alpha: 0.65),
                  glow.withValues(alpha: 0.24),
                  glow.withValues(alpha: 0),
                ],
                stops: const [0, 0.53, 1],
                transform: const _FillBox(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stretches a round gradient to the whole box, so that it becomes an oval.
class _FillBox extends GradientTransform {
  const _FillBox();

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final center = bounds.center;
    final side = bounds.shortestSide;
    return Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..scaleByDouble(bounds.width / side, bounds.height / side, 1, 1)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
  }
}
