/// The letters a text on a photo can have. [family] is the name in
/// `pubspec.yaml`.
enum OverlayFont {
  plain('Google Sans Flex', 600),
  classic('Playfair Display', 700),
  festive('Lobster', 400),
  handwriting('Caveat', 700);

  const OverlayFont(this.family, this.weight);

  final String family;

  /// From 100 to 900.
  final int weight;
}
