import 'package:flutter/material.dart';

/// Shared minimalist look for all Ramu apps: matte cream is the main color,
/// with hairline borders instead of shadows. Deep green is only an accent.
abstract final class RamuTheme {
  static const Color mobileAccent = Color(0xFF1F4D3A);
  static const Color posAccent = Color(0xFF1F4D3A);
  static const Color adminAccent = Color(0xFF1F4D3A);

  static const Color _canvas = Color(0xFFF3ECDF);
  static const Color _surface = Color(0xFFF9F4EA);
  static const Color _muted = Color(0xFFEBE2D1);
  static const Color _line = Color(0xFFE0D5C1);
  static const Color _ink = Color(0xFF1C1917);
  static const Color _inkSoft = Color(0xFF6B6560);

  /// Warm highlight for badges and points.
  static const Color caramel = Color(0xFFC98A3E);

  static const double radius = 16;

  static ThemeData light(Color accent) {
    final tint = Color.alphaBlend(accent.withValues(alpha: 0.10), _surface);
    final scheme = ColorScheme.fromSeed(seedColor: accent).copyWith(
      primary: accent,
      onPrimary: _surface,
      primaryContainer: tint,
      onPrimaryContainer: accent,
      tertiary: caramel,
      secondaryContainer: tint,
      onSecondaryContainer: accent,
      surface: _canvas,
      onSurface: _ink,
      onSurfaceVariant: _inkSoft,
      surfaceContainerLowest: _surface,
      surfaceContainerLow: _surface,
      surfaceContainer: _surface,
      surfaceContainerHigh: _muted,
      surfaceContainerHighest: _muted,
      surfaceTint: Colors.transparent,
      outline: const Color(0xFFCFC2AB),
      outlineVariant: _line,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    const hairline = BorderSide(color: _line);
    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 18, vertical: 14);

    return base.copyWith(
      scaffoldBackgroundColor: _canvas,
      textTheme: text.copyWith(
        headlineSmall: text.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _canvas,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: const Border(bottom: hairline),
        titleTextStyle: text.titleMedium?.copyWith(
          color: _ink,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: _surface,
        elevation: 0,
        margin: const EdgeInsets.all(4),
        clipBehavior: Clip.antiAlias,
        shape: shape.copyWith(side: hairline),
      ),
      dividerTheme: const DividerThemeData(color: _line, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: field(_line),
        enabledBorder: field(_line),
        focusedBorder: field(accent, 1.5),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          padding: buttonPadding,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          padding: buttonPadding,
          side: hairline,
          backgroundColor: _surface,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: controlShape,
          side: hairline,
          backgroundColor: _surface,
          selectedBackgroundColor: tint,
          selectedForegroundColor: accent,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: _surface,
        selectedColor: tint,
        side: hairline,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        showCheckmark: false,
      ),
      tabBarTheme: const TabBarThemeData(dividerColor: _line),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _surface,
        elevation: 0,
        height: 68,
        indicatorColor: tint,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: _surface,
        indicatorColor: tint,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: controlShape,
      ),
      dataTableTheme: DataTableThemeData(
        dividerThickness: 1,
        headingTextStyle: text.labelMedium?.copyWith(color: _inkSoft),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: _muted,
      ),
    );
  }
}
