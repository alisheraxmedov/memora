import '../../domain/entities/photo.dart';
import '../../domain/entities/slideshow_timeline.dart';
import '../../domain/entities/video_project.dart';

class PhotosState {
  const PhotosState({this.photos = const [], this.selectedId});

  final List<Photo> photos;

  /// The photo that is shown and can be removed, if any.
  final int? selectedId;

  bool get isEmpty => photos.isEmpty;

  bool get isEnough => photos.length >= VideoProject.minPhotos;

  Duration get videoLength => SlideshowTimeline.lengthOf(photos.length);

  int get room => VideoProject.maxPhotos - photos.length;

  int get selectedIndex => photos.indexWhere((photo) => photo.id == selectedId);

  bool get hasSelection => selectedId != null;
}
