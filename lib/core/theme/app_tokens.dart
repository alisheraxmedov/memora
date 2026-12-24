import 'package:material_ui/material_ui.dart';

/// Colours of the design that have no role in [ColorScheme].
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.glow,
    required this.dialogAction,
    required this.selected,
    required this.positive,
  });

  /// The blue light behind the home screen and behind a video being made.
  final Color glow;

  /// The quieter button of a dialog.
  final Color dialogAction;

  /// Behind the chosen one of several, and behind the button of a sheet.
  final Color selected;

  /// Says that something is well again.
  final Color positive;

  static const dark = AppTokens(
    glow: Color(0xFF4270E8),
    dialogAction: Color(0xFF383B42),
    selected: Color(0xFF2A3850),
    positive: Color(0xFF8FD6A3),
  );

  @override
  AppTokens copyWith({
    Color? glow,
    Color? dialogAction,
    Color? selected,
    Color? positive,
  }) => AppTokens(
    glow: glow ?? this.glow,
    dialogAction: dialogAction ?? this.dialogAction,
    selected: selected ?? this.selected,
    positive: positive ?? this.positive,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other == null) return this;
    return AppTokens(
      glow: Color.lerp(glow, other.glow, t)!,
      dialogAction: Color.lerp(dialogAction, other.dialogAction, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      positive: Color.lerp(positive, other.positive, t)!,
    );
  }
}
