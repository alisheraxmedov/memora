import 'music_source.dart';

class MusicTrack {
  const MusicTrack.fromPhone({required this.name, required this.path})
    : artist = '',
      source = MusicSource.phone;

  const MusicTrack.fromInternet({
    required this.name,
    required String url,
    this.artist = '',
  }) : path = url,
       source = MusicSource.internet;

  const MusicTrack._silent()
    : name = '',
      artist = '',
      path = '',
      source = MusicSource.none;

  /// A video without music.
  static const MusicTrack silent = MusicTrack._silent();

  final String name;

  /// Empty when it is not known.
  final String artist;

  /// A file of the phone, or a web address.
  final String path;
  final MusicSource source;

  bool get isSilent => source == MusicSource.none;

  @override
  bool operator ==(Object other) =>
      other is MusicTrack &&
      other.name == name &&
      other.artist == artist &&
      other.path == path &&
      other.source == source;

  @override
  int get hashCode => Object.hash(name, artist, path, source);
}
