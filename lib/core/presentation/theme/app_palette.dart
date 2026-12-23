import 'package:flutter/material.dart';

/// Every colour the app uses, in one place.
///
/// To re-brand the app, change the values here: the theme, the status
/// colours and both light and dark modes are all built from them. Text
/// colours are chosen to stay readable (WCAG AA) on the colours they sit
/// on; `test/app/accessibility_test.dart` checks text contrast on every
/// screen, so a new palette that is too faint fails it.
abstract final class AppPalette {
  // Brand: Devaswom maroon with temple gold.
  static const Color maroon = Color(0xFF7A1F2B);
  static const Color maroonDeep = Color(0xFF5A1520);
  static const Color maroonSoft = Color(0xFFF6E7E8);
  static const Color gold = Color(0xFFC99A2E);
  static const Color goldLight = Color(0xFFF2D58A);
  static const Color goldSoft = Color(0xFFFBF1D9);
  static const Color goldDeep = Color(0xFF5C4300);

  // Neutrals, slightly warm.
  static const Color ink = Color(0xFF231A1B);
  static const Color inkMuted = Color(0xFF5E5152);
  static const Color paper = Color(0xFFFCF9F7);
  static const Color card = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE8DEDC);

  // Dark mode.
  static const Color night = Color(0xFF161112);
  static const Color nightCard = Color(0xFF221A1B);
  static const Color nightLine = Color(0xFF3B2F30);
  static const Color nightInk = Color(0xFFF3ECEA);
  static const Color nightInkMuted = Color(0xFFC9BDBB);
  static const Color roseLight = Color(0xFFF2B8BE);

  // Seat and booking statuses (background, text).
  static const Color available = Color(0xFFE3F2E6);
  static const Color onAvailable = Color(0xFF1C5A2B);
  static const Color fewLeft = goldSoft;
  static const Color onFewLeft = goldDeep;
  static const Color full = Color(0xFFFBE3E1);
  static const Color onFull = Color(0xFF8C1D18);
  static const Color departed = Color(0xFFEDE7E6);
  static const Color onDeparted = inkMuted;

  static const Color availableDark = Color(0xFF1E3A25);
  static const Color onAvailableDark = Color(0xFFB5E3BF);
  static const Color fewLeftDark = Color(0xFF3D3015);
  static const Color onFewLeftDark = goldLight;
  static const Color fullDark = Color(0xFF4A1E1C);
  static const Color onFullDark = Color(0xFFF7C5C0);
  static const Color departedDark = Color(0xFF2F2828);
  static const Color onDepartedDark = nightInkMuted;
}

/// A background with the text colour that reads well on it.
@immutable
class StatusColor {
  const StatusColor(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static StatusColor lerp(StatusColor a, StatusColor b, double t) =>
      StatusColor(
        Color.lerp(a.background, b.background, t)!,
        Color.lerp(a.foreground, b.foreground, t)!,
      );
}

/// Colours for seat and booking statuses, from [AppPalette], so they follow
/// the theme and the light or dark mode. Read with `StatusColors.of(context)`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.available,
    required this.fewLeft,
    required this.full,
    required this.departed,
  });

  /// Seats free, or a confirmed booking.
  final StatusColor available;

  /// Only a few seats left, or a booking being cancelled.
  final StatusColor fewLeft;

  /// No seats left, or a cancelled booking.
  final StatusColor full;

  /// The bus has left.
  final StatusColor departed;

  static const light = StatusColors(
    available: StatusColor(AppPalette.available, AppPalette.onAvailable),
    fewLeft: StatusColor(AppPalette.fewLeft, AppPalette.onFewLeft),
    full: StatusColor(AppPalette.full, AppPalette.onFull),
    departed: StatusColor(AppPalette.departed, AppPalette.onDeparted),
  );

  static const dark = StatusColors(
    available: StatusColor(
      AppPalette.availableDark,
      AppPalette.onAvailableDark,
    ),
    fewLeft: StatusColor(AppPalette.fewLeftDark, AppPalette.onFewLeftDark),
    full: StatusColor(AppPalette.fullDark, AppPalette.onFullDark),
    departed: StatusColor(AppPalette.departedDark, AppPalette.onDepartedDark),
  );

  static StatusColors of(BuildContext context) =>
      Theme.of(context).extension<StatusColors>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  StatusColors copyWith({
    StatusColor? available,
    StatusColor? fewLeft,
    StatusColor? full,
    StatusColor? departed,
  }) => StatusColors(
    available: available ?? this.available,
    fewLeft: fewLeft ?? this.fewLeft,
    full: full ?? this.full,
    departed: departed ?? this.departed,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      available: StatusColor.lerp(available, other.available, t),
      fewLeft: StatusColor.lerp(fewLeft, other.fewLeft, t),
      full: StatusColor.lerp(full, other.full, t),
      departed: StatusColor.lerp(departed, other.departed, t),
    );
  }
}
