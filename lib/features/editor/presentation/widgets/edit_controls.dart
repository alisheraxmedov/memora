import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/pill_button.dart';
import '../../domain/entities/video_project.dart';
import '../viewmodels/export_view_model.dart';
import '../viewmodels/photos_view_model.dart';
import 'edit_options.dart';
import 'photo_strip.dart';
import 'photos_header.dart';

/// The photos, the music, the animation and the button that makes the video.
class EditControls extends ConsumerWidget {
  const EditControls({super.key});

  static const EdgeInsets _margin = EdgeInsets.symmetric(horizontal: 20);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEnough = ref.watch(
      photosViewModelProvider.select((photos) => photos.isEnough),
    );
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(padding: _margin, child: PhotosHeader()),
        const PhotoStrip(),
        const Padding(padding: _margin, child: EditOptions()),
        Padding(
          padding: _margin,
          child: PillButton.primary(
            label: isEnough
                ? context.l10n.makeVideo
                : context.l10n.needMorePhotos(VideoProject.minPhotos),
            onPressed: isEnough
                ? ref.read(exportViewModelProvider.notifier).start
                : null,
          ),
        ),
      ],
    );
  }
}
