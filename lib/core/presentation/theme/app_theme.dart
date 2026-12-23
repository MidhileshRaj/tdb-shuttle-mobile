import 'package:flutter/material.dart';
import 'package:tbd_shuttle_mobile/core/presentation/theme/app_palette.dart';

/// Material 3 theme built from [AppPalette] (Devaswom maroon and temple
/// gold). Change colours in the palette, not here.
///
/// Touch targets default to at least 48 dp (padded tap targets, 56 dp main
/// buttons) so accessibility is the default rather than an afterthought.
abstract final class AppTheme {
  static ThemeData light() => _build(_lightScheme, StatusColors.light);

  static ThemeData dark() => _build(_darkScheme, StatusColors.dark);

  static final ColorScheme _lightScheme =
      ColorScheme.fromSeed(seedColor: AppPalette.maroon).copyWith(
        primary: AppPalette.maroon,
        onPrimary: Colors.white,
        primaryContainer: AppPalette.maroonSoft,
        onPrimaryContainer: AppPalette.maroonDeep,
        secondary: AppPalette.goldDeep,
        onSecondary: Colors.white,
        secondaryContainer: AppPalette.goldLight,
        onSecondaryContainer: AppPalette.goldDeep,
        tertiary: AppPalette.gold,
        onTertiary: AppPalette.ink,
        surface: AppPalette.paper,
        onSurface: AppPalette.ink,
        onSurfaceVariant: AppPalette.inkMuted,
        surfaceContainerLowest: AppPalette.card,
        surfaceContainerLow: AppPalette.card,
        surfaceContainer: AppPalette.card,
        surfaceContainerHigh: const Color(0xFFF5EFEC),
        surfaceContainerHighest: const Color(0xFFEFE7E4),
        outline: const Color(0xFF8E7F80),
        outlineVariant: AppPalette.line,
      );

  static final ColorScheme _darkScheme =
      ColorScheme.fromSeed(
        seedColor: AppPalette.maroon,
        brightness: Brightness.dark,
      ).copyWith(
        primary: AppPalette.roseLight,
        onPrimary: AppPalette.maroonDeep,
        primaryContainer: AppPalette.maroon,
        onPrimaryContainer: const Color(0xFFFFDADC),
        secondary: AppPalette.goldLight,
        onSecondary: AppPalette.goldDeep,
        secondaryContainer: AppPalette.fewLeftDark,
        onSecondaryContainer: AppPalette.goldLight,
        tertiary: AppPalette.goldLight,
        onTertiary: AppPalette.goldDeep,
        surface: AppPalette.night,
        onSurface: AppPalette.nightInk,
        onSurfaceVariant: AppPalette.nightInkMuted,
        surfaceContainerLowest: AppPalette.night,
        surfaceContainerLow: AppPalette.nightCard,
        surfaceContainer: AppPalette.nightCard,
        surfaceContainerHigh: const Color(0xFF2B2223),
        surfaceContainerHighest: const Color(0xFF362B2C),
        outlineVariant: AppPalette.nightLine,
      );

  static ThemeData _build(ColorScheme scheme, StatusColors status) {
    final light = scheme.brightness == Brightness.light;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme.copyWith(
      headlineSmall: base.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      labelLarge: base.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
    // The top bar carries the brand: maroon with white text in light mode,
    // a quiet dark surface in dark mode.
    final barBackground = light ? AppPalette.maroon : AppPalette.nightCard;
    final barForeground = light ? Colors.white : AppPalette.nightInk;
    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [status],
      appBarTheme: AppBarTheme(
        backgroundColor: barBackground,
        foregroundColor: barForeground,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 3,
        shadowColor: Colors.black26,
        iconTheme: IconThemeData(color: barForeground),
        actionsIconTheme: IconThemeData(color: barForeground),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
        backgroundColor: scheme.surfaceContainerLow,
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: scheme.onSecondaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: field(scheme.outline),
        enabledBorder: field(scheme.outline),
        focusedBorder: field(scheme.primary, 2),
        // Helper and error texts wrap instead of being cut off with "…"
        // (long in Malayalam, and at large font sizes).
        helperMaxLines: 4,
        errorMaxLines: 4,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.secondaryContainer,
          selectedForegroundColor: scheme.onSecondaryContainer,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        elevation: 3,
        shadowColor: Colors.black26,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: light ? AppPalette.ink : AppPalette.nightInk,
        contentTextStyle: TextStyle(
          color: light ? Colors.white : AppPalette.ink,
          fontSize: 15,
        ),
        actionTextColor: light ? AppPalette.goldLight : AppPalette.maroon,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
