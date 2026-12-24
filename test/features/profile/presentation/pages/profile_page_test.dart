import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/core/errors/app_failure.dart';
import 'package:memora/core/errors/result.dart';
import 'package:memora/features/profile/domain/entities/app_language.dart';

import '../../../../helpers/editor_fakes.dart';
import '../../../../helpers/fake_saved_video_repository.dart';
import '../../../../helpers/pump_editor.dart';

void main() {
  group('ProfilePage', () {
    late EditorFakes fakes;

    setUp(() => fakes = EditorFakes());

    Future<void> openProfile(WidgetTester tester) async {
      await tester.pumpEditor(fakes);
      await tester.tapAndPump(find.byTooltip('Profil'));
      await tester.pumpStage();
    }

    testWidgets('should change the whole app when a language is chosen', (
      tester,
    ) async {
      // Arrange
      await openProfile(tester);

      // Act
      await tester.tapAndPump(find.text('Русский'));
      final title = find.text('Профиль').evaluate().length;
      await tester.tapAndPump(find.byTooltip('Назад'));
      await tester.pumpStage();

      // Assert
      expect(title, 1);
      expect(find.text('Выбрать фото'), findsOneWidget);
      expect(fakes.settings.language, AppLanguage.russian);
    });

    testWidgets('should follow the phone when its language is chosen', (
      tester,
    ) async {
      // Arrange
      tester.platformDispatcher.localesTestValue = const [Locale('en', 'GB')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await openProfile(tester);

      // Act
      await tester.tapAndPump(find.text('Telefon tili'));

      // Assert
      expect(find.text('Profile'), findsOneWidget);
      expect(fakes.settings.language, isNull);
    });

    testWidgets('should speak English when the phone speaks none of the '
        'three', (tester) async {
      // Arrange
      fakes.settings.language = null;
      tester.platformDispatcher.localesTestValue = const [Locale('de')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      // Act
      await tester.pumpEditor(fakes);

      // Assert
      expect(find.text('Choose photos'), findsOneWidget);
    });

    testWidgets('should count the videos and open them', (tester) async {
      // Arrange
      fakes.savedVideos.videos = [savedVideo(23), savedVideo(20)];
      await openProfile(tester);
      final summary = find.text('2 ta video · 9 MB').evaluate().length;

      // Act
      await tester.tapAndPump(find.text('Videolarim'));
      await tester.pumpStage();

      // Assert
      expect(summary, 1);
      expect(find.text('0:09'), findsNWidgets(2));
    });

    testWidgets('should not claim there are no videos when reading them '
        'fails', (tester) async {
      // Arrange
      fakes.savedVideos.failure = const Result.error(UnexpectedFailure());

      // Act
      await openProfile(tester);

      // Assert
      expect(find.text('Videolarim'), findsOneWidget);
      expect(find.text('Hali video yoʻq'), findsNothing);
    });
  });
}
