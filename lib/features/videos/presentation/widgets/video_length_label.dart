import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/clock_text.dart';

/// The length of a video as minutes and seconds.
class VideoLengthLabel extends StatelessWidget {
  const VideoLengthLabel({super.key, required this.length});

  final Duration length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.scrim,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          length.clock,
          style: theme.textTheme.labelMedium?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
