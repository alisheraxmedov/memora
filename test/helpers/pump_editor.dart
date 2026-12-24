import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/app/memora_app.dart';
import 'package:memora/core/errors/result.dart';

import 'editor_fakes.dart';

extension PumpEditor on WidgetTester {
  /// Opens the app on a 390 × 844 phone.
  Future<void> pumpEditor(EditorFakes fakes) async {
    view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(
      ProviderScope(overrides: fakes.overrides, child: const MemoraApp()),
    );
    await pump();
  }

  /// Opens the app in Russian on a 320 × 568 phone with text twice as large,
  /// and picks three photos.
  Future<void> pumpSmallRussianEditor(EditorFakes fakes) async {
    fakes.settings.language = null;
    platformDispatcher
      ..localesTestValue = const [Locale('ru')]
      ..textScaleFactorTestValue = 2;
    addTearDown(platformDispatcher.clearAllTestValues);
    await pumpEditor(fakes);
    view.physicalSize = const Size(320, 568);
    await pickPhotos(fakes, 3, button: 'Выбрать фото');
  }

  /// Lets a stage change finish. The preview and the light never stop, so
  /// pumpAndSettle would wait forever.
  Future<void> pumpStage() async {
    await pump();
    await pump(const Duration(milliseconds: 600));
  }

  /// Picks [count] photos from the home screen, whose button says [button].
  Future<void> pickPhotos(
    EditorFakes fakes,
    int count, {
    String button = 'Rasmlarni tanlash',
  }) async {
    fakes.photos.picked = Result.ok([for (var i = 0; i < count; i++) 'p$i']);
    await tap(find.text(button));
    await pumpStage();
  }

  Future<void> tapAndPump(Finder finder) async {
    await tap(finder);
    await pumpStage();
  }
}
