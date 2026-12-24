/// A photo the person picked. [id] stays the same when photos are reordered.
class Photo {
  const Photo({required this.id, required this.path});

  final int id;
  final String path;

  @override
  bool operator ==(Object other) =>
      other is Photo && other.id == id && other.path == path;

  @override
  int get hashCode => Object.hash(id, path);
}
