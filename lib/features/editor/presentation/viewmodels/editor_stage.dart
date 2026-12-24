/// What the screen shows.
enum EditorStage {
  home,
  edit,
  music,
  animation,
  filter,
  frame,

  /// Texts and icons are put on the selected photo.
  decor,
  exporting,
  failed,
  done;

  /// Whether the video can be played now.
  bool get hasPreview => switch (this) {
    edit || music || animation || filter || frame || done => true,
    home || decor || exporting || failed => false,
  };

  /// Whether the look of a photo is being chosen, so that nothing may cover it.
  bool get isAboutLooks => this == filter || this == frame;
}
