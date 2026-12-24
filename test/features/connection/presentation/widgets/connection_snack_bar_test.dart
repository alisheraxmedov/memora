import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/connection/presentation/viewmodels/connection_notice_view_model.dart';
import 'package:memora/features/connection/presentation/widgets/connection_card.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_online_music_repository.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('ConnectionSnackBar', () {
    late EditorFakes fakes;

    setUp(() => fakes = EditorFakes());

    Future<void> setInternet(WidgetTester tester, {required bool isOn}) async {
      fakes.connection.internet = isOn;
      await tester.pump();
      await tester.pumpStage();
    }

    testWidgets('should appear when the internet goes', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);

      // Act
      await setInternet(tester, isOn: false);

      // Assert
      expect(find.text('Internet uzildi'), findsOneWidget);
      await tester.pump(ConnectionNoticeViewModel.offlineTime);
      await tester.pumpStage();
      expect(find.byType(ConnectionCard), findsNothing);
    });

    testWidgets('should say so when the internet is back', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await setInternet(tester, isOn: false);

      // Act
      await setInternet(tester, isOn: true);

      // Assert
      expect(find.text('Internet qaytdi'), findsOneWidget);
      expect(find.text('Internet uzildi'), findsNothing);
      await tester.pump(ConnectionNoticeViewModel.onlineTime);
    });

    testWidgets('should go away when it is swiped up', (tester) async {
      // Arrange
      await tester.pumpEditor(fakes);
      await setInternet(tester, isOn: false);

      // Act
      await tester.fling(
        find.byType(ConnectionCard),
        const Offset(0, -60),
        800,
      );
      await tester.pumpStage();

      // Assert
      expect(find.byType(ConnectionCard), findsNothing);
    });

    testWidgets('should not follow the internet in the background', (
      tester,
    ) async {
      // Arrange
      await tester.pumpEditor(fakes);
      final before = fakes.connection.isWatched;

      // Act
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      final hidden = fakes.connection.isWatched;
      tester.binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      // Assert
      expect((before, hidden, fakes.connection.isWatched), (true, false, true));
    });

    testWidgets('should load the music by itself when the internet is back', (
      tester,
    ) async {
      // Arrange
      fakes.onlineMusic.answer = const Result.error(NoInternetFailure());
      await tester.pumpEditor(fakes);
      await tester.pickPhotos(fakes, 2);
      fakes.connection.internet = false;
      await tester.tapAndPump(find.text('Musiqa'));

      // Act
      fakes.onlineMusic.answer = const Result.ok([
        FakeOnlineMusicRepository.calm,
      ]);
      await setInternet(tester, isOn: true);

      // Assert
      expect(find.text('Sokin oqshom'), findsOneWidget);
      await tester.pump(ConnectionNoticeViewModel.onlineTime);
    });
  });
}
