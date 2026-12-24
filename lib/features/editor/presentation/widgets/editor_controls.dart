import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_motion.dart';
import '../viewmodels/editor_stage.dart';
import '../viewmodels/editor_view_model.dart';
import 'animation_sheet.dart';
import 'decor_sheet.dart';
import 'done_controls.dart';
import 'edit_controls.dart';
import 'export_controls.dart';
import 'failed_controls.dart';
import 'filter_sheet.dart';
import 'frame_sheet.dart';
import 'home_intro.dart';
import 'music_sheet.dart';

/// What the person can do at the current stage.
class EditorControls extends ConsumerWidget {
  const EditorControls({super.key, required this.bottomInset});

  /// The space to leave under the last button.
  final double bottomInset;

  /// New controls rise by this part of their height as they appear.
  static final Tween<Offset> _rise = Tween(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(editorViewModelProvider);
    final page = EdgeInsets.fromLTRB(20, 0, 20, bottomInset);
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.morph),
      switchInCurve: AppMotion.morphCurve,
      // The old controls go at once; their place may have another size now.
      layoutBuilder: (current, _) => SizedBox.expand(child: current),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(position: animation.drive(_rise), child: child),
      ),
      child: KeyedSubtree(
        key: ValueKey(stage),
        child: switch (stage) {
          EditorStage.home => Padding(padding: page, child: const HomeIntro()),
          EditorStage.edit => Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: const EditControls(),
          ),
          EditorStage.music => const MusicSheet(),
          EditorStage.animation => const AnimationSheet(),
          EditorStage.filter => FilterSheet(bottomInset: bottomInset),
          EditorStage.frame => FrameSheet(bottomInset: bottomInset),
          EditorStage.decor => DecorSheet(bottomInset: bottomInset),
          EditorStage.exporting => Padding(
            padding: page,
            child: const ExportControls(),
          ),
          EditorStage.failed => Padding(
            padding: page,
            child: const FailedControls(),
          ),
          EditorStage.done => Padding(
            padding: page,
            child: const DoneControls(),
          ),
        },
      ),
    );
  }
}
