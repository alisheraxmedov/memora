/// Knows whether the internet can be reached, not only whether the phone has
/// joined a network.
abstract interface class ConnectionRepository {
  /// Tells at once whether the internet is there, and again whenever that
  /// changes. It keeps checking until nobody listens.
  Stream<bool> watch();

  /// Checks right now.
  Future<bool> isOnline();
}
