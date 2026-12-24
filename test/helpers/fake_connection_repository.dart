import 'dart:async';

import 'package:memora/features/connection/domain/repositories/connection_repository.dart';

/// An internet that the test turns off and on.
class FakeConnectionRepository implements ConnectionRepository {
  final StreamController<bool> _changes = StreamController.broadcast();
  bool _isOnline = true;

  /// Whether somebody follows the connection now.
  bool get isWatched => _changes.hasListener;

  set internet(bool isOnline) {
    _isOnline = isOnline;
    _changes.add(isOnline);
  }

  @override
  Stream<bool> watch() => _changes.stream;

  @override
  Future<bool> isOnline() async => _isOnline;
}
