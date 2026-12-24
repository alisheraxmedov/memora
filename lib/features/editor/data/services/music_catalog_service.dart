import 'dart:convert';

import '../../../../core/services/web_client.dart';
import '../../../../core/services/web_exception.dart';
import '../../domain/entities/music_track.dart';

/// Reads the list of online music: the file `catalog.json` at the top of a
/// public host, next to the songs.
///
/// ```json
/// {"tracks": [{"name": "…", "artist": "…", "url": "songs/first.mp3"}]}
/// ```
///
/// A `url` starts from the place of the list, so the songs can move to another
/// host together with it. The `artist` may be left out.
interface class MusicCatalogService {
  const MusicCatalogService(this._web, this._host);

  final WebClient _web;

  /// Empty until there is a host.
  final String _host;

  Future<List<MusicTrack>> tracks() async {
    if (_host.isEmpty) return const [];
    final folder = _host.endsWith('/') ? _host : '$_host/';
    final address = Uri.parse(folder).resolve('catalog.json');
    final String list;
    try {
      list = await _web.read(address);
    } on WebException catch (error) {
      // The host is there, but nobody has put a list on it yet.
      if (error.isMissing) return const [];
      rethrow;
    }
    final json = jsonDecode(list);
    if (json case {'tracks': final List<Object?> tracks}) {
      return [for (final track in tracks) ?_track(track, address)];
    }
    throw const FormatException('Not a list of music');
  }

  /// Null for an entry that has no name or address.
  static MusicTrack? _track(Object? json, Uri base) => switch (json) {
    {'name': final String name, 'url': final String url} =>
      MusicTrack.fromInternet(
        name: name,
        artist: switch (json['artist']) {
          final String artist => artist,
          _ => '',
        },
        url: base.resolve(url).toString(),
      ),
    _ => null,
  };
}
