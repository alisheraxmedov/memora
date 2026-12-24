import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:memora/features/connection/data/services/internet_check_service.dart';

void main() {
  group('InternetCheckService', () {
    testWidgets('should tell when the internet goes and comes back', (
      tester,
    ) async {
      // Arrange
      var hasInternet = true;
      final service = InternetCheckService.on(
        InternetConnection.createInstance(
          checkInterval: InternetCheckService.onlineInterval,
          customConnectivityCheck: (option) async =>
              InternetCheckResult(option: option, isSuccess: hasInternet),
        ),
      );
      final heard = <bool>[];
      final watching = service.watch().listen(heard.add);
      await tester.pump();

      // Act
      hasInternet = false;
      await tester.pump(InternetCheckService.onlineInterval);
      await tester.pump();
      hasInternet = true;
      await tester.pump(InternetCheckService.offlineInterval);
      await tester.pump();

      // Assert
      expect(heard, [true, false, true]);

      // The clock of the test stands still, so nothing is awaited here.
      unawaited(watching.cancel());
      unawaited(service.dispose());
      await tester.pump();
    });
  });
}
