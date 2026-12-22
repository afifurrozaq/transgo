import 'package:material_ui/material_ui.dart';

/// TransGo Jakarta design tokens derived from DESIGN.md.
class TransGoSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double tapMin = 44;
}

class TransGoRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 9999;
}

@immutable
class TransGoColors extends ThemeExtension<TransGoColors> {
  const TransGoColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.tj,
    required this.onTj,
    required this.tjContainer,
    required this.onTjContainer,
    required this.krl,
    required this.onKrl,
    required this.krlContainer,
    required this.onKrlContainer,
    required this.mrt,
    required this.onMrt,
    required this.mrtContainer,
    required this.onMrtContainer,
    required this.lrt,
    required this.onLrt,
    required this.lrtContainer,
    required this.onLrtContainer,
    required this.mikrotrans,
    required this.ontime,
    required this.onOntime,
    required this.ontimeContainer,
    required this.onOntimeContainer,
    required this.delayed,
    required this.onDelayed,
    required this.delayedContainer,
    required this.onDelayedContainer,
    required this.disrupted,
    required this.onDisrupted,
    required this.disruptedContainer,
    required this.onDisruptedContainer,
    required this.offline,
    required this.mapBase,
    required this.mapBlock,
    required this.mapPark,
    required this.mapRoad,
    required this.mapLabel,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color tj;
  final Color onTj;
  final Color tjContainer;
  final Color onTjContainer;
  final Color krl;
  final Color onKrl;
  final Color krlContainer;
  final Color onKrlContainer;
  final Color mrt;
  final Color onMrt;
  final Color mrtContainer;
  final Color onMrtContainer;
  final Color lrt;
  final Color onLrt;
  final Color lrtContainer;
  final Color onLrtContainer;
  final Color mikrotrans;
  final Color ontime;
  final Color onOntime;
  final Color ontimeContainer;
  final Color onOntimeContainer;
  final Color delayed;
  final Color onDelayed;
  final Color delayedContainer;
  final Color onDelayedContainer;
  final Color disrupted;
  final Color onDisrupted;
  final Color disruptedContainer;
  final Color onDisruptedContainer;
  final Color offline;
  final Color mapBase;
  final Color mapBlock;
  final Color mapPark;
  final Color mapRoad;
  final Color mapLabel;

  static const TransGoColors light = TransGoColors(
    primary: Color(0xFF0F172A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE2E8F0),
    onPrimaryContainer: Color(0xFF0F172A),
    secondary: Color(0xFF334155),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFF1F5F9),
    onSecondaryContainer: Color(0xFF1E293B),
    background: Color(0xFFFFFFFF),
    onBackground: Color(0xFF0F172A),
    surface: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFF1F5F9),
    surfaceContainerHigh: Color(0xFFE2E8F0),
    surfaceContainerHighest: Color(0xFFCBD5E1),
    onSurface: Color(0xFF0F172A),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFFCBD5E1),
    tj: Color(0xFF2151DA),
    onTj: Color(0xFFFFFFFF),
    tjContainer: Color(0xFFDCE1FF),
    onTjContainer: Color(0xFF001551),
    krl: Color(0xFFB91C1C),
    onKrl: Color(0xFFFFFFFF),
    krlContainer: Color(0xFFFFDAD6),
    onKrlContainer: Color(0xFF410002),
    mrt: Color(0xFF006C4E),
    onMrt: Color(0xFFFFFFFF),
    mrtContainer: Color(0xFFBDFFDF),
    onMrtContainer: Color(0xFF002115),
    lrt: Color(0xFFAC3400),
    onLrt: Color(0xFFFFFFFF),
    lrtContainer: Color(0xFFFFDBD0),
    onLrtContainer: Color(0xFF390C00),
    mikrotrans: Color(0xFF0E7490),
    ontime: Color(0xFF006D30),
    onOntime: Color(0xFFFFFFFF),
    ontimeContainer: Color(0xFFC5FFCA),
    onOntimeContainer: Color(0xFF00210A),
    delayed: Color(0xFF9B4500),
    onDelayed: Color(0xFFFFFFFF),
    delayedContainer: Color(0xFFFFDBCA),
    onDelayedContainer: Color(0xFF331200),
    disrupted: Color(0xFFB91C1C),
    onDisrupted: Color(0xFFFFFFFF),
    disruptedContainer: Color(0xFFFFDAD6),
    onDisruptedContainer: Color(0xFF410002),
    offline: Color(0xFF475569),
    mapBase: Color(0xFFF3EFE6),
    mapBlock: Color(0xFFE7E2D8),
    mapPark: Color(0xFFA8D592),
    mapRoad: Color(0xFFFFFFFF),
    mapLabel: Color(0xFF64748B),
  );

  static const TransGoColors dark = TransGoColors(
    primary: Color(0xFFF8FAFC),
    onPrimary: Color(0xFF0F172A),
    primaryContainer: Color(0xFF1E293B),
    onPrimaryContainer: Color(0xFFF8FAFC),
    secondary: Color(0xFFCBD5E1),
    onSecondary: Color(0xFF0F172A),
    secondaryContainer: Color(0xFF1E293B),
    onSecondaryContainer: Color(0xFFE2E8F0),
    background: Color(0xFF0B0F17),
    onBackground: Color(0xFFF8FAFC),
    surface: Color(0xFF0B0F17),
    surfaceContainerLowest: Color(0xFF06090F),
    surfaceContainerLow: Color(0xFF111827),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF273549),
    surfaceContainerHighest: Color(0xFF334155),
    onSurface: Color(0xFFF8FAFC),
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFF334155),
    tj: Color(0xFFB7C4FF),
    onTj: Color(0xFF002682),
    tjContainer: Color(0xFF0039B5),
    onTjContainer: Color(0xFFDCE1FF),
    krl: Color(0xFFFFB4AB),
    onKrl: Color(0xFF690005),
    krlContainer: Color(0xFF93000B),
    onKrlContainer: Color(0xFFFFDAD6),
    mrt: Color(0xFF6ADBAE),
    onMrt: Color(0xFF003827),
    mrtContainer: Color(0xFF00513A),
    onMrtContainer: Color(0xFFBDFFDF),
    lrt: Color(0xFFFFB59D),
    onLrt: Color(0xFF5D1800),
    lrtContainer: Color(0xFF832600),
    onLrtContainer: Color(0xFFFFDBD0),
    mikrotrans: Color(0xFF67E8F9),
    ontime: Color(0xFF79DB8D),
    onOntime: Color(0xFF003916),
    ontimeContainer: Color(0xFF005323),
    onOntimeContainer: Color(0xFFC5FFCA),
    delayed: Color(0xFFFFB68E),
    onDelayed: Color(0xFF532200),
    delayedContainer: Color(0xFF763300),
    onDelayedContainer: Color(0xFFFFDBCA),
    disrupted: Color(0xFFFFB4AB),
    onDisrupted: Color(0xFF690005),
    disruptedContainer: Color(0xFF93000B),
    onDisruptedContainer: Color(0xFFFFDAD6),
    offline: Color(0xFF94A3B8),
    mapBase: Color(0xFF111827),
    mapBlock: Color(0xFF0B0F17),
    mapPark: Color(0xFF133322),
    mapRoad: Color(0xFF233044),
    mapLabel: Color(0xFF94A3B8),
  );

  @override
  TransGoColors copyWith({
    Color? primary,
    Color? onPrimary,
  }) {
    return this;
  }

  @override
  TransGoColors lerp(ThemeExtension<TransGoColors>? other, double t) {
    if (other is! TransGoColors) return this;
    return t < 0.5 ? this : other;
  }
}

extension TransGoThemeContext on BuildContext {
  TransGoColors get tgColors =>
      Theme.of(this).extension<TransGoColors>() ?? TransGoColors.light;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class TransGoTypography {
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle headlineLg(Color color) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 30 / 24,
        letterSpacing: -0.4,
        color: color,
      );

  static TextStyle headlineMd(Color color) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 26 / 20,
        letterSpacing: -0.25,
        color: color,
      );

  static TextStyle titleLg(Color color) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 22 / 16,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle bodyMd(Color color) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: color,
      );

  static TextStyle labelMd(Color color) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 18 / 14,
        color: color,
      );

  static TextStyle labelSm(Color color) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 16 / 12,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle monoSm(Color color) => TextStyle(
        fontFamily: 'monospace',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 16 / 13,
        letterSpacing: 0.8,
        color: color,
        fontFeatures: tabular,
      );
}

ThemeData buildTransGoTheme(Brightness brightness) {
  final c = brightness == Brightness.dark
      ? TransGoColors.dark
      : TransGoColors.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      primaryContainer: c.primaryContainer,
      onPrimaryContainer: c.onPrimaryContainer,
      secondary: c.secondary,
      onSecondary: c.onSecondary,
      secondaryContainer: c.secondaryContainer,
      onSecondaryContainer: c.onSecondaryContainer,
      error: c.disrupted,
      onError: c.onDisrupted,
      errorContainer: c.disruptedContainer,
      onErrorContainer: c.onDisruptedContainer,
      surface: c.surface,
      onSurface: c.onSurface,
      onSurfaceVariant: c.onSurfaceVariant,
      outline: c.outline,
      outlineVariant: c.outlineVariant,
    ),
    extensions: [c],
  );
}
