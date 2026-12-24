import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/connection/domain/entities/connection_status.dart';
import 'package:memora/features/connection/presentation/viewmodels/connection_notice_view_model.dart';
import 'package:memora/features/connection/presentation/viewmodels/connection_view_model.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('ConnectionNoticeViewModel', () {
    test('should say nothing when the internet was there all along', () async {
      // Arrange
      final fakes = EditorFakes();
      final container = fakes.container()
        ..listen(connectionNoticeViewModelProvider, (_, _) {});
      container.read(connectionViewModelProvider.notifier).resume();

      // Act
      fakes.connection.internet = true;
      await container.pump();

      // Assert
      expect(
        container.read(connectionViewModelProvider),
        ConnectionStatus.online,
      );
      expect(container.read(connectionNoticeViewModelProvider), isNull);
    });
  });
}
