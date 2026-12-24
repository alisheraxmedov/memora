import 'package:flutter_test/flutter_test.dart';
import 'package:memora/features/editor/domain/entities/slideshow_timeline.dart';

void main() {
  group('SlideshowTimeline', () {
    const short = Duration(milliseconds: 900);
    const long = Duration(milliseconds: 2400);
    const timeline = SlideshowTimeline([short, short, long]);

    test('should last three seconds per photo', () {
      expect(timeline.total, const Duration(seconds: 9));
    });

    test('should show the first photo without a transition when starting', () {
      // Act
      final moment = timeline.at(Duration.zero);

      // Assert
      expect(moment.index, 0);
      expect(moment.isTransition, isFalse);
    });

    test('should be halfway when half of the transition has passed', () {
      // Act
      final moment = timeline.at(const Duration(milliseconds: 3450));

      // Assert
      expect(moment.index, 1);
      expect(moment.progress, closeTo(0.5, 1e-9));
    });

    test('should have finished the transition when the photo has settled', () {
      // Act
      final moment = timeline.at(timeline.settled(2));

      // Assert
      expect(moment.index, 2);
      expect(moment.isTransition, isFalse);
    });

    test('should still be changing when the change is a long one', () {
      // Act
      final moment = timeline.at(const Duration(milliseconds: 7200));

      // Assert
      expect(moment.time, closeTo(0.5, 1e-9));
    });

    test('should stay on the last photo when the end is reached', () {
      expect(timeline.at(timeline.total).index, 2);
    });

    test('should end just before the first change when previewing one', () {
      // Act
      final moment = timeline.at(SlideshowTimeline.beforeChange(1));

      // Assert
      expect(moment.index, 0);
    });

    test('should grow evenly when zooming', () {
      expect(SlideshowTimeline.zoomAt(Duration.zero), 1);
      expect(
        SlideshowTimeline.zoomAt(const Duration(milliseconds: 3900)),
        closeTo(1 + SlideshowTimeline.zoomGrowth, 1e-9),
      );
    });
  });
}
