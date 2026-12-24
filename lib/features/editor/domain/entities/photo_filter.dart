import 'color_matrix.dart';

/// The looks a photo can have, as in a camera, in the order they are offered.
enum PhotoFilter {
  original,
  bright,
  dark,
  warm,
  cool,
  vivid,
  soft,
  retro,
  mono,
  noir,
  sepia;

  ColorMatrix get matrix => switch (this) {
    original => ColorMatrix.identity,
    bright => ColorMatrix.levels(
      red: 1.12,
      green: 1.12,
      blue: 1.1,
      addRed: 14,
      addGreen: 14,
      addBlue: 14,
    ),
    dark => ColorMatrix.levels(
      red: 0.68,
      green: 0.68,
      blue: 0.74,
    ).then(ColorMatrix.contrast(1.08)),
    warm => ColorMatrix.levels(
      red: 1.12,
      green: 1.02,
      blue: 0.84,
      addRed: 6,
    ).then(ColorMatrix.saturation(1.08)),
    cool => ColorMatrix.levels(red: 0.88, green: 1, blue: 1.14, addBlue: 6),
    vivid => ColorMatrix.saturation(1.5).then(ColorMatrix.contrast(1.12)),
    soft =>
      ColorMatrix.saturation(0.82)
          .then(ColorMatrix.contrast(0.84))
          .then(ColorMatrix.levels(addRed: 14, addGreen: 10, addBlue: 14)),
    retro =>
      ColorMatrix.saturation(0.7)
          .then(ColorMatrix.contrast(0.88))
          .then(
            ColorMatrix.levels(
              red: 1.08,
              blue: 0.8,
              addRed: 10,
              addGreen: 4,
              addBlue: 26,
            ),
          ),
    mono => ColorMatrix.saturation(0),
    noir =>
      ColorMatrix.saturation(0)
          .then(ColorMatrix.contrast(1.45))
          .then(ColorMatrix.levels(addRed: -14, addGreen: -14, addBlue: -14)),
    sepia => const ColorMatrix([
      0.393, 0.769, 0.189, 0, 0, //
      0.349, 0.686, 0.168, 0, 0,
      0.272, 0.534, 0.131, 0, 0,
      0, 0, 0, 1, 0,
    ]),
  };
}
