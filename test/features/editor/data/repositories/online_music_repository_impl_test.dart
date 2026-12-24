import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/core/services/web_client.dart';
import 'package:memora/features/editor/data/repositories/online_music_repository_impl.dart';
import 'package:memora/features/editor/data/services/music_catalog_service.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';

import '../../../../helpers/music_host.dart';

void main() {
  group('OnlineMusicRepositoryImpl', () {
    late MusicHost host;
    late WebClient web;

    setUp(() async {
      host = await MusicHost.start();
      web = WebClient();
    });

    tearDown(() async {
      web.dispose();
      await host.stop();
    });

    Future<Result<List<MusicTrack>>> read(String address) =>
        OnlineMusicRepositoryImpl(MusicCatalogService(web, address)).tracks();

    test('should list the tracks and skip the broken ones', () async {
      // Arrange
      host.files['/music/catalog.json'] =
          '{"tracks": ['
          '{"name": "Bahor", "artist": "Ali", "url": "songs/Yor yor.mp3"},'
          '{"name": "Tunda", "url": "https://other.test/b.m4a"},'
          '{"name": "Nomsiz"}, 7]}';

      // Act
      final result = await read(host.address('/music'));

      // Assert
      expect((result as Ok<List<MusicTrack>>).value, [
        MusicTrack.fromInternet(
          name: 'Bahor',
          artist: 'Ali',
          url: host.address('/music/songs/Yor%20yor.mp3'),
        ),
        const MusicTrack.fromInternet(
          name: 'Tunda',
          url: 'https://other.test/b.m4a',
        ),
      ]);
    });

    test('should be empty when no source is chosen', () async {
      // Act
      final result = await read('');

      // Assert
      expect((result as Ok<List<MusicTrack>>).value, isEmpty);
    });

    test('should be empty when the host has no list yet', () async {
      // Act
      final result = await read(host.address('/none'));

      // Assert
      expect((result as Ok<List<MusicTrack>>).value, isEmpty);
    });

    test('should blame the internet when the host does not answer', () async {
      // Arrange
      final address = host.address('/');
      await host.stop();

      // Act
      final result = await read(address);

      // Assert
      expect(
        (result as Error<List<MusicTrack>>).error,
        isA<NoInternetFailure>(),
      );
    });

    test('should fail softly when the list is not a list', () async {
      // Arrange
      host.files['/catalog.json'] = '<html></html>';

      // Act
      final result = await read(host.address('/'));

      // Assert
      expect(
        (result as Error<List<MusicTrack>>).error,
        isA<UnexpectedFailure>(),
      );
    });
  });
}
