import 'dart:async';

import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/editor/domain/entities/video_project.dart';
import 'package:memora/features/editor/domain/repositories/video_repository.dart';

/// Makes a video only when the test calls [finish].
class FakeVideoRepository implements VideoRepository {
  static const String path = '/tmp/memora.mp4';

  final List<VideoProject> projects = [];
  final List<String> shared = [];
  Result<void> saveResult = const Result.ok(null);
  Result<void> shareResult = const Result.ok(null);
  int saveCount = 0;
  bool isCanceled = false;

  late Completer<Result<String>> _creation;
  late void Function(double progress) reportProgress;

  void finish([Result<String> result = const Result.ok(path)]) =>
      _creation.complete(result);

  @override
  Future<Result<String>> create(
    VideoProject project, {
    required void Function(double progress) onProgress,
  }) {
    projects.add(project);
    reportProgress = onProgress;
    _creation = Completer();
    return _creation.future;
  }

  @override
  Future<void> cancel() async {
    isCanceled = true;
    finish(const Result.error(CanceledFailure()));
  }

  @override
  Future<Result<void>> saveToGallery(String path) async {
    saveCount++;
    return saveResult;
  }

  @override
  Future<Result<void>> share(String path) async {
    shared.add(path);
    return shareResult;
  }
}
