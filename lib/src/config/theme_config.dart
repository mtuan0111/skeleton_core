import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lunar/calendar/Lunar.dart';
import 'package:lunar/calendar/Solar.dart';
import 'package:skeleton_core/src/animations/particle.dart';

/// Seasonal theme configuration for the app
///
/// **AUTOMATIC THEME SWITCHING:**
/// The app automatically switches themes based on the device date.
/// Themes activate 1 day before the event and deactivate after the event ends.
///
/// **MANUAL OVERRIDE:**
/// To manually set a theme, change `_manualOverride` to a specific ThemeType.
/// Set to `null` for automatic date-based switching.
///
/// Example: `static ThemeType? _manualOverride = ThemeType.christmas;`
///
/// The theme will automatically apply to:
/// - App colors (primary, secondary, tertiary)
/// - Firework particle colors
/// - Snow particles (if enabled)
/// - Fog overlay (if enabled)
/// - Card colors and UI elements
class SeasonalTheme {
  /// Manual theme override - Set to null for automatic date-based switching
  static ThemeType? _manualOverride = null;

  /// Per-ThemeType config overrides registered by the host app.
  /// Use [registerOverrides] to populate; the [config] getter prefers these
  /// over the built-in [_themes] defaults.
  static final Map<ThemeType, ThemeConfig> _configOverrides = {};

  /// Register app-specific [ThemeConfig] overrides for one or more [ThemeType]s.
  ///
  /// Call this **before** `SkeletonApp.launch()` (e.g. in `main()`) to
  /// customise colours, particles, or any other config without modifying
  /// skeleton_core.
  ///
  /// Only the entries you supply are overridden; all other themes continue to
  /// use their built-in defaults.
  ///
  /// ```dart
  /// SeasonalTheme.registerOverrides({
  ///   ThemeType.defaultTheme: ThemeConfig(
  ///     name: 'Hasto Default',
  ///     primaryColor: Color(0xFF00AE5A),
  ///     // …
  ///   ),
  /// });
  /// ```
  static void registerOverrides(Map<ThemeType, ThemeConfig> overrides) {
    _configOverrides.addAll(overrides);
  }

  /// Removes all previously registered overrides, restoring built-in defaults.
  /// Useful for testing or reset flows.
  static void clearOverrides() => _configOverrides.clear();

  /// Forces the app to use a specific theme, ignoring the date-based seasonal
  /// themes. Set to `null` to restore automatic date-based switching.
  static void setManualOverride(ThemeType? type) {
    _manualOverride = type;
  }

  /// Current active theme - Automatically determined by date or manual override
  static ThemeType get current {
    if (_manualOverride != null) return _manualOverride!;
    return _getThemeByDate();
  }

  /// Gregorian date of Lunar New Year's Day (1st day of the 1st lunar month)
  /// for the given lunar calendar [year]. Exposed so host apps can build
  /// their own activation windows around the real, moving Lunar New Year
  /// date without taking a direct dependency on the `lunar` package.
  static DateTime lunarNewYearDate(int year) {
    final solar = Lunar.fromYmd(year, 1, 1).getSolar();
    return DateTime(solar.getYear(), solar.getMonth(), solar.getDay());
  }

  /// Check if current date is within Lunar New Year period
  /// Lunar New Year (Spring Festival) is on the 1st day of 1st lunar month
  /// Theme activates 1 day before and ends 7 days after
  static bool _isLunarNewYearPeriod(DateTime date) {
    try {
      // Get current lunar date
      final solar = Solar.fromDate(date);
      solar.getLunar(); // Validate lunar date can be calculated

      // Get Lunar New Year date for current year (1st day of 1st month)
      final lunarNewYearDate = SeasonalTheme.lunarNewYearDate(date.year);

      // Check previous year's Lunar New Year (in case we're in early January)
      final prevYearDate = SeasonalTheme.lunarNewYearDate(date.year - 1);

      // Activate 1 day before and end 7 days after
      final currentYearStart =
          lunarNewYearDate.subtract(const Duration(days: 1));
      final currentYearEnd = lunarNewYearDate.add(const Duration(days: 7));

      final prevYearStart = prevYearDate.subtract(const Duration(days: 1));
      final prevYearEnd = prevYearDate.add(const Duration(days: 7));

      // Check if date falls within either period
      return (date.isAfter(currentYearStart) &&
              date.isBefore(currentYearEnd)) ||
          (date.isAfter(prevYearStart) && date.isBefore(prevYearEnd)) ||
          date.isAtSameMomentAs(currentYearStart) ||
          date.isAtSameMomentAs(currentYearEnd) ||
          date.isAtSameMomentAs(prevYearStart) ||
          date.isAtSameMomentAs(prevYearEnd);
    } catch (e) {
      // Fallback to approximate dates if lunar calculation fails
      // Typical range: late January to early February
      final month = date.month;
      final day = date.day;
      return (month == 1 && day >= 20) || (month == 2 && day <= 10);
    }
  }

  /// Determine theme based on current date
  static ThemeType _getThemeByDate() {
    final now = DateTime.now();
    final month = now.month;
    final day = now.day;

    // New Year's Day: Jan 1 (activate Dec 31, end Jan 2)
    if ((month == 12 && day == 31) || (month == 1 && day <= 1)) {
      return ThemeType.newYear;
    }

    // Lunar New Year: Variable (typically late Jan - early Feb)
    // Dynamically calculated based on lunar calendar
    // Activates 1 day before and ends 7 days after Lunar New Year's Day
    if (_isLunarNewYearPeriod(now)) {
      return ThemeType.lunarNewYear;
    }

    // Valentine's Day: Feb 14 (activate Feb 13, end Feb 15)
    if (month == 2 && day >= 13 && day <= 15) {
      return ThemeType.valentine;
    }

    // Holi: Variable (typically March)
    // 2025: Mar 14, activate Mar 13, end Mar 15
    if (month == 3 && day >= 13 && day <= 15) {
      return ThemeType.holi;
    }
    // Earth Day: Apr 22 (activate Apr 21, end Apr 23)
    if (month == 4 && day >= 21 && day <= 23) {
      return ThemeType.earthDay;
    }
    // Easter: Variable (typically late March - April)
    // 2025: Apr 20, activate Apr 19, end Apr 21
    if (month == 4 && day >= 19 && day <= 21) {
      return ThemeType.easter;
    }

    // Pride Month: June (entire month)
    if (month == 6) {
      return ThemeType.pride;
    }

    // Halloween: Oct 31 (activate Oct 30, end Nov 1)
    if ((month == 10 && day >= 30) || (month == 11 && day == 1)) {
      return ThemeType.halloween;
    }

    // Diwali: Variable (typically Oct-Nov)
    // 2025: Oct 20, activate Oct 19, end Oct 24
    if (month == 10 && day >= 19 && day <= 24) {
      return ThemeType.diwali;
    }

    // Hanukkah: Variable (typically December)
    // 2025: Dec 14-22, activate Dec 13, end Dec 23
    if (month == 12 && day >= 13 && day <= 23) {
      return ThemeType.hanukkah;
    }

    // Christmas: Dec 25 (activate Dec 24, end Dec 26)
    if (month == 12 && day >= 24 && day <= 26) {
      return ThemeType.christmas;
    }

    // Kwanzaa: Dec 26 - Jan 1 (activate Dec 26, end Jan 1)
    if ((month == 12 && day >= 26) || (month == 1 && day == 1)) {
      return ThemeType.kwanzaa;
    }

    // Default theme for all other dates
    return ThemeType.defaultTheme;
  }

  /// Get current theme configuration.
  ///
  /// Returns an app-registered override (via [registerOverrides]) if one
  /// exists for the [current] theme, otherwise falls back to the built-in
  /// default from [_themes].
  static ThemeConfig get config =>
      _configOverrides[current] ?? _themes[current]!;

  /// Looks up the [ThemeConfig] for an arbitrary [type], preferring any
  /// registered override. Unlike [config], this doesn't depend on the
  /// currently active theme — use it for previews/pickers that need to show
  /// a theme's colors without actually switching to it.
  static ThemeConfig of(ThemeType type) =>
      _configOverrides[type] ?? _themes[type]!;

  /// Available theme configurations
  static final Map<ThemeType, ThemeConfig> _themes = {
    ThemeType.defaultTheme: ThemeConfig(
      name: 'Default',
      // Softer, more natural palette: the previous colours were near-neon
      // (#00AE5A / #003369) which fought the content for attention. These are
      // desaturated toward a calmer, foliage-inspired green so UI chrome
      // recedes and gameplay reads as the focal point.
      primaryColor: const Color(0xFF2E9E67), // Muted natural green
      secondaryColor:
          const Color(0xFF265A73), // Soft deep teal (was harsh navy)
      tertiaryColor: const Color(0xFF7DB685), // Sage green accent
      fireworkColors: [
        const Color(0xFFFF6B6B), // Warm red
        const Color(0xFFFF8E53), // Warm orange
        const Color(0xFFFFA726), // Light orange
        const Color(0xFFFFD54F), // Warm yellow
        const Color(0xFFFF7043), // Deep orange
        const Color(0xFFFF5252), // Bright red
        const Color(0xFFFFAB91), // Light coral
        const Color(0xFFFFE082), // Warm gold
      ],
      enableSnow: false,
      enableFog: false,
    ),
    ThemeType.newYear: ThemeConfig(
      name: 'New Year',
      primaryColor: const Color(0xFFFFD54F), // Light gold (adjusted)
      secondaryColor: const Color(
          0xFFEEEEEE), // Very light gray (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFFFFFF), // White
      cardColor: const Color(0xFFE0E0E0), // Light silver for cards
      fireworkColors: [
        const Color(0xFFFFD700), // Gold
        const Color(0xFFC0C0C0), // Silver
        const Color(0xFFFFFFFF), // White
        const Color(0xFFFFA500), // Orange gold
        const Color(0xFFE5E4E2), // Platinum
        const Color(0xFFFFE5B4), // Peach
        const Color(0xFFF0E68C), // Khaki
        const Color(0xFFFFEFD5), // Papaya whip
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.ribbon,
    ),
    ThemeType.lunarNewYear: ThemeConfig(
      name: 'Lunar New Year',
      primaryColor: const Color(0xFFFF5252), // Bright red (adjusted)
      secondaryColor:
          const Color(0xFFFFCA28), // Bright gold (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFF6B6B), // Light red
      cardColor: const Color(0xFFFFD700), // Gold for cards
      fireworkColors: [
        const Color(0xFFFF0000), // Red
        const Color(0xFFFFD700), // Gold
        const Color(0xFFFF6B6B), // Light red
        const Color(0xFFFFE082), // Warm gold
        const Color(0xFFFF4500), // Orange red
        const Color(0xFFFFB700), // Bright gold
        const Color(0xFFFF1744), // Bright red
        const Color(0xFFFFC400), // Yellow gold
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.redEnvelope,
      snowColors: [
        const Color(0xFFD4001D), // Lucky red
        const Color(0xFFDC143C), // Crimson
        const Color(0xFFFF0000), // Bright red
        const Color(0xFFFF1744), // Vivid red
      ],
      fogColors: [
        const Color(0xFFFFD700).withValues(alpha: 0.05), // Gold tint
        const Color(0xFFFF0000).withValues(alpha: 0.02), // Red tint
        const Color(0xFFFFD700).withValues(alpha: 0.05), // Gold tint
      ],
    ),
    ThemeType.valentine: ThemeConfig(
      name: 'Valentine',
      primaryColor: const Color(0xFFFF4081), // Bright pink (adjusted)
      secondaryColor: const Color(
          0xFFFF6090), // Bright pink 2 (adjusted to match brightness)
      tertiaryColor: const Color(0xFFF48FB1), // Light pink
      cardColor: const Color(0xFFFF80AB), // Light pink for cards
      fireworkColors: [
        const Color(0xFFFF1744), // Bright pink/red
        const Color(0xFFE91E63), // Pink
        const Color(0xFFF48FB1), // Light pink
        const Color(0xFFFFFFFF), // White
        const Color(0xFFFF69B4), // Hot pink
        const Color(0xFFFF1493), // Deep pink
        const Color(0xFFFFC0CB), // Pink
        const Color(0xFFFFB6C1), // Light pink
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.heart,
      snowColors: [
        const Color(0xFFFF1744),
        const Color(0xFFE91E63),
        const Color(0xFFF48FB1),
        const Color(0xFFFF69B4),
      ],
      fogColors: [
        const Color(0xFFFF1744).withValues(alpha: 0.03), // Pink fog
        const Color(0xFFFFFFFF).withValues(alpha: 0.02), // White fog
        const Color(0xFFFF1744).withValues(alpha: 0.03), // Pink fog
      ],
    ),
    ThemeType.holi: ThemeConfig(
      name: 'Holi',
      primaryColor: const Color(0xFFFF6090), // Bright pink (adjusted)
      secondaryColor:
          const Color(0xFF4DD0E1), // Bright cyan (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFFD700), // Gold
      cardColor: const Color(0xFFBA68C8), // Light purple for cards
      fireworkColors: [
        const Color(0xFFFF1493), // Deep pink
        const Color(0xFF00CED1), // Turquoise
        const Color(0xFFFFD700), // Gold
        const Color(0xFF32CD32), // Lime green
        const Color(0xFFFF4500), // Orange red
        const Color(0xFF9B59B6), // Purple
        const Color(0xFFFFFF00), // Yellow
        const Color(0xFF00FF00), // Green
      ],
      enableSnow: false,
      enableFog: true,
      fogColors: [
        const Color(0xFFFF1493).withValues(alpha: 0.04), // Pink mist
        const Color(0xFF00CED1).withValues(alpha: 0.03), // Turquoise mist
        const Color(0xFFFFD700).withValues(alpha: 0.04), // Gold mist
      ],
    ),
    ThemeType.easter: ThemeConfig(
      name: 'Easter',
      primaryColor: const Color(0xFFCE93D8), // Light purple (adjusted)
      secondaryColor: const Color(
          0xFFFFF176), // Light yellow (adjusted to match brightness)
      tertiaryColor: const Color(0xFFE6E6FA), // Lavender
      cardColor: const Color(0xFFE6E6FA), // Lavender for cards
      fireworkColors: [
        const Color(0xFF9370DB), // Medium purple
        const Color(0xFFFFEB3B), // Yellow
        const Color(0xFFFFFFFF), // White
        const Color(0xFFE6E6FA), // Lavender
        const Color(0xFFFFC0CB), // Pink
        const Color(0xFF87CEEB), // Sky blue
        const Color(0xFF98FB98), // Pale green
        const Color(0xFFFFE4E1), // Misty rose
      ],
      enableSnow: false,
      enableFog: true,
      fogColors: [
        const Color(0xFF9370DB).withValues(alpha: 0.03),
        const Color(0xFFFFFFFF).withValues(alpha: 0.04),
        const Color(0xFFE6E6FA).withValues(alpha: 0.03),
      ],
    ),
    ThemeType.earthDay: ThemeConfig(
      name: 'Earth Day',
      primaryColor: const Color(0xFF66BB6A), // Bright green (adjusted)
      secondaryColor:
          const Color(0xFF81C784), // Light green (adjusted to match brightness)
      tertiaryColor: const Color(0xFF90EE90), // Light green
      cardColor: const Color(0xFF81C784), // Light green for cards
      fireworkColors: [
        const Color(0xFF228B22), // Forest green
        const Color(0xFF32CD32), // Lime green
        const Color(0xFF90EE90), // Light green
        const Color(0xFF00FF00), // Green
        const Color(0xFF98FB98), // Pale green
        const Color(0xFF8FBC8F), // Dark sea green
        const Color(0xFF3CB371), // Medium sea green
        const Color(0xFF00FA9A), // Medium spring green
      ],
      enableSnow: true, // Falling leaves
      enableFog: true,
      particleShape: ParticleShape.leaf,
      snowColors: [
        const Color(0xFF228B22),
        const Color(0xFF32CD32),
        const Color(0xFF90EE90),
        const Color(0xFF8FBC8F),
      ],
      fogColors: [
        const Color(0xFF228B22).withValues(alpha: 0.03),
        const Color(0xFF90EE90).withValues(alpha: 0.02),
        const Color(0xFF228B22).withValues(alpha: 0.03),
      ],
    ),
    ThemeType.pride: ThemeConfig(
      name: 'Pride',
      primaryColor: const Color(0xFFFF5252), // Bright red (adjusted)
      secondaryColor:
          const Color(0xFF42A5F5), // Bright blue (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFF8C00), // Orange
      cardColor: const Color(0xFF9B59B6), // Purple for cards
      fireworkColors: [
        const Color(0xFFE40303), // Red
        const Color(0xFFFF8C00), // Orange
        const Color(0xFFFFED00), // Yellow
        const Color(0xFF008026), // Green
        const Color(0xFF24408E), // Indigo
        const Color(0xFF732982), // Violet
        const Color(0xFFFFFFFF), // White
        const Color(0xFFFFC0CB), // Pink
      ],
      enableSnow: false,
      enableFog: false,
    ),
    ThemeType.halloween: ThemeConfig(
      name: 'Halloween',
      primaryColor: const Color(0xFFFF9800), // Bright orange (adjusted)
      secondaryColor: const Color(
          0xFFAB47BC), // Bright purple (adjusted to match brightness)
      tertiaryColor: const Color(0xFF424242), // Dark gray (adjusted from black)
      cardColor: const Color(0xFF9C27B0), // Bright purple for cards
      fireworkColors: [
        const Color(0xFFFF6600), // Orange
        const Color(0xFF9B30FF), // Purple
        const Color(0xFF00FF00), // Toxic green
        const Color(0xFFFFFFFF), // White
        const Color(0xFFFF4500), // Dark orange
        const Color(0xFF8B008B), // Dark magenta
        const Color(0xFF32CD32), // Lime green
        const Color(0xFFFFD700), // Gold
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.spider,
      snowColors: [
        const Color(0xFF000000),
        const Color(0xFF2C0056),
        const Color(0xFF4B0082),
      ],
      fogColors: [
        const Color(0xFF9B30FF).withValues(alpha: 0.05), // Purple fog
        const Color(0xFF000000).withValues(alpha: 0.03), // Dark fog
        const Color(0xFF9B30FF).withValues(alpha: 0.05), // Purple fog
      ],
    ),
    ThemeType.diwali: ThemeConfig(
      name: 'Diwali',
      primaryColor: const Color(0xFFFFCA28), // Bright gold (adjusted)
      secondaryColor:
          const Color(0xFFFF6090), // Bright pink (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFF5252), // Bright red
      cardColor: const Color(0xFFFF6090), // Bright magenta for cards
      fireworkColors: [
        const Color(0xFFFFD700), // Gold
        const Color(0xFFFF1493), // Magenta
        const Color(0xFFDC143C), // Crimson
        const Color(0xFFFF4500), // Orange red
        const Color(0xFFFFB700), // Bright gold
        const Color(0xFFFF69B4), // Hot pink
        const Color(0xFFFFA500), // Orange
        const Color(0xFFFFFFFF), // White
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.marigold,
      snowColors: [
        const Color(0xFFFFD700),
        const Color(0xFFFF8C00),
        const Color(0xFFFFA500),
      ],
      fogColors: [
        const Color(0xFFFFD700).withValues(alpha: 0.05), // Gold mist
        const Color(0xFFFF1493).withValues(alpha: 0.03), // Magenta mist
        const Color(0xFFFFD700).withValues(alpha: 0.05), // Gold mist
      ],
    ),
    ThemeType.hanukkah: ThemeConfig(
      name: 'Hanukkah',
      primaryColor: const Color(0xFF42A5F5), // Bright blue (adjusted)
      secondaryColor: const Color(
          0xFFEEEEEE), // Very light gray (adjusted to match brightness)
      tertiaryColor: const Color(0xFFC0C0C0), // Silver
      cardColor: const Color(0xFF42A5F5), // Bright blue for cards
      fireworkColors: [
        const Color(0xFF0047AB), // Cobalt blue
        const Color(0xFFFFFFFF), // White
        const Color(0xFFC0C0C0), // Silver
        const Color(0xFF87CEEB), // Sky blue
        const Color(0xFFE0E0E0), // Light silver
        const Color(0xFF4169E1), // Royal blue
        const Color(0xFFB0C4DE), // Light steel blue
        const Color(0xFFE6E6FA), // Lavender
      ],
      enableSnow: true,
      enableFog: true,
      fogColors: [
        const Color(0xFF0047AB).withValues(alpha: 0.03),
        const Color(0xFFFFFFFF).withValues(alpha: 0.04),
        const Color(0xFF0047AB).withValues(alpha: 0.03),
      ],
      snowColors: [
        Colors.white,
        const Color(0xFFE0F7FF).withValues(alpha: 0.9),
        const Color(0xFFC0C0C0).withValues(alpha: 0.7),
        const Color(0xFF87CEEB).withValues(alpha: 0.6),
      ],
    ),
    ThemeType.christmas: ThemeConfig(
      name: 'Christmas',
      primaryColor: const Color(0xFFEF5350), // Bright red (adjusted)
      secondaryColor: const Color(
          0xFF66BB6A), // Bright green (adjusted to match brightness)
      tertiaryColor: const Color(0xFFFFD700), // Gold
      cardColor: const Color(0xFF66BB6A), // Bright green for cards
      fireworkColors: [
        const Color(0xFFFF0000), // Christmas red
        const Color(0xFF00FF00), // Christmas green
        const Color(0xFFFFD700), // Gold
        const Color(0xFFFFFFFF), // White
        const Color(0xFFFF6B6B), // Light red
        const Color(0xFF90EE90), // Light green
        const Color(0xFFFFE082), // Warm gold
        const Color(0xFFC0C0C0), // Silver
      ],
      enableSnow: true,
      enableFog: true,
      particleShape: ParticleShape.snowflake,
      snowColors: [
        Colors.white,
        Colors.white.withValues(alpha: 0.9),
        Colors.white.withValues(alpha: 0.7),
        const Color(0xFFE0F7FF), // Very light blue
      ],
    ),
    ThemeType.nextChristmas: ThemeConfig(
      name: 'Next Christmas',
      // A deliberately non-traditional take: a wood cabin in a snowy forest
      // at night, rather than red/green/gold. Cool night-blues and frost for
      // the backdrop, a single warm lantern-amber accent for cards/glow, and
      // a muted pine (not the usual bright "Christmas green") for depth.
      primaryColor: const Color(0xFF16263A), // Deep midnight-blue night sky
      secondaryColor:
          const Color(0xFF3A5A66), // Frosted spruce-teal (frozen dusk)
      tertiaryColor:
          const Color(0xFFE3A85B), // Warm lantern amber (candle glow)
      cardColor: const Color(0xFF2F5C46), // Muted deep pine, not candy green
      fireworkColors: [
        const Color(0xFFFFC56B), // Warm candle gold
        const Color(0xFFFFE29A), // Pale gold shimmer
        const Color(0xFF9FD8FF), // Icy sky blue
        const Color(0xFFE8F6FF), // Frost white-blue
        const Color(0xFF5FA8D3), // Deep ice blue
        const Color(0xFF6FA085), // Muted pine green
        const Color(0xFFBFE3D0), // Pale frost-mint
        Colors.white, // Starlight / snow sparkle
      ],
      enableSnow: true,
      enableFog: true,
      // Drifting glowing bulbs (string/fairy lights) instead of the generic
      // snowflake used by [ThemeType.christmas] — the "string-light motif".
      particleShape: ParticleShape.fairyLight,
      snowColors: [
        const Color(0xFFFFC56B), // Warm amber bulb
        const Color(0xFFFFE29A), // Pale gold bulb
        const Color(0xFFBEE7FF), // Icy blue bulb
        Colors.white, // White-hot filament highlight
      ],
      fogColors: [
        const Color(0xFF16263A).withValues(alpha: 0.05), // Night-blue mist
        const Color(0xFFE3A85B)
            .withValues(alpha: 0.03), // Faint amber glow bleeding into mist
        const Color(0xFF16263A).withValues(alpha: 0.05), // Night-blue mist
      ],
    ),
    ThemeType.kwanzaa: ThemeConfig(
      name: 'Kwanzaa',
      primaryColor: const Color(0xFF616161), // Medium gray (adjusted)
      secondaryColor:
          const Color(0xFFEF5350), // Bright red (adjusted to match brightness)
      tertiaryColor: const Color(0xFF66BB6A), // Bright green (adjusted)
      cardColor: const Color(0xFF66BB6A), // Bright green for cards
      fireworkColors: [
        const Color(0xFF000000), // Black
        const Color(0xFFDC143C), // Red
        const Color(0xFF228B22), // Green
        const Color(0xFFFFD700), // Gold
        const Color(0xFF8B0000), // Dark red
        const Color(0xFF006400), // Dark green
        const Color(0xFFFF6B6B), // Light red
        const Color(0xFF90EE90), // Light green
      ],
      enableSnow: false,
      enableFog: true,
      fogColors: [
        const Color(0xFFDC143C).withValues(alpha: 0.03),
        const Color(0xFF228B22).withValues(alpha: 0.02),
        const Color(0xFFDC143C).withValues(alpha: 0.03),
      ],
    ),
  };
}

/// Theme types enum
enum ThemeType {
  defaultTheme,
  newYear,
  lunarNewYear,
  valentine,
  holi,
  earthDay,
  easter,
  pride,
  halloween,
  diwali,
  hanukkah,
  christmas,

  /// An alternate, non-traditional Christmas look: a snowy-forest wood cabin
  /// at night — icy blue-white palette + warm lantern/string-light amber,
  /// deep pine accents — instead of the classic red/green/gold set used by
  /// [christmas]. Not wired into date-based auto-switching; select it
  /// explicitly (manual override or a host-app override) alongside the
  /// existing [christmas] theme.
  nextChristmas,
  kwanzaa,
}

/// Configuration for a specific theme
class ThemeConfig {
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color tertiaryColor;
  final Color? cardColor;
  final List<Color> fireworkColors;
  final bool enableSnow;
  final bool enableFog;
  final List<Color>? snowColors;
  final List<Color>? fogColors;
  final ParticleShape particleShape;

  const ThemeConfig({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.tertiaryColor,
    this.cardColor,
    required this.fireworkColors,
    this.enableSnow = false,
    this.enableFog = false,
    this.snowColors,
    this.fogColors,
    this.particleShape = ParticleShape.circle,
  });

  /// Get colors for ColorScheme
  ColorScheme getColorScheme() {
    // Determine text colors based on background brightness for better contrast
    final onPrimary = _getContrastingTextColor(primaryColor);
    final onSecondary = _getContrastingTextColor(secondaryColor);
    final onTertiary = _getContrastingTextColor(tertiaryColor);
    final surfaceColor = cardColor ?? primaryColor;
    final onSurface = _getContrastingTextColor(surfaceColor);

    return ColorScheme.fromSeed(
      seedColor: primaryColor,
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: tertiaryColor,
      brightness: _getBrightness(primaryColor),
      onPrimary: onPrimary,
      onSecondary: onSecondary,
      onTertiary: onTertiary,
      surface: surfaceColor,
      onSurface: onSurface,
    );
  }

  /// Calculate relative luminance and determine if color is light or dark
  /// Returns dark text for bright backgrounds, white text for dark backgrounds
  Color _getContrastingTextColor(Color backgroundColor) {
    // Calculate relative luminance (WCAG formula)
    // Note: r, g, b properties return values from 0.0 to 1.0
    final r = backgroundColor.r;
    final g = backgroundColor.g;
    final b = backgroundColor.b;

    // Apply gamma correction
    final rLinear = r <= 0.03928 ? r / 12.92 : pow((r + 0.055) / 1.055, 2.4);
    final gLinear = g <= 0.03928 ? g / 12.92 : pow((g + 0.055) / 1.055, 2.4);
    final bLinear = b <= 0.03928 ? b / 12.92 : pow((b + 0.055) / 1.055, 2.4);

    final luminance = 0.2126 * rLinear + 0.7152 * gLinear + 0.0722 * bLinear;

    // WCAG AA standard for contrast:
    // - Very light colors (luminance > 0.6): use very dark text (almost black)
    // - Light colors (luminance > 0.35): use dark text (black)
    // - Dark colors (luminance <= 0.35): use white text
    // Adjusted thresholds to ensure bright theme colors get dark text
    if (luminance > 0.6) {
      return Colors.black87; // Very dark text for very bright backgrounds
    } else if (luminance > 0.35) {
      return Colors.black; // Dark text for bright backgrounds
    } else {
      return Colors.white; // White text for dark backgrounds
    }
  }

  /// Determine overall brightness of the theme
  Brightness _getBrightness(Color color) {
    // Note: r, g, b properties return values from 0.0 to 1.0
    final r = color.r;
    final g = color.g;
    final b = color.b;

    final rLinear = r <= 0.03928 ? r / 12.92 : pow((r + 0.055) / 1.055, 2.4);
    final gLinear = g <= 0.03928 ? g / 12.92 : pow((g + 0.055) / 1.055, 2.4);
    final bLinear = b <= 0.03928 ? b / 12.92 : pow((b + 0.055) / 1.055, 2.4);

    final luminance = 0.2126 * rLinear + 0.7152 * gLinear + 0.0722 * bLinear;

    // Use same threshold as text color for consistency
    // luminance > 0.35 = light theme, <= 0.35 = dark theme
    return luminance > 0.35 ? Brightness.light : Brightness.dark;
  }

  /// Get fog gradient colors
  List<Color> getFogColors() {
    return fogColors ??
        [
          Colors.white.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.02),
          Colors.white.withValues(alpha: 0.05),
        ];
  }

  /// Get snow particle colors
  List<Color> getSnowColors() {
    return snowColors ??
        [
          Colors.white,
          Colors.white.withValues(alpha: 0.9),
          Colors.white.withValues(alpha: 0.7),
          const Color(0xFFE0F7FF),
        ];
  }
}
