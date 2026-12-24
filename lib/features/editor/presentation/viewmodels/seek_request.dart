/// A request to move to [position]. Every request is a new one, even to the
/// same position, so two are equal only when they are the same object.
class SeekRequest {
  const SeekRequest(this.position);

  final Duration position;
}
