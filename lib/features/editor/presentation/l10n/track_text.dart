import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/music_source.dart';
import '../../domain/entities/music_track.dart';

extension TrackText on MusicTrack {
  String title(AppLocalizations l10n) => isSilent ? l10n.noMusic : name;

  /// Null when there is nothing more to say.
  String? subtitle(AppLocalizations l10n) => switch (source) {
    MusicSource.phone => l10n.trackFromPhone,
    MusicSource.internet => artist.isEmpty ? null : artist,
    MusicSource.none => l10n.noMusicHint,
  };
}
