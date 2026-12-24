/// What every photo of the video has of one kind: an animation, a filter or a
/// frame.
class PhotoChoices<T> {
  const PhotoChoices({
    required this.common,
    this.byPhoto = const {},
    this.targetId,
  });

  /// What the photos have that have nothing of their own.
  final T common;

  /// The photos with their own choice, by id.
  final Map<int, T> byPhoto;

  /// The photo that is being changed; null for all of them.
  final int? targetId;

  T of(int photoId) => byPhoto[photoId] ?? common;

  bool isOwn(int photoId) => of(photoId) != common;

  /// The [part] to mark as chosen: the one of the target, or the one that all
  /// [photoIds] share. Null while they differ.
  R? marked<R>(Iterable<int> photoIds, R Function(T value) part) {
    if (targetId case final target?) return part(of(target));
    final parts = {for (final id in photoIds) part(of(id))};
    return switch (parts.length) {
      0 => part(common),
      1 => parts.single,
      _ => null,
    };
  }

  PhotoChoices<T> aimedAt(int? photoId) =>
      PhotoChoices(common: common, byPhoto: byPhoto, targetId: photoId);

  /// Changes the target, or all photos when there is none.
  PhotoChoices<T> changed(T Function(T value) change) {
    final target = targetId;
    if (target != null) {
      return PhotoChoices(
        common: common,
        byPhoto: {...byPhoto, target: change(of(target))},
        targetId: target,
      );
    }
    final all = change(common);
    return PhotoChoices(
      common: all,
      byPhoto: {
        for (final MapEntry(:key, :value) in byPhoto.entries)
          if (change(value) != all) key: change(value),
      },
    );
  }
}
