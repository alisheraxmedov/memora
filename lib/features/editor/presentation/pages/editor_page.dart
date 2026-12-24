import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_motion.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../viewmodels/editor_stage.dart';
import '../viewmodels/editor_view_model.dart';
import '../viewmodels/export_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import '../viewmodels/playback_hold.dart';
import '../viewmodels/playback_view_model.dart';
import '../viewmodels/preview_music_controller.dart';
import '../widgets/decor_canvas.dart';
import '../widgets/decor_picture.dart';
import '../widgets/editor_controls.dart';
import '../widgets/editor_glow.dart';
import '../widgets/editor_layout.dart';
import '../widgets/editor_top_bar.dart';
import '../widgets/export_ring.dart';
import '../widgets/notice_banner.dart';
import '../widgets/photo_mover.dart';
import '../widgets/preview_player.dart';

/// The whole app: one page whose parts move from stage to stage.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({super.key});

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  late final AppLifecycleListener _lifecycle;

  PlaybackViewModel get _playback =>
      ref.read(playbackViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _playback.hold(PlaybackHold.background),
      onShow: () => _playback.release(PlaybackHold.background),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(photosViewModelProvider.notifier).recoverLost());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _playback.startsByItself = !MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _goBack() {
    final editor = ref.read(editorViewModelProvider.notifier);
    switch (ref.read(editorViewModelProvider)) {
      case EditorStage.home:
        break; // The system closes the app.
      case EditorStage.edit:
        unawaited(_leave());
      case EditorStage.music ||
          EditorStage.animation ||
          EditorStage.filter ||
          EditorStage.frame ||
          EditorStage.decor:
        editor.showEdit();
      case EditorStage.exporting:
        break; // Only its own button stops a video that is being made.
      case EditorStage.failed:
        ref.read(exportViewModelProvider.notifier).returnToEdit();
      case EditorStage.done:
        ref.read(exportViewModelProvider.notifier).startNewVideo();
    }
  }

  Future<void> _leave() async {
    final hasPhotos = !ref.read(photosViewModelProvider).isEmpty;
    var isLeaving = true;
    if (hasPhotos) {
      _playback.hold(PlaybackHold.dialog);
      isLeaving = await askToConfirm(
        context,
        title: context.l10n.leaveTitle,
        text: context.l10n.leaveText,
        confirmLabel: context.l10n.leave,
        cancelLabel: context.l10n.stay,
      );
      if (!mounted) return;
      _playback.release(PlaybackHold.dialog);
    }
    if (isLeaving) ref.read(editorViewModelProvider.notifier).goHome();
  }

  @override
  Widget build(BuildContext context) {
    // Keeps the music following the preview while this page is open.
    ref.watch(previewMusicControllerProvider);
    final stage = ref.watch(editorViewModelProvider);
    final isHome = stage == EditorStage.home;
    final layout = EditorLayout(
      stage: stage,
      screen: MediaQuery.sizeOf(context),
      safeArea: MediaQuery.viewPaddingOf(context),
    );
    final morph = AppMotion.of(context, AppMotion.morph);
    return PopScope(
      canPop: isHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        // The keyboard is for a dialog; the page stays where it is.
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            EditorGlow(stage: stage),
            AnimatedPositioned.fromRect(
              rect: layout.preview,
              duration: morph,
              curve: AppMotion.morphCurve,
              child: AnimatedOpacity(
                opacity: isHome ? 0 : 1,
                duration: morph,
                child: IgnorePointer(
                  ignoring: isHome,
                  child: ExcludeSemantics(
                    excluding: isHome,
                    child: AnimatedContainer(
                      duration: morph,
                      curve: AppMotion.morphCurve,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          layout.previewRadius,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const PreviewPlayer(),
                          if (stage == EditorStage.frame) const PhotoMover(),
                          if (stage == EditorStage.decor) const DecorPicture(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (stage == EditorStage.decor)
              Positioned.fromRect(
                rect: layout.canvas,
                child: DecorCanvas(
                  photo: layout.preview.shift(-layout.canvas.topLeft),
                ),
              ),
            Positioned.fromRect(
              rect: layout.ring,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: layout.hasRing ? 1 : 0,
                  duration: morph,
                  child: ExcludeSemantics(
                    excluding: !layout.hasRing,
                    child: const ExportRing(),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              right: 12,
              top: layout.topBarTop,
              child: EditorTopBar(onBack: _goBack),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: layout.controlsHeight,
              child: EditorControls(bottomInset: layout.bottomInset),
            ),
            Positioned(
              left: 24,
              right: 24,
              top: layout.topBarTop + 4,
              child: const NoticeBanner(),
            ),
          ],
        ),
      ),
    );
  }
}
