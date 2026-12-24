/// A change of colours as the 4 × 5 numbers that Flutter's colour filters
/// take: how much of red, green, blue and alpha goes into each colour, and
/// what is added to it, from 0 to 255.
class ColorMatrix {
  const ColorMatrix(this.values);

  static const ColorMatrix identity = ColorMatrix([
    1, 0, 0, 0, 0, //
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  /// Multiplies every colour by its own number and adds another to it.
  factory ColorMatrix.levels({
    double red = 1,
    double green = 1,
    double blue = 1,
    double addRed = 0,
    double addGreen = 0,
    double addBlue = 0,
  }) => ColorMatrix([
    red, 0, 0, 0, addRed, //
    0, green, 0, 0, addGreen,
    0, 0, blue, 0, addBlue,
    0, 0, 0, 1, 0,
  ]);

  /// 0 is black and white, 1 changes nothing and more makes colours stronger.
  factory ColorMatrix.saturation(double amount) {
    final r = 0.2126 * (1 - amount);
    final g = 0.7152 * (1 - amount);
    final b = 0.0722 * (1 - amount);
    return ColorMatrix([
      r + amount, g, b, 0, 0, //
      r, g + amount, b, 0, 0,
      r, g, b + amount, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }

  /// 1 changes nothing; more moves light and dark further apart.
  factory ColorMatrix.contrast(double amount) {
    final add = 127.5 * (1 - amount);
    return ColorMatrix.levels(
      red: amount,
      green: amount,
      blue: amount,
      addRed: add,
      addGreen: add,
      addBlue: add,
    );
  }

  final List<double> values;

  /// The same as this change and then [next].
  ColorMatrix then(ColorMatrix next) {
    final (a, b) = (next.values, values);
    return ColorMatrix([
      for (var row = 0; row < 4; row++)
        for (var column = 0; column < 5; column++)
          a[row * 5] * b[column] +
              a[row * 5 + 1] * b[5 + column] +
              a[row * 5 + 2] * b[10 + column] +
              a[row * 5 + 3] * b[15 + column] +
              (column == 4 ? a[row * 5 + 4] : 0),
    ]);
  }
}
