import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Every role is set, so that no widget falls back to Flutter's own colours.
const ColorScheme _colors = ColorScheme.dark(
  primary: Color(0xFFA8C7FA),
  onPrimary: Color(0xFF0A2A5E),
  surface: Color(0xFF101113),
  onSurface: Color(0xFFE6E7EA),
  onSurfaceVariant: Color(0xFFA9ADB5),
  surfaceContainer: Color(0xFF1E1F22),
  surfaceContainerHigh: Color(0xFF26282D),
  surfaceContainerHighest: Color(0xFF2D3036),
  inverseSurface: Color(0xFFE6E7EA),
  onInverseSurface: Color(0xFF101113),
  error: Color(0xFFF2B8B5),
  scrim: Color(0x9E000000),
  secondary: Color(0xFFA8C7FA),
  onSecondary: Color(0xFF0A2A5E),
  secondaryContainer: Color(0xFF2A3850),
  onSecondaryContainer: Color(0xFFA8C7FA),
  primaryContainer: Color(0xFF2A3850),
  onPrimaryContainer: Color(0xFFA8C7FA),
  tertiary: Color(0xFFA8C7FA),
  outline: Color(0xFF5B5F67),
  outlineVariant: Color(0xFF383B42),
  surfaceTint: Colors.transparent,
);

/// The app has one look, dark, so there is one theme.
final ThemeData appTheme = ThemeData(
  colorScheme: _colors,
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(
      fixedSize: const Size.square(44),
      padding: EdgeInsets.zero,
      iconSize: 22,
      backgroundColor: _colors.surfaceContainerHigh,
      foregroundColor: _colors.onSurface,
      disabledBackgroundColor: _colors.surfaceContainer,
      disabledForegroundColor: _colors.outline,
    ),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: _colors.surfaceContainerHigh,
    barrierColor: _colors.scrim,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(32)),
    ),
  ),
  sliderTheme: SliderThemeData(
    trackHeight: 4,
    activeTrackColor: _colors.primary,
    inactiveTrackColor: _colors.surfaceContainerHighest,
    thumbColor: _colors.primary,
    overlayColor: _colors.primary.withValues(alpha: 0.12),
  ),
  extensions: const [AppTokens.dark],
  fontFamily: 'Google Sans Flex',
  fontFamilyFallback: const ['Google Sans Cyrillic'],
  textTheme: const TextTheme(
    displaySmall: TextStyle(
      fontSize: 33,
      height: 1.14,
      fontWeight: FontWeight.w500,
      letterSpacing: -0.7,
    ),
    displayMedium: TextStyle(
      fontSize: 44,
      height: 1.1,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.9,
    ),
    titleLarge: TextStyle(
      fontSize: 21,
      height: 1.25,
      fontWeight: FontWeight.w500,
    ),
    headlineMedium: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(fontSize: 16, height: 1.35),
    bodyMedium: TextStyle(fontSize: 15, height: 1.35),
    labelMedium: TextStyle(fontSize: 13, height: 1.3),
    labelSmall: TextStyle(fontSize: 12, height: 1.3),
    bodySmall: TextStyle(fontSize: 14, height: 1.3),
    labelLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
  ),
);
