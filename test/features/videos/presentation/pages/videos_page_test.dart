import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/videos/presentation/widgets/video_tile.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_saved_video_repository.dart';
import '../../../../helpers/fake_video_player_platform.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('VideosPage', () {
    late EditorFakes fakes;
    late FakeVideoPlayerPlatform player;

    setUp(() {
      fakes = EditorFakes();
      player = FakeVideoPlayerPlatform();
      VideoPlayerPlatform.instance = player;
    });

    Future<void> openVideos(WidgetTester tester) async {
      await tester.pumpEditor(fakes);
      await tester.tapAndPump(find.byTooltip('Videolarim'));
      await tester.pumpStage();
    }

    Future<void> openFirstVideo(WidgetTester tester) async {
      fakes.savedVideos.videos = [savedVideo(23), savedVideo(20)];
      await openVideos(tester);
      await tester.tapAndPump(find.byType(VideoTile).first);
      await tester.pumpStage();
    }

    testWidgets('should say so when there are no videos', (tester) async {
      // Act
      await openVideos(tester);

      // Assert
      expect(find.text('Hali video yoʻq'), findsOneWidget);
    });

    testWidgets('should show every video with its length', (tester) async {
      // Arrange
      fakes.savedVideos.videos = [savedVideo(23), savedVideo(20)];

      // Act
      await openVideos(tester);

      // Assert
      expect(find.byType(VideoTile), findsNWidgets(2));
      expect(find.text('0:09'), findsNWidgets(2));
      expect(find.textContaining('23'), findsOneWidget);
    });

    testWidgets('should read the videos again when it could not', (
      tester,
    ) async {
      // Arrange
      fakes.savedVideos
        ..videos = [savedVideo(23)]
        ..failure = const Result.error(UnexpectedFailure());
      await openVideos(tester);
      fakes.savedVideos.failure = null;

      // Act
      await tester.tapAndPump(find.text('Qayta urinish'));

      // Assert
      expect(find.byType(VideoTile), findsOneWidget);
    });

    testWidgets('should play the video when it is opened', (tester) async {
      // Act
      await openFirstVideo(tester);

      // Assert
      expect(player.isPlaying, isTrue);
      expect(find.text('Ulashish'), findsOneWidget);
    });

    testWidgets('should pause the video when it is tapped', (tester) async {
      // Arrange
      await openFirstVideo(tester);

      // Act
      await tester.tapAndPump(find.bySemanticsLabel('Toʻxtatish'));

      // Assert
      expect(player.isPlaying, isFalse);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    });

    testWidgets('should say so when the video cannot be played', (
      tester,
    ) async {
      // Arrange
      player.isBroken = true;

      // Act
      await openFirstVideo(tester);

      // Assert
      expect(find.text('Bu videoni ochib boʻlmadi.'), findsOneWidget);
    });

    testWidgets('should share the video that is open', (tester) async {
      // Arrange
      await openFirstVideo(tester);

      // Act
      await tester.tapAndPump(find.text('Ulashish'));

      // Assert
      expect(fakes.savedVideos.shared, ['/videos/23.mp4']);
    });

    testWidgets('should delete the video when the person is sure', (
      tester,
    ) async {
      // Arrange
      await openFirstVideo(tester);
      await tester.tapAndPump(find.text('Oʻchirish'));

      // Act
      await tester.tapAndPump(find.text('Oʻchirish').last);
      await tester.pumpStage();
      await tester.pumpStage();
      // The player lets go of its stream on the real clock.
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));

      // Assert
      expect(find.byType(VideoTile), findsOneWidget);
      expect(fakes.savedVideos.videos.single.path, '/videos/20.mp4');
      expect(player.isDisposed, isTrue);
    });

    testWidgets('should keep the video when the person is not sure', (
      tester,
    ) async {
      // Arrange
      await openFirstVideo(tester);
      await tester.tapAndPump(find.text('Oʻchirish'));

      // Act
      await tester.tapAndPump(find.text('Qoldirish'));

      // Assert
      expect(fakes.savedVideos.videos, hasLength(2));
      expect(find.text('Ulashish'), findsOneWidget);
    });
  });
}
