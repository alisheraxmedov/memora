import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/data/services/export_workspace.dart';
import 'package:memora/features/editor/data/services/frame_composer.dart';
import 'package:memora/features/editor/data/services/render_plan.dart';
import 'package:memora/features/editor/domain/entities/music_track.dart';
import 'package:memora/features/editor/domain/entities/photo_animation.dart';
import 'package:memora/features/editor/domain/entities/slide.dart';
import 'package:memora/features/editor/domain/entities/slideshow.dart';
import 'package:memora/features/editor/domain/entities/slideshow_timeline.dart';
import 'package:memora/features/editor/domain/entities/video_project.dart';
import 'package:pro_video_editor/pro_video_editor.dart';

void main() {
  group('RenderPlan', () {
    const workspace = ExportWorkspace('/export');

    RenderPlan planFor(
      PhotoAnimation animation, {
      MusicTrack track = const MusicTrack.fromInternet(
        name: 'Bayram',
        url: 'https://music.test/festive.m4a?v=2',
      ),
    }) => RenderPlan(
      VideoProject(
        slideshow: Slideshow([
          for (final path in ['a', 'b', 'c'])
            Slide(path: path, animation: animation),
        ]),
        track: track,
      ),
      workspace,
      const FrameComposer(Size(1080, 1920)),
    );

    Duration lengthOfStills(RenderPlan plan) => plan.stills().frames.fold(
      Duration.zero,
      (sum, frame) => sum + frame.duration!,
    );

    List<String> picturesOf(ImageLayer layer) => [
      for (final frame in layer.frames) frame.image.file!.path,
    ];

    Duration seconds(double seconds) =>
        Duration(milliseconds: (seconds * 1000).round());

    for (final animation in PhotoAnimation.values) {
      test('should last as long as the preview when using $animation', () {
        // Arrange
        final plan = planFor(animation);

        // Act
        final overlaps = plan.video().videoSegments!.fold(
          Duration.zero,
          (sum, clip) => sum + (clip.transition?.duration ?? Duration.zero),
        );

        // Assert
        expect(lengthOfStills(plan) - overlaps, SlideshowTimeline.lengthOf(3));
      });
    }

    test('should not lead back to the first photo when the video ends', () {
      // Act
      final clips = planFor(PhotoAnimation.push).video().videoSegments!;

      // Assert
      expect(clips.first.transition?.type, ClipTransitionType.push);
      expect(clips.last.transition, isNull);
    });

    test('should drop every card but the first when using polaroids', () {
      // Act
      final cards = planFor(PhotoAnimation.polaroid).video().imageLayers!;

      // Assert
      expect(picturesOf(cards.single), [workspace.card(1), workspace.card(2)]);
      expect(cards.single.startTime, const Duration(seconds: 3));
    });

    test('should cut straight to the photo when a layer has uncovered it', () {
      // Act
      final video = planFor(PhotoAnimation.heart).video();

      // Assert
      final layer = video.imageLayers!.single;
      expect([
        for (final clip in video.videoSegments!) clip.transition,
      ], everyElement(isNull));
      expect(video.videoSegments!.first.endTime, seconds(3.9));
      expect(layer.shapeMask!.shape, LayerShapeMaskShape.heart);
      expect(picturesOf(layer), [workspace.picture(1), workspace.picture(2)]);
    });

    test('should swing to the right, back and to the right again', () {
      // Act
      final layers = planFor(PhotoAnimation.pendulum).video().imageLayers!;

      // Assert
      final pendulum = layers.last;
      final angles = [
        for (final keyframe in pendulum.keyframes.take(4)) keyframe.rotation,
      ];
      expect(layers, hasLength(2));
      expect(angles[1], isNegative); // Its foot goes to the right.
      expect(angles, [-angles[1], angles[1], -angles[1], angles[1]]);
      expect(pendulum.keyframes[3].time, seconds(5.4));
    });

    test('should use one layer for many photos to save memory', () {
      // Arrange
      final plan = RenderPlan(
        VideoProject(
          slideshow: Slideshow([
            for (var i = 0; i < VideoProject.maxPhotos; i++)
              Slide(
                path: 'p',
                animation: PhotoAnimation.values[i % 2 == 0 ? 7 : 8],
              ),
          ]),
          track: MusicTrack.silent,
        ),
        workspace,
        const FrameComposer(Size(1080, 1920)),
      );

      // Act
      final layers = plan.video().imageLayers!;

      // Assert
      expect(layers, hasLength(3));
    });

    group('with an animation for every photo', () {
      RenderPlan mixedPlan(List<PhotoAnimation> animations) => RenderPlan(
        VideoProject(
          slideshow: Slideshow([
            for (final animation in animations)
              Slide(path: 'p', animation: animation),
          ]),
          track: MusicTrack.silent,
        ),
        workspace,
        const FrameComposer(Size(1080, 1920)),
      );

      const mixed = [
        PhotoAnimation.dissolve, // The first photo follows the second one.
        PhotoAnimation.push,
        PhotoAnimation.polaroid,
        PhotoAnimation.polaroid,
        PhotoAnimation.zoom,
      ];

      test('should last as long as the preview', () {
        // Arrange
        final plan = mixedPlan(mixed);

        // Act
        final overlaps = plan.video().videoSegments!.fold(
          Duration.zero,
          (sum, clip) => sum + (clip.transition?.duration ?? Duration.zero),
        );

        // Assert
        expect(lengthOfStills(plan) - overlaps, SlideshowTimeline.lengthOf(5));
      });

      test('should change every photo in its own way', () {
        // Act
        final clips = mixedPlan(mixed).video().videoSegments!;

        // Assert
        expect(
          [for (final clip in clips) clip.transition?.type],
          [
            ClipTransitionType.push,
            ClipTransitionType.dissolve,
            ClipTransitionType.dissolve,
            null,
          ],
        );
        expect(clips.last.keyframes, isNotEmpty);
        expect(clips.first.keyframes, isEmpty);
      });

      test('should show an empty table until the first card has landed', () {
        // Arrange
        final plan = mixedPlan(mixed);

        // Act
        final cards = plan.video().imageLayers!;

        // Assert
        final pictures = [
          for (final frame in plan.stills().frames) frame.image.file!.path,
        ];
        expect(pictures, [
          workspace.picture(0),
          workspace.picture(1),
          workspace.table,
          workspace.picture(2),
          workspace.picture(3),
          workspace.picture(4),
        ]);
        expect(cards.single.startTime, const Duration(seconds: 6));
        expect(picturesOf(cards.single), [
          workspace.card(2),
          workspace.card(3),
        ]);
      });
    });

    test('should have no sound when the silent track is chosen', () {
      // Act
      final video = planFor(
        PhotoAnimation.dissolve,
        track: MusicTrack.silent,
      ).video();

      // Assert
      expect(video.audioTracks, isEmpty);
    });

    test('should use the copied file when a built-in track is chosen', () {
      // Act
      final video = planFor(PhotoAnimation.dissolve).video();

      // Assert
      expect(video.audioTracks.single.path, '/export/music.m4a');
      expect(video.audioTracks.single.loop, isTrue);
    });

    test('should use the file itself when the track is from the phone', () {
      // Act
      final video = planFor(
        PhotoAnimation.dissolve,
        track: const MusicTrack.fromPhone(name: 'Qoʻshiq', path: '/song.mp3'),
      ).video();

      // Assert
      expect(video.audioTracks.single.path, '/song.mp3');
    });
  });
}
