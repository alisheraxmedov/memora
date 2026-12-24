import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// A video in the [VideoStore].
typedef StoredVideo = ({
  String path,
  String thumbnail,
  DateTime createdAt,
  Duration length,
  int bytes,
});

/// The app's own folder of finished videos. Each has a picture beside it. When
/// it was made and how long it is are in its name,
/// `<milliseconds since 1970>_<milliseconds long>.mp4`, so there is no list
/// that could disagree with the files.
interface class VideoStore {
  const VideoStore([this._findRoot = getApplicationSupportDirectory]);

  static final RegExp _name = RegExp(r'^(\d+)_(\d+)\.mp4$');

  final Future<Directory> Function() _findRoot;

  /// Moves a video and its picture here and returns the new path of the video.
  Future<String> keep({
    required String video,
    required String thumbnail,
    required DateTime createdAt,
    required Duration length,
  }) async {
    final folder = await _open();
    final name = '${createdAt.millisecondsSinceEpoch}_${length.inMilliseconds}';
    final path = '${folder.path}/$name.mp4';
    // The video comes last: without it the picture does not count.
    await _move(thumbnail, _thumbnailOf(path));
    await _move(video, path);
    return path;
  }

  /// The newest first.
  Future<List<StoredVideo>> all() async {
    final folder = await _open();
    final videos = <StoredVideo>[];
    await for (final entry in folder.list()) {
      final match = _name.firstMatch(entry.uri.pathSegments.last);
      if (entry is! File || match == null) continue;
      videos.add((
        path: entry.path,
        thumbnail: _thumbnailOf(entry.path),
        createdAt: DateTime.fromMillisecondsSinceEpoch(int.parse(match[1]!)),
        length: Duration(milliseconds: int.parse(match[2]!)),
        bytes: await entry.length(),
      ));
    }
    return videos..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> delete(String path) async {
    for (final file in [File(path), File(_thumbnailOf(path))]) {
      if (await file.exists()) await file.delete();
    }
  }

  Future<Directory> _open() async =>
      Directory('${(await _findRoot()).path}/videos').create(recursive: true);

  static String _thumbnailOf(String path) =>
      path.replaceFirst(RegExp(r'\.mp4$'), '.png');

  static Future<void> _move(String from, String to) async {
    try {
      await File(from).rename(to);
    } on FileSystemException {
      // The two folders can be on different disks.
      await File(from).copy(to);
      await File(from).delete();
    }
  }
}
