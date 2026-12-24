import 'package:material_ui/material_ui.dart';

import '../../domain/entities/saved_video.dart';
import '../pages/video_page.dart';
import 'video_tile.dart';

class VideoGrid extends StatelessWidget {
  const VideoGrid({super.key, required this.videos});

  final List<SavedVideo> videos;

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: EdgeInsets.fromLTRB(
      20,
      8,
      20,
      20 + MediaQuery.viewPaddingOf(context).bottom,
    ),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 220,
      crossAxisSpacing: 14,
      mainAxisSpacing: 18,
      childAspectRatio: 0.56,
    ),
    itemCount: videos.length,
    itemBuilder: (context, index) => VideoTile(
      key: ValueKey(videos[index].path),
      video: videos[index],
      onTap: () => Navigator.push(context, VideoPage.route(videos[index])),
    ),
  );
}
