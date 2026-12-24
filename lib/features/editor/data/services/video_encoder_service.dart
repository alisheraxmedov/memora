import 'package:pro_video_editor/pro_video_editor.dart';

/// Runs pro_video_editor, one task at a time.
interface class VideoEncoderService {
  VideoEncoderService(this._editor);

  final ProVideoEditor _editor;
  String? _task;

  Future<void> encodeStills(
    StopMotionRenderData data,
    String path, {
    required void Function(double progress) onProgress,
  }) => _run(
    data.id,
    () => _editor.renderStopMotionToFile(path, data),
    onProgress,
  );

  Future<void> encodeVideo(
    VideoRenderData data,
    String path, {
    required void Function(double progress) onProgress,
  }) => _run(data.id, () => _editor.renderVideoToFile(path, data), onProgress);

  /// The running task then throws a [RenderCanceledException].
  Future<void> cancel() async {
    final task = _task;
    if (task != null) await _editor.cancel(task);
  }

  Future<void> _run(
    String id,
    Future<void> Function() start,
    void Function(double progress) onProgress,
  ) async {
    _task = id;
    final updates = _editor
        .progressStreamById(id)
        .listen((update) => onProgress(update.progress.clamp(0, 1)));
    try {
      await start();
    } finally {
      if (_task == id) _task = null;
      await updates.cancel();
    }
  }
}
