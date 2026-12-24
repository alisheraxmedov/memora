/// The photos from [first] to [last] that share one picture: a pile of
/// Polaroid cards, or a single photo.
class Shot {
  const Shot(this.first, this.last);

  final int first;
  final int last;

  @override
  bool operator ==(Object other) =>
      other is Shot && other.first == first && other.last == last;

  @override
  int get hashCode => Object.hash(first, last);
}
