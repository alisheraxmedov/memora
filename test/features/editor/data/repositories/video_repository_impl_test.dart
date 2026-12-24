import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gal/gal.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/data/repositories/video_repository_impl.dart';
import 'package:memora/features/editor/data/services/export_workspace.dart';
import 'package:memora/features/editor/data/services/frame_composer.dart';
import 'package:memora/features/editor/data/services/gallery_service.dart';
import 'package:memora/features/editor/data/services/picture_service.dart';
import 'package:memora/core/services/share_service.dart';
import 'package:memora/features/editor/data/services/video_encoder_service.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/core/services/video_store.dart';
import 'package:memora/core/services/web_client.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/domain/entities/slideshow.dart';
import 'package:memora/features/editor/domain/entities/video_project.dart';
import 'package:pro_video_editor/pro_video_editor.dart';

import '../../../../helpers/music_host.dart';

class _FakePictureService implements PictureService {
  @override
  Future<void> draw(
    Slideshow slideshow,
    int index,
    ExportWorkspace workspace,
  ) async {
    await File(workspace.picture(index)).writeAsString('picture');
    await File(workspace.thumbnail).writeAsString('thumbnail');
  }
}

class _FakeVideoEncoderService implements VideoEncoderService {
  Exception? failure;

  /// What was in the file of the music when the video was made.
  String? music;

  /// When set, the last step waits for it.
  Completer<void>? gate;

  /// Whether it was asked to make anything.
  bool isUsed = false;

  @override
  Future<void> encodeStills(
    StopMotionRenderData data,
    String path, {
    required void Function(double progress) onProgress,
  }) async {
    isUsed = true;
    onProgress(1);
    await File(path).writeAsString('stills');
  }

  @override
  Future<void> encodeVideo(
    VideoRenderData data,
    String path, {
    required void Function(double progress) onProgress,
  }) async {
    await gate?.future;
    if (failure case final failure?) throw failure;
    if (data.audioTracks.firstOrNull case final track?) {
      music = await File(track.path).readAsString();
    }
    onProgress(1);
    await File(path).writeAsString('video');
  }

  @override
  Future<void> cancel() async =>
      gate?.completeError(const RenderCanceledException());
}

class _FakeGalleryService implements GalleryService {
  bool isAllowed = true;
  Exception? failure;
  final List<String> saved = [];

  @override
  Future<bool> requestAccess() async => isAllowed;

  @override
  Future<void> saveVideo(String path) async {
    if (failure case final failure?) throw failure;
    saved.add(path);
  }
}

class _FakeShareService implements ShareService {
  @override
  Future<void> shareVideo(String path) async {}
}

void main() {
  group('VideoRepositoryImpl', () {
    final project = VideoProject(
      slideshow: Slideshow(const [Slide(path: 'a'), Slide(path: 'b')]),
      track: MusicTrack.silent,
    );
    late Directory folder;
    late Directory library;
    late MusicHost host;
    late WebClient web;
    late _FakeVideoEncoderService encoder;
    late _FakeGalleryService gallery;
    late VideoRepositoryImpl repository;

    setUp(() async {
      host = await MusicHost.start();
      web = WebClient();
      folder = Directory.systemTemp.createTempSync('repository');
      library = Directory.systemTemp.createTempSync('library');
      encoder = _FakeVideoEncoderService();
      gallery = _FakeGalleryService();
      repository = VideoRepositoryImpl(
        composer: const FrameComposer(Size(1080, 1920)),
        pictures: _FakePictureService(),
        encoder: encoder,
        gallery: gallery,
        share: _FakeShareService(),
        store: VideoStore(() async => library),
        web: web,
        openWorkspace: () async => ExportWorkspace(folder.path),
      );
    });

    tearDown(() async {
      web.dispose();
      await host.stop();
      if (folder.existsSync()) folder.deleteSync(recursive: true);
      library.deleteSync(recursive: true);
    });

    AppFailure failureOf(Result<Object?> result) =>
        (result as Error<Object?>).error;

    test('should keep the video and clean up when it is made', () async {
      // Act
      final result = await repository.create(project, onProgress: (_) {});

      // Assert
      final path = (result as Ok<String>).value;
      final kept = await VideoStore(() async => library).all();
      expect(kept.single.path, path);
      expect(kept.single.length, const Duration(seconds: 6));
      expect(File(kept.single.thumbnail).existsSync(), isTrue);
      expect(folder.existsSync(), isFalse);
    });

    VideoProject withSong(String url) => VideoProject(
      slideshow: project.slideshow,
      track: MusicTrack.fromInternet(name: 'Bayram', url: url),
    );

    test('should save the music first when it is on the internet', () async {
      // Arrange
      host.files['/bayram.mp3'] = 'la-la';

      // Act
      final result = await repository.create(
        withSong(host.address('/bayram.mp3')),
        onProgress: (_) {},
      );

      // Assert
      expect(result, isA<Ok<String>>());
      expect(encoder.music, 'la-la');
    });

    test('should blame the song when the host does not have it', () async {
      // Act
      final result = await repository.create(
        withSong(host.address('/gone.mp3')),
        onProgress: (_) {},
      );

      // Assert
      expect(failureOf(result), isA<AudioUnreadableFailure>());
      expect(folder.existsSync(), isFalse);
    });

    test('should blame the internet when the host is not reached', () async {
      // Arrange
      final address = host.address('/bayram.mp3');
      await host.stop();

      // Act
      final result = await repository.create(
        withSong(address),
        onProgress: (_) {},
      );

      // Assert
      expect(failureOf(result), isA<NoInternetFailure>());
      expect(folder.existsSync(), isFalse);
    });

    test('should stop saving the music when it is cancelled', () async {
      // Arrange
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      final connection = Completer<Socket>();
      final closed = Completer<void>();
      void close([Object? _]) {
        if (!closed.isCompleted) closed.complete();
      }

      server.listen((socket) {
        socket.done.ignore();
        addTearDown(socket.destroy);
        socket.listen(
          (_) {
            // The first of two parts.
            socket.write('HTTP/1.1 200 OK\r\nContent-Length: 4\r\n\r\nla');
            connection.complete(socket);
          },
          onDone: close,
          onError: close,
        );
      });
      final creation = repository.create(
        withSong('http://127.0.0.1:${server.port}/bayram.mp3'),
        onProgress: (_) {},
      );
      final socket = await connection.future;
      final music = File('${folder.path}/music.mp3');
      while (!music.existsSync() || music.lengthSync() == 0) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      // Act
      await repository.cancel();
      socket.write('-');
      await closed.future.timeout(const Duration(seconds: 5));
      final result = await creation;

      // Assert
      expect(failureOf(result), isA<CanceledFailure>());
      expect(encoder.isUsed, isFalse);
      expect(folder.existsSync(), isFalse);
    });

    test('should only move forward when it reports progress', () async {
      // Arrange
      final progress = <double>[];

      // Act
      await repository.create(project, onProgress: progress.add);

      // Assert
      expect(progress, [...progress]..sort());
      expect(progress.last, closeTo(1, 1e-9));
    });

    test('should leave no files when it is cancelled', () async {
      // Arrange
      encoder.gate = Completer();
      final creation = repository.create(project, onProgress: (_) {});
      while (!File('${folder.path}/stills.mp4').existsSync()) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }

      // Act
      await repository.cancel();
      final result = await creation;

      // Assert
      expect(failureOf(result), isA<CanceledFailure>());
      expect(folder.existsSync(), isFalse);
    });

    test('should say the storage is full when the encoder runs out', () async {
      // Arrange
      encoder.failure = const RenderEncoderException(
        'full',
        NativeFailureDetails(
          domain: 'NSPOSIXErrorDomain',
          code: NativeFailureDetails.posixErrorNoSpace,
        ),
      );

      // Act
      final result = await repository.create(project, onProgress: (_) {});

      // Assert
      expect(failureOf(result), isA<StorageFullFailure>());
    });

    test('should fail softly when the encoder breaks', () async {
      // Arrange
      encoder.failure = PlatformException(code: 'x');

      // Act
      final result = await repository.create(project, onProgress: (_) {});

      // Assert
      expect(failureOf(result), isA<UnexpectedFailure>());
    });

    test('should not save when the gallery is not allowed', () async {
      // Arrange
      gallery.isAllowed = false;

      // Act
      final result = await repository.saveToGallery('/v.mp4');

      // Assert
      expect(failureOf(result), isA<GalleryPermissionFailure>());
      expect(gallery.saved, isEmpty);
    });

    test('should say the storage is full when the gallery is', () async {
      // Arrange
      gallery.failure = GalException(
        type: GalExceptionType.notEnoughSpace,
        platformException: PlatformException(code: 'x'),
        stackTrace: StackTrace.empty,
      );

      // Act
      final result = await repository.saveToGallery('/v.mp4');

      // Assert
      expect(failureOf(result), isA<StorageFullFailure>());
    });
  });
}
