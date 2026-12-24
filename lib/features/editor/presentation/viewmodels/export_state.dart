import '../../../../core/errors/app_failure.dart';

class ExportState {
  const ExportState({this.progress = 0, this.failure, this.videoPath});

  final double progress;
  final AppFailure? failure;

  /// The finished video. It is kept when saving it fails, so that a new try
  /// does not have to make it again.
  final String? videoPath;

  /// Saving to the gallery, the last step, cannot be stopped.
  bool get canCancel => progress < 1;
}
