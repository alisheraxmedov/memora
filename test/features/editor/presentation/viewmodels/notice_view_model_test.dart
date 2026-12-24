import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/features/editor/presentation/viewmodels/notice_view_model.dart';

import '../../../../helpers/editor_fakes.dart';

void main() {
  group('NoticeViewModel', () {
    // testWidgets gives the test a clock it can move.
    testWidgets('should hide a notice when its time is over', (tester) async {
      // Arrange
      final container = EditorFakes().container();
      container
          .read(noticeViewModelProvider.notifier)
          .show(const UnexpectedFailure());
      final shown = container.read(noticeViewModelProvider);

      // Act
      await tester.pump(NoticeViewModel.visibleTime);

      // Assert
      expect(shown, const UnexpectedFailure());
      expect(container.read(noticeViewModelProvider), isNull);
    });
  });
}
