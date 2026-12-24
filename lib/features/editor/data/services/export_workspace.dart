import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../domain/entities/music_source.dart';
import '../../domain/entities/music_track.dart';

/// The temporary folder one video is made in.
class ExportWorkspace {
  const ExportWorkspace(this._folder);

  /// A new empty folder. The one of the video before it is removed.
  static Future<ExportWorkspace> open() async {
    final temporary = await getTemporaryDirectory();
    final root = Directory('${temporary.path}/memora_export');
    await _delete(root);
    await root.create(recursive: true);
    return ExportWorkspace((await root.createTemp('video')).path);
  }

  final String _folder;

  String get stills => '$_folder/stills.mp4';

  /// The empty table that the first Polaroid card falls on.
  String get table => '$_folder/table.png';

  /// The pendulum of a clock on a transparent background.
  String get pendulum => '$_folder/pendulum.png';

  /// A small picture that stands for the video in a list.
  String get thumbnail => '$_folder/thumbnail.png';
  String get video => '$_folder/memora.mp4';

  String picture(int index) => '$_folder/picture_$index.png';

  /// The encoder reads files only, so music from the internet is saved here.
  /// The name keeps its ending, which tells the encoder what is inside.
  String music(MusicTrack track) {
    if (track.source == MusicSource.phone) return track.path;
    final name = Uri.parse(track.path).pathSegments.lastOrNull ?? '';
    final ending = RegExp(r'\.\w+$').stringMatch(name) ?? '.mp3';
    return '$_folder/music$ending';
  }

  String card(int index) => '$_folder/card_$index.png';

  Future<void> discard() => _delete(Directory(_folder));

  static Future<void> _delete(Directory folder) async {
    try {
      if (await folder.exists()) await folder.delete(recursive: true);
    } on FileSystemException {
      // The phone empties its temporary folder by itself.
    }
  }
}
