import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:pro_video_editor/pro_video_editor.dart';

import '../../domain/entities/pendulum_layout.dart';
import '../../domain/entities/photo_animation.dart';
import '../../domain/entities/polaroid_layout.dart';
import '../../domain/entities/shape_reveal_layout.dart';
import '../../domain/entities/shot.dart';
import '../../domain/entities/slideshow.dart';
import '../../domain/entities/slideshow_timeline.dart';
import '../../domain/entities/video_project.dart';
import 'export_workspace.dart';
import 'frame_composer.dart';

/// Describes a [VideoProject] to the encoder. It follows the same
/// [SlideshowTimeline] as the preview, so both show the same thing.
///
/// The pictures are first joined into a plain video, [stills]. That one is
/// rendered again with the animation and the music, [video].
class RenderPlan {
  const RenderPlan(this._project, this._workspace, this._composer);

  static const int _frameRate = 30;
  static const int _stillsBitrate = 20000000;
  static const int _videoBitrate = 10000000;
  static const Duration _musicFade = Duration(milliseconds: 1500);

  /// How long the empty table is still there under the first card that landed
  /// on it.
  static const Duration _tableRest = Duration(milliseconds: 100);

  /// How long a picture that has come in stays over the video that already
  /// shows it, so that no frame falls between the two. Longer than
  /// [_tableRest].
  static const Duration _rest = Duration(milliseconds: 200);

  /// How fast a layer that is out of sight goes back to where it starts.
  static const Duration _jump = Duration(milliseconds: 1);

  final VideoProject _project;
  final ExportWorkspace _workspace;
  final FrameComposer _composer;

  Slideshow get _slideshow => _project.slideshow;

  SlideshowTimeline get _timeline => _slideshow.timeline;

  StopMotionRenderData stills() => StopMotionRenderData(
    frames: [for (final shot in _slideshow.shots) ..._stillsOf(shot)],
    frameRate: _frameRate.toDouble(),
    resolution: _composer.frame,
    fit: StopMotionFit.stretch,
    bitrate: _stillsBitrate,
  );

  VideoRenderData video() => VideoRenderData(
    videoSegments: _clips(),
    imageLayers: [
      for (final animation in PhotoAnimation.values)
        if (animation.isReveal && _slideshow.has(animation)) _reveal(animation),
      if (_slideshow.has(PhotoAnimation.pendulum)) _pendulum(),
      if (_slideshow.has(PhotoAnimation.polaroid)) _fallingCards(),
    ],
    audioTracks: _music(),
    constantFrameRate: _frameRate,
    bitrate: _videoBitrate,
    shouldOptimizeForNetworkUse: true,
  );

  bool _isLast(Shot shot) => shot.last == _slideshow.length - 1;

  /// When the clip of [shot] starts. While a photo is being uncovered, it is
  /// a layer over the clip before it.
  Duration _startOf(Shot shot) => _slideshow.animationOf(shot.first).isReveal
      ? _timeline.settled(shot.first)
      : _timeline.startOf(shot.first);

  /// When [shot] has left the screen: once the one after it has come in.
  Duration _endOf(Shot shot) =>
      _isLast(shot) ? _timeline.total : _timeline.settled(shot.last + 1);

  List<StopMotionFrame> _stillsOf(Shot shot) {
    final stills = <StopMotionFrame>[];
    var start = _startOf(shot);

    void showUntil(Duration end, String picture) {
      stills.add(
        StopMotionFrame(
          image: EditorLayerImage.file(File(picture)),
          duration: end - start,
        ),
      );
      start = end;
    }

    if (shot.first > 0 && _slideshow.isPolaroid(shot.first)) {
      showUntil(_timeline.settled(shot.first) + _tableRest, _workspace.table);
    }
    // A pile stays until the next card has landed on it.
    for (var i = shot.first; i < shot.last; i++) {
      showUntil(_timeline.settled(i + 1), _workspace.picture(i));
    }
    showUntil(_endOf(shot), _workspace.picture(shot.last));
    return stills;
  }

  List<VideoSegment> _clips() {
    final clips = <VideoSegment>[];
    var start = Duration.zero;
    for (final shot in _slideshow.shots) {
      final end = start + _endOf(shot) - _startOf(shot);
      clips.add(
        VideoSegment(
          video: EditorVideo.file(File(_workspace.stills)),
          startTime: start,
          endTime: end,
          // On the last clip a transition would lead back to the first one.
          transition: _isLast(shot)
              ? null
              : _transition(_slideshow.animationOf(shot.last + 1)),
          keyframes: _slideshow.animationOf(shot.first) == PhotoAnimation.zoom
              ? _zoom(start, end)
              : const [],
        ),
      );
      start = end;
    }
    return clips;
  }

  static List<SegmentKeyframe> _zoom(Duration start, Duration end) => [
    SegmentKeyframe(time: start),
    SegmentKeyframe(time: end, scale: SlideshowTimeline.zoomAt(end - start)),
  ];

  /// Null when the change is drawn by a layer instead.
  static ClipTransition? _transition(PhotoAnimation animation) {
    final type = switch (animation) {
      PhotoAnimation.pendulum ||
      PhotoAnimation.heart ||
      PhotoAnimation.star => null,
      PhotoAnimation.push => ClipTransitionType.push,
      PhotoAnimation.flip => ClipTransitionType.flip,
      PhotoAnimation.circle => ClipTransitionType.iris,
      PhotoAnimation.blur => ClipTransitionType.blur,
      PhotoAnimation.light => ClipTransitionType.lightLeak,
      PhotoAnimation.cube => ClipTransitionType.cube,
      PhotoAnimation.clock => ClipTransitionType.clockWipe,
      PhotoAnimation.spin => ClipTransitionType.spin,
      PhotoAnimation.whip => ClipTransitionType.whipPan,
      PhotoAnimation.glitch => ClipTransitionType.glitch,
      // The photo before a pile fades into the table while a card falls.
      PhotoAnimation.dissolve ||
      PhotoAnimation.zoom ||
      PhotoAnimation.polaroid => ClipTransitionType.dissolve,
    };
    if (type == null) return null;
    return ClipTransition(
      type: type,
      duration: animation.change,
      curve: AnimationCurve.easeInOutCubic,
    );
  }

  /// One layer that shows the pictures one after another, each while its photo
  /// comes in. The encoder then keeps a single picture in memory, however
  /// many photos there are.
  ImageLayer _layerOf(
    List<int> photos,
    String Function(int index) picture, {
    required Offset offset,
    required Size size,
    List<TimelineKeyframe> keyframes = const [],
    LayerShapeMask? shapeMask,
  }) {
    final start = _timeline.startOf(photos.first);
    var from = start;
    final frames = <ImageLayerFrame>[];
    for (final index in photos) {
      // The next picture is put in while the layer is out of sight.
      final to = _timeline.settled(index) + _rest * 2;
      frames.add(
        ImageLayerFrame(
          image: EditorLayerImage.file(File(picture(index))),
          duration: to - from,
        ),
      );
      from = to;
    }
    return ImageLayer.sequence(
      frames: frames,
      loop: false,
      startTime: start,
      endTime: _timeline.settled(photos.last) + _rest,
      offset: offset,
      size: size,
      keyframes: keyframes,
      shapeMask: shapeMask,
    );
  }

  /// The new photos that [animation] uncovers.
  ImageLayer _reveal(PhotoAnimation animation) {
    final photos = _slideshow.changesWith(animation);
    return _layerOf(
      photos,
      _workspace.picture,
      offset: Offset.zero,
      size: _composer.frame,
      shapeMask: animation == PhotoAnimation.pendulum
          ? LayerShapeMask(
              shape: LayerShapeMaskShape.linear,
              center: _pendulumPivot,
              keyframes: [for (final i in photos) ..._pendulumEdge(i)],
            )
          : LayerShapeMask(
              shape: animation == PhotoAnimation.star
                  ? LayerShapeMaskShape.star
                  : LayerShapeMaskShape.heart,
              keyframes: [for (final i in photos) ..._growingShape(i)],
            ),
    );
  }

  List<LayerShapeMaskKeyframe> _growingShape(int index) {
    final animation = _slideshow.animationOf(index);
    final frame = _composer.frame;
    final side = frame.longestSide * ShapeRevealLayout.fullSide(animation);
    final full = Size(side / frame.width, side / frame.height);
    final settled = _timeline.settled(index);
    return [
      LayerShapeMaskKeyframe(
        time: _timeline.startOf(index),
        size: Size.zero,
        curve: AnimationCurve.easeInOutCubic,
      ),
      LayerShapeMaskKeyframe(time: settled, size: full),
      LayerShapeMaskKeyframe(time: settled + _rest, size: full),
      LayerShapeMaskKeyframe(time: settled + _rest + _jump, size: Size.zero),
    ];
  }

  /// In fractions of the frame.
  static const Offset _pendulumPivot = Offset(0.5, -PendulumLayout.pivotAbove);

  double _pendulumAngle(int swing) =>
      PendulumLayout.angleAfter(swing, _composer.frame.aspectRatio);

  /// The start of the change to photo [index] and the end of each swing.
  Iterable<(Duration, double)> _swings(int index) sync* {
    final change = _slideshow.animationOf(index).change;
    for (var swing = 0; swing <= PendulumLayout.swings; swing++) {
      yield (
        _timeline.startOf(index) + change * (swing / PendulumLayout.swings),
        _pendulumAngle(swing),
      );
    }
  }

  /// The edge of the new photo, which is on the left of the pendulum.
  List<LayerShapeMaskKeyframe> _pendulumEdge(int index) {
    LayerShapeMaskKeyframe edge(
      Duration time,
      double angle, [
      AnimationCurve curve = AnimationCurve.linear,
    ]) => LayerShapeMaskKeyframe(
      time: time,
      center: _pendulumPivot,
      // An edge that is not turned shows what is above it.
      rotation: -math.pi / 2 - angle,
      curve: curve,
    );

    final rested = _timeline.settled(index) + _rest;
    return [
      for (final (time, angle) in _swings(index))
        edge(time, angle, AnimationCurve.easeInOut),
      edge(rested, _pendulumAngle(PendulumLayout.swings)),
      edge(rested + _jump, _pendulumAngle(0)),
    ];
  }

  /// The pendulum itself. Between the changes it waits beside the frame.
  ImageLayer _pendulum() {
    final photos = _slideshow.changesWith(PhotoAnimation.pendulum);
    final frame = _composer.frame;
    final size = _composer.pendulumSize;
    final offset = Offset(
      frame.width * _pendulumPivot.dx - size.width / 2,
      frame.height * _pendulumPivot.dy - size.height / 2,
    );
    return ImageLayer(
      image: EditorLayerImage.file(File(_workspace.pendulum)),
      startTime: _timeline.startOf(photos.first),
      endTime: _timeline.settled(photos.last),
      offset: offset,
      size: size,
      keyframes: [
        for (final index in photos) ...[
          for (final (time, angle) in _swings(index))
            TimelineKeyframe(
              time: time,
              offset: offset,
              rotation: -angle,
              curve: AnimationCurve.easeInOut,
            ),
          TimelineKeyframe(
            time: _timeline.settled(index) + _jump,
            offset: offset,
            rotation: -_pendulumAngle(0),
          ),
        ],
      ],
    );
  }

  /// The Polaroid cards that fall on the pile.
  ImageLayer _fallingCards() {
    final photos = _slideshow.changesWith(PhotoAnimation.polaroid);
    final place = _composer.cardOffset;
    final above = place.translate(
      0,
      -_composer.cardSize.height * PolaroidLayout.drop,
    );
    return _layerOf(
      photos,
      _workspace.card,
      offset: above,
      size: _composer.cardPictureSize,
      keyframes: [
        for (final index in photos) ..._fall(index, from: above, to: place),
      ],
    );
  }

  List<TimelineKeyframe> _fall(
    int index, {
    required Offset from,
    required Offset to,
  }) {
    final landed = _timeline.settled(index);
    final tilt = PolaroidLayout.tilt(index);
    return [
      TimelineKeyframe(
        time: _timeline.startOf(index),
        offset: from,
        rotation: PolaroidLayout.startTilt(index),
        curve: AnimationCurve.easeInOutCubic,
      ),
      TimelineKeyframe(time: landed, offset: to, rotation: tilt),
      TimelineKeyframe(time: landed + _rest, offset: to, rotation: tilt),
      TimelineKeyframe(time: landed + _rest + _jump, offset: from),
    ];
  }

  List<VideoAudioTrack> _music() {
    final track = _project.track;
    if (track.isSilent) return const [];
    return [
      VideoAudioTrack(
        path: _workspace.music(track),
        loop: true,
        fadeOutDuration: _musicFade,
      ),
    ];
  }
}
