/// A finished video that the app keeps.
class SavedVideo {
  const SavedVideo({
    required this.path,
    required this.thumbnailPath,
    required this.createdAt,
    required this.length,
    required this.bytes,
  });

  final String path;
  final String thumbnailPath;
  final DateTime createdAt;
  final Duration length;

  /// How much room it takes on the phone.
  final int bytes;
}
