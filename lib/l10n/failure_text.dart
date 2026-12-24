import '../core/errors/app_failure.dart';
import 'app_localizations.dart';

extension FailureText on AppFailure {
  /// What to tell the person.
  String text(AppLocalizations l10n) => switch (this) {
    StorageFullFailure() => l10n.failureStorage,
    GalleryPermissionFailure() => l10n.failureGallery,
    PhotosUnavailableFailure() => l10n.failurePhotos,
    TooManyPhotosFailure(:final limit) => l10n.failureTooManyPhotos(limit),
    AudioUnreadableFailure() => l10n.failureAudio,
    NoInternetFailure() => l10n.failureInternet,
    UnexpectedFailure() => l10n.failureUnexpected,
    CanceledFailure() => '',
  };
}

/// What to tell the person when [error] was thrown.
String errorText(Object error, AppLocalizations l10n) =>
    (error is AppFailure ? error : const UnexpectedFailure()).text(l10n);
