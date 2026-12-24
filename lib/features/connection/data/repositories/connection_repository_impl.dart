import '../../domain/repositories/connection_repository.dart';
import '../services/internet_check_service.dart';

class ConnectionRepositoryImpl implements ConnectionRepository {
  const ConnectionRepositoryImpl(this._checks);

  final InternetCheckService _checks;

  @override
  Stream<bool> watch() => _checks.watch();

  @override
  Future<bool> isOnline() => _checks.isOnline();
}
