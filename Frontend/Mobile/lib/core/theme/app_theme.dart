// Ticket FL-F2-01 — Tema y tokens.
// Refs: PWA styles/_tokens.scss, styles/_material-theme.scss; Figma DS 189:1724;
//       Material 3 móvil, escala tipográfica y espaciado a 360 dp.

import 'package:flutter/material.dart';

/// Tokens de color semánticos (Material 3). Sin datos de dominio hardcodeados.
class AppColorScheme {
  const AppColorScheme({
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.surface,
    required this.onSurface,
    required this.surfaceContainer,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.scrim,
    required this.inverseSurface,
    required this.inversePrimary,
    required this.shadow,
  });

  final Brightness brightness;

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;

  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;

  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;

  /// Advertencia: rol semántico sin equivalente en el ColorScheme de M3;
  /// se expone a las vistas vía [SgfidmSemanticColors].
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color surface;
  final Color onSurface;
  final Color surfaceContainer;
  final Color surfaceVariant;
  final Color onSurfaceVariant;

  final Color outline;
  final Color outlineVariant;
  final Color scrim;
  final Color inverseSurface;
  final Color inversePrimary;
  final Color shadow;

  /// Construye un [ColorScheme] de Material 3 a partir de estos tokens.
  ColorScheme toColorScheme() => ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainer: surfaceContainer,
        surfaceContainerHighest: surfaceVariant,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        scrim: scrim,
        inverseSurface: inverseSurface,
        inversePrimary: inversePrimary,
        shadow: shadow,
      );
}

/// Tokens tipográficos para móvil (360 dp de ancho de referencia).
class AppTypographyTokens {
  const AppTypographyTokens({
    required this.displayLarge,
    required this.displayMedium,
    required this.displaySmall,
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });

  final TextStyle displayLarge;
  final TextStyle displayMedium;
  final TextStyle displaySmall;
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;

  /// Construye un [TextTheme] de Material 3 a partir de estos tokens.
  TextTheme toTextTheme() => TextTheme(
        displayLarge: displayLarge,
        displayMedium: displayMedium,
        displaySmall: displaySmall,
        headlineLarge: headlineLarge,
        headlineMedium: headlineMedium,
        headlineSmall: headlineSmall,
        titleLarge: titleLarge,
        titleMedium: titleMedium,
        titleSmall: titleSmall,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
        labelSmall: labelSmall,
      );
}

/// Tokens de espaciado para móvil (multiplos de 4 dp, base 360 dp).
class AppSpacingTokens {
  const AppSpacingTokens({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;
}

/// Tokens de forma (radios de borde) para móvil.
class AppShapeTokens {
  const AppShapeTokens({
    required this.none,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.full,
  });

  final double none;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double full;
}

/// Extensión de tema con la escala de espaciado del DS.
///
/// Las vistas la consumen vía `context.spacing` (ver [SgfidmThemeContext])
/// para que un ajuste de [AppSpacingTokens] se refleje sin tocar cada página.
class SgfidmSpacingTheme extends ThemeExtension<SgfidmSpacingTheme> {
  const SgfidmSpacingTheme({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.xxxl,
  });

  factory SgfidmSpacingTheme.fromTokens(AppSpacingTokens tokens) =>
      SgfidmSpacingTheme(
        xs: tokens.xs,
        sm: tokens.sm,
        md: tokens.md,
        lg: tokens.lg,
        xl: tokens.xl,
        xxl: tokens.xxl,
        xxxl: tokens.xxxl,
      );

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double xxxl;

  @override
  SgfidmSpacingTheme copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? xxxl,
  }) =>
      SgfidmSpacingTheme(
        xs: xs ?? this.xs,
        sm: sm ?? this.sm,
        md: md ?? this.md,
        lg: lg ?? this.lg,
        xl: xl ?? this.xl,
        xxl: xxl ?? this.xxl,
        xxxl: xxxl ?? this.xxxl,
      );

  @override
  SgfidmSpacingTheme lerp(SgfidmSpacingTheme? other, double t) {
    if (other == null) return this;
    double lerpValue(double a, double b) => a + (b - a) * t;
    return SgfidmSpacingTheme(
      xs: lerpValue(xs, other.xs),
      sm: lerpValue(sm, other.sm),
      md: lerpValue(md, other.md),
      lg: lerpValue(lg, other.lg),
      xl: lerpValue(xl, other.xl),
      xxl: lerpValue(xxl, other.xxl),
      xxxl: lerpValue(xxxl, other.xxxl),
    );
  }
}

/// Extensión de tema con los radios de borde del DS (`context.shape`).
class SgfidmShapeTheme extends ThemeExtension<SgfidmShapeTheme> {
  const SgfidmShapeTheme({
    required this.none,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.full,
  });

  factory SgfidmShapeTheme.fromTokens(AppShapeTokens tokens) =>
      SgfidmShapeTheme(
        none: tokens.none,
        sm: tokens.sm,
        md: tokens.md,
        lg: tokens.lg,
        xl: tokens.xl,
        full: tokens.full,
      );

  final double none;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double full;

  BorderRadius get radiusSm => BorderRadius.circular(sm);
  BorderRadius get radiusMd => BorderRadius.circular(md);
  BorderRadius get radiusLg => BorderRadius.circular(lg);
  BorderRadius get radiusXl => BorderRadius.circular(xl);

  @override
  SgfidmShapeTheme copyWith({
    double? none,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? full,
  }) =>
      SgfidmShapeTheme(
        none: none ?? this.none,
        sm: sm ?? this.sm,
        md: md ?? this.md,
        lg: lg ?? this.lg,
        xl: xl ?? this.xl,
        full: full ?? this.full,
      );

  @override
  SgfidmShapeTheme lerp(SgfidmShapeTheme? other, double t) {
    if (other == null) return this;
    double lerpValue(double a, double b) {
      if (a.isInfinite || b.isInfinite) return t < 0.5 ? a : b;
      return a + (b - a) * t;
    }

    return SgfidmShapeTheme(
      none: lerpValue(none, other.none),
      sm: lerpValue(sm, other.sm),
      md: lerpValue(md, other.md),
      lg: lerpValue(lg, other.lg),
      xl: lerpValue(xl, other.xl),
      full: lerpValue(full, other.full),
    );
  }
}

/// Rol semántico de advertencia, sin equivalente en el ColorScheme de M3.
class SgfidmSemanticColors extends ThemeExtension<SgfidmSemanticColors> {
  const SgfidmSemanticColors({
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
  });

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  @override
  SgfidmSemanticColors copyWith({
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
  }) =>
      SgfidmSemanticColors(
        warning: warning ?? this.warning,
        onWarning: onWarning ?? this.onWarning,
        warningContainer: warningContainer ?? this.warningContainer,
        onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      );

  @override
  SgfidmSemanticColors lerp(SgfidmSemanticColors? other, double t) {
    if (other == null) return this;
    return SgfidmSemanticColors(
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
    );
  }
}

/// Accesos cortos a las extensiones del DS desde cualquier [BuildContext].
///
/// Sin tema del DS (tests o previews con `MaterialApp` pelado) se usa la
/// escala por defecto de [AppThemeTokens.light] para no romper el árbol.
extension SgfidmThemeContext on BuildContext {
  SgfidmSpacingTheme get spacing =>
      Theme.of(this).extension<SgfidmSpacingTheme>() ??
      const SgfidmSpacingTheme(
        xs: 4,
        sm: 8,
        md: 12,
        lg: 16,
        xl: 24,
        xxl: 32,
        xxxl: 48,
      );

  SgfidmShapeTheme get shape =>
      Theme.of(this).extension<SgfidmShapeTheme>() ??
      const SgfidmShapeTheme(
        none: 0,
        sm: 4,
        md: 8,
        lg: 12,
        xl: 16,
        full: double.infinity,
      );

  SgfidmSemanticColors get semanticColors =>
      Theme.of(this).extension<SgfidmSemanticColors>() ??
      const SgfidmSemanticColors(
        warning: Color(0xFF8A6414),
        onWarning: Color(0xFFFFFFFF),
        warningContainer: Color(0xFFF4ECD8),
        onWarningContainer: Color(0xFF54400D),
      );
}

/// Conjunto completo de tokens de diseño (colores, tipografía, espaciado, forma).
class AppThemeTokens {
  const AppThemeTokens({
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.shape,
  });

  final AppColorScheme colors;
  final AppTypographyTokens typography;
  final AppSpacingTokens spacing;
  final AppShapeTokens shape;

  /// Paleta clara predeterminada (Material 3, modo claro).
  static const AppThemeTokens light = AppThemeTokens(
    colors: AppColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF6750A4),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFADD8FF),
      onPrimaryContainer: Color(0xFF211843),
      secondary: Color(0xFF625B71),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFE8DEF8),
      onSecondaryContainer: Color(0xFF1D192B),
      tertiary: Color(0xFF7D5260),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFFD8E4),
      onTertiaryContainer: Color(0xFF331B23),
      error: Color(0xFFB3261E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF9DEDC),
      onErrorContainer: Color(0xFF410E0B),
      warning: Color(0xFF8A6414),
      onWarning: Color(0xFFFFFFFF),
      warningContainer: Color(0xFFF4ECD8),
      onWarningContainer: Color(0xFF54400D),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1C1B1F),
      surfaceContainer: Color(0xFFFFFFFF),
      surfaceVariant: Color(0xFFE7E0EC),
      onSurfaceVariant: Color(0xFF49454F),
      outline: Color(0xFF79747E),
      outlineVariant: Color(0xFFC7C5CF),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF313033),
      inversePrimary: Color(0xFFD0BCFF),
      shadow: Color(0xFF000000),
    ),
    typography: AppTypographyTokens(
      displayLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        height: 1.12,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.16,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 36,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.22,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 32,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 28,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.29,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 24,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.32,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.5,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.14,
        height: 1.43,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.43,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.33,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.33,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.45,
      ),
    ),
    spacing: AppSpacingTokens(
      xs: 4,
      sm: 8,
      md: 12,
      lg: 16,
      xl: 24,
      xxl: 32,
      xxxl: 48,
    ),
    shape: AppShapeTokens(
      none: 0,
      sm: 4,
      md: 8,
      lg: 12,
      xl: 16,
      full: double.infinity,
    ),
  );

  /// Paleta oscura predeterminada (Material 3, modo oscuro).
  static const AppThemeTokens dark = AppThemeTokens(
    colors: AppColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFD0BCFF),
      onPrimary: Color(0xFF381E72),
      primaryContainer: Color(0xFF4F378B),
      onPrimaryContainer: Color(0xFFEADDFF),
      secondary: Color(0xFFCCC2DC),
      onSecondary: Color(0xFF332E41),
      secondaryContainer: Color(0xFF4A4458),
      onSecondaryContainer: Color(0xFFE8DEF8),
      tertiary: Color(0xFFEFB8C8),
      onTertiary: Color(0xFF492532),
      tertiaryContainer: Color(0xFF633B48),
      onTertiaryContainer: Color(0xFFFFD8E4),
      error: Color(0xFFF2B8B5),
      onError: Color(0xFF601410),
      errorContainer: Color(0xFF8C1D18),
      onErrorContainer: Color(0xFFF9DEDC),
      warning: Color(0xFFE8B44A),
      onWarning: Color(0xFF3A2A04),
      warningContainer: Color(0xFF5C4712),
      onWarningContainer: Color(0xFFF9E7C3),
      surface: Color(0xFF1C1B1F),
      onSurface: Color(0xFFE6E1E5),
      surfaceContainer: Color(0xFF2A292E),
      surfaceVariant: Color(0xFF49454F),
      onSurfaceVariant: Color(0xFFCAC4D0),
      outline: Color(0xFF938F99),
      outlineVariant: Color(0xFF49454F),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE6E1E5),
      inversePrimary: Color(0xFF6750A4),
      shadow: Color(0xFF000000),
    ),
    typography: AppTypographyTokens(
      displayLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        height: 1.12,
      ),
      displayMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.16,
      ),
      displaySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 36,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.22,
      ),
      headlineLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 32,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.25,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 28,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.29,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 24,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        height: 1.32,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.5,
      ),
      titleMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.14,
        height: 1.43,
      ),
      titleSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.5,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        height: 1.43,
      ),
      bodySmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        height: 1.33,
      ),
      labelLarge: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.43,
      ),
      labelMedium: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.33,
      ),
      labelSmall: TextStyle(
        fontFamily: 'Roboto',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        height: 1.45,
      ),
    ),
    spacing: AppSpacingTokens(
      xs: 4,
      sm: 8,
      md: 12,
      lg: 16,
      xl: 24,
      xxl: 32,
      xxxl: 48,
    ),
    shape: AppShapeTokens(
      none: 0,
      sm: 4,
      md: 8,
      lg: 12,
      xl: 16,
      full: double.infinity,
    ),
  );
}

/// Fábrica de [ThemeData] Material 3 a partir de [AppThemeTokens].
class AppTheme {
  const AppTheme._();

  /// Construye un [ThemeData] claro usando los tokens por defecto.
  static ThemeData light() => _build(AppThemeTokens.light);

  /// Construye un [ThemeData] oscuro usando los tokens por defecto.
  static ThemeData dark() => _build(AppThemeTokens.dark);

  /// Construye un [ThemeData] personalizado a partir de tokens arbitrarios.
  static ThemeData fromTokens(AppThemeTokens tokens) => _build(tokens);

  static ThemeData _build(AppThemeTokens tokens) {
    final colorScheme = tokens.colors.toColorScheme();
    final textTheme = tokens.typography.toTextTheme();

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.colors.brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        SgfidmSpacingTheme.fromTokens(tokens.spacing),
        SgfidmShapeTheme.fromTokens(tokens.shape),
        SgfidmSemanticColors(
          warning: tokens.colors.warning,
          onWarning: tokens.colors.onWarning,
          warningContainer: tokens.colors.warningContainer,
          onWarningContainer: tokens.colors.onWarningContainer,
        ),
      ],
      primaryColor: tokens.colors.primary,
      scaffoldBackgroundColor: tokens.colors.surface,
      cardColor: tokens.colors.surfaceContainer,
      dividerColor: tokens.colors.outlineVariant,
      focusColor: tokens.colors.primary.withValues(alpha: 0.12),
      hoverColor: tokens.colors.primary.withValues(alpha: 0.08),
      splashColor: tokens.colors.primary.withValues(alpha: 0.12),
      highlightColor: tokens.colors.primary.withValues(alpha: 0.10),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.colors.primary,
          foregroundColor: tokens.colors.onPrimary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
          elevation: 1,
          disabledBackgroundColor: tokens.colors.surfaceVariant,
          disabledForegroundColor: tokens.colors.onSurfaceVariant,
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.colors.primary,
          foregroundColor: tokens.colors.onPrimary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.colors.primary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          side: BorderSide(
            color: tokens.colors.outline,
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.colors.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.sm),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.colors.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(
            color: tokens.colors.outline,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(
            color: tokens.colors.outline,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(
            color: tokens.colors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(
            color: tokens.colors.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(
            color: tokens.colors.error,
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.lg,
          vertical: tokens.spacing.lg,
        ),
      ),

      cardTheme: CardThemeData(
        color: tokens.colors.surfaceContainer,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.lg),
        ),
        margin: EdgeInsets.symmetric(vertical: tokens.spacing.sm),
      ),

      dividerTheme: DividerThemeData(
        color: tokens.colors.outlineVariant,
        thickness: 1,
        space: tokens.spacing.lg,
      ),

      listTileTheme: ListTileThemeData(
        tileColor: tokens.colors.surface,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: tokens.colors.surfaceContainer,
        selectedItemColor: tokens.colors.primary,
        unselectedItemColor: tokens.colors.onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: textTheme.labelSmall,
        unselectedLabelStyle: textTheme.labelSmall,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: tokens.colors.surfaceContainer,
        foregroundColor: tokens.colors.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(
          color: tokens.colors.onSurface,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: tokens.colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.lg),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.colors.inverseSurface,
          borderRadius: BorderRadius.circular(tokens.shape.sm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: tokens.colors.inversePrimary,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.colors.surfaceContainer,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: tokens.colors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.surfaceVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.surface;
        }),
        checkColor: WidgetStateProperty.all(tokens.colors.onPrimary),
        side: BorderSide(
          color: tokens.colors.outline,
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.sm),
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.surfaceVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.surfaceVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary.withValues(alpha: 0.5);
          }
          return tokens.colors.surfaceVariant;
        }),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.surfaceVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.outline;
        }),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: tokens.colors.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
        ),
        textStyle: textTheme.bodyMedium,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: tokens.colors.primary,
        unselectedLabelColor: tokens.colors.onSurfaceVariant,
        indicator: BoxDecoration(
          color: tokens.colors.primaryContainer,
          borderRadius: BorderRadius.circular(tokens.shape.md),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }
}

/// Widget que aplica el tema SGFIDM al árbol de widgets.
/// Reutilizable: se envuelve la aplicación con este widget.
class SgfidmTheme extends StatelessWidget {
  const SgfidmTheme({
    super.key,
    required this.child,
    this.tokens = AppThemeTokens.light,
  });

  final Widget child;
  final AppThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.fromTokens(tokens),
      darkTheme: AppTheme.fromTokens(AppThemeTokens.dark),
      themeMode: tokens.colors.brightness == Brightness.light
          ? ThemeMode.light
          : ThemeMode.dark,
      home: child,
    );
  }
}

/// Tema claro predefinido de SGFIDM (Material 3, 360 dp).
final ThemeData sgfidmLightTheme = AppTheme.light();

/// Tema oscuro predefinido de SGFIDM (Material 3, 360 dp).
final ThemeData sgfidmDarkTheme = AppTheme.dark();
