import 'color_matrix.dart';
import 'photo_filter.dart';

/// The colours of a photo: a filter and how bright it is.
class PhotoLook {
  const PhotoLook({this.filter = PhotoFilter.original, this.brightness = 0});

  /// The darkest and the brightest are this far from 0.
  static const int maxBrightness = 50;

  static const double _gain = 0.35;
  static const double _add = 36;

  final PhotoFilter filter;

  /// From -[maxBrightness] to [maxBrightness]; 0 changes nothing.
  final int brightness;

  bool get isPlain => filter == PhotoFilter.original && brightness == 0;

  ColorMatrix get matrix {
    if (brightness == 0) return filter.matrix;
    final part = brightness / maxBrightness;
    final (gain, add) = (1 + _gain * part, _add * part);
    return filter.matrix.then(
      ColorMatrix.levels(
        red: gain,
        green: gain,
        blue: gain,
        addRed: add,
        addGreen: add,
        addBlue: add,
      ),
    );
  }

  PhotoLook copyWith({PhotoFilter? filter, int? brightness}) => PhotoLook(
    filter: filter ?? this.filter,
    brightness: brightness ?? this.brightness,
  );

  @override
  bool operator ==(Object other) =>
      other is PhotoLook &&
      other.filter == filter &&
      other.brightness == brightness;

  @override
  int get hashCode => Object.hash(filter, brightness);
}
