/// What the music player frame says under a photo.
class PlayerCaption {
  const PlayerCaption({
    this.title = 'Memora',
    this.artist = '',
    this.position = Duration.zero,
    this.length = Duration.zero,
  });

  final String title;
  final String artist;

  /// Where the video is when the photo is on screen.
  final Duration position;

  /// How long the whole video is.
  final Duration length;

  /// From 0 to 1.
  double get progress => length == Duration.zero
      ? 0
      : position.inMicroseconds / length.inMicroseconds;

  @override
  bool operator ==(Object other) =>
      other is PlayerCaption &&
      other.title == title &&
      other.artist == artist &&
      other.position == position &&
      other.length == length;

  @override
  int get hashCode => Object.hash(title, artist, position, length);
}
