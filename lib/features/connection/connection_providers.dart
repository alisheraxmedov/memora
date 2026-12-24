import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repositories/connection_repository_impl.dart';
import 'data/services/internet_check_service.dart';
import 'domain/repositories/connection_repository.dart';

final connectionRepositoryProvider = Provider<ConnectionRepository>((ref) {
  final checks = InternetCheckService();
  ref.onDispose(checks.dispose);
  return ConnectionRepositoryImpl(checks);
});
