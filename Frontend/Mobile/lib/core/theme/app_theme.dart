// Ticket FL-F2-01 — Tema y tokens.
// Corregido por FL-DT-06 — Alineación con el DS SGFIDM.
// Refs: PWA styles/_tokens.scss, styles/_material-theme.scss;
//       Docs/01-Specs/SGFIDM_DesignSystem_Specification_v1.0.md §§01.2, 02, 03, 04;
//       Material 3 móvil a 360 dp (dispositivo base Android).
//
// REGLA: M3 es referencia arquitectónica, NO plantilla. El DS es monocromático
// (primary = ink-700 #2A2A2A) y usa feedback desaturado. La paleta baseline de
// M3 (#6750A4, #B3261E, #E7E0EC, ...) está PROHIBIDA aquí.

import 'package:flutter/material.dart';

/// Tokens de color semánticos SGFIDM (traducción de `_tokens.scss` / spec §03).
///
/// Los nombres de roles M3 se conservan como puente, pero sus valores son los
/// del sistema de diseño; `tertiary` no existe en el DS y se mapea a `info`.
class AppColorScheme {
  const AppColorScheme({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceContainer,
    required this.inverseSurface,
    required this.onInverse,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.outline,
    required this.outlineVariant,
    required this.focusRing,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textDisabled,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.scrim,
    required this.shadow,
  });

  final Brightness brightness;

  // Superficies (spec §03.2).
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceContainer;
  final Color inverseSurface;
  final Color onInverse;

  // Acción y contornos.
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color outline;
  final Color outlineVariant;
  final Color focusRing;

  // Texto (spec §03.2, PWA `$sgfidm-color-text-*`).
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textDisabled;

  // Feedback: cuatro familias completas (spec §03.1).
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  final Color scrim;
  final Color shadow;

  /// Puente a Material 3. Ningún rol recibe un hue de la paleta baseline.
  ColorScheme toColorScheme() => ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        // M3 primaryContainer no existe en el DS: se usa surface-variant (ink-10).
        primaryContainer: surfaceVariant,
        onPrimaryContainer: textPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: surfaceContainer,
        onSecondaryContainer: textPrimary,
        // DEPRECADO en el DS: tertiary se mapea a info para que ningún widget
        // herede el morado M3. Usar `context.semanticColors.info`.
        tertiary: info,
        onTertiary: onInfo,
        tertiaryContainer: infoContainer,
        onTertiaryContainer: onInfoContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: textPrimary,
        surfaceContainer: surfaceContainer,
        surfaceContainerHighest: surfaceVariant,
        onSurfaceVariant: textSecondary,
        outline: outline,
        outlineVariant: outlineVariant,
        scrim: scrim,
        inverseSurface: inverseSurface,
        inversePrimary: onInverse,
        shadow: shadow,
      );
}

/// Escala tipográfica `SGFIDM/*` adaptada a 360 dp (PWA `_tokens.scss:64-78`).
///
/// Sin Display: la spec fija el tamaño máximo en 28 px (§02.4, §06.1).
/// Inter es variable font; el eje `wght` se fija explícitamente en cada estilo.
class AppTypographyTokens {
  const AppTypographyTokens({
    required this.headlineLarge,
    required this.headlineSmall,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.dataMedium,
    required this.dataSmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
    required this.tableHeader,
  });

  final TextStyle headlineLarge;
  final TextStyle headlineSmall;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle dataMedium;
  final TextStyle dataSmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;
  final TextStyle tableHeader;

  /// Convierte a [TextTheme]. `headlineMedium` se mapea a `headline/large`
  /// para conservar las pantallas de autenticación (que usan ese slot M3);
  /// los estilos sin slot M3 viven en [SgfidmTypographyTheme].
  TextTheme toTextTheme() => TextTheme(
        headlineLarge: headlineLarge,
        headlineMedium: headlineLarge,
        headlineSmall: headlineSmall,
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

/// Única escala del sistema (no hay modo oscuro tipográfico en la spec §03.3).
const AppTypographyTokens _sgfidmTypeScale = AppTypographyTokens(
  // SGFIDM/headline/large — 28/36 · 600 · -0.25
  headlineLarge: TextStyle(
    fontFamily: 'Inter',
    fontSize: 28,
    height: 36 / 28,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.25,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
  ),
  // SGFIDM/headline/small — 20/26 · 600 · -0.1
  headlineSmall: TextStyle(
    fontFamily: 'Inter',
    fontSize: 20,
    height: 26 / 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
  ),
  // SGFIDM/title/medium — 16/22 · 600 · 0
  titleMedium: TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
  ),
  // SGFIDM/title/small — 14/20 · 600 · +0.05
  titleSmall: TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.05,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
  ),
  // SGFIDM/body/large — 16/24 · 400 · 0
  bodyLarge: TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontVariations: <FontVariation>[FontVariation('wght', 400)],
  ),
  // SGFIDM/body/medium — 14/22 · 400 · 0
  bodyMedium: TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontVariations: <FontVariation>[FontVariation('wght', 400)],
  ),
  // SGFIDM/body/small — 12/18 · 400 · 0
  bodySmall: TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontVariations: <FontVariation>[FontVariation('wght', 400)],
  ),
  // SGFIDM/data/medium — 12/16 · 500 · +0.1 (códigos y montos)
  dataMedium: TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  ),
  // SGFIDM/data/small — 10/12 · 500 · +0.1 (solo en la PWA)
  dataSmall: TextStyle(
    fontFamily: 'Inter',
    fontSize: 10,
    height: 12 / 10,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  ),
  // SGFIDM/label/large — 14/20 · 500 · 0
  labelLarge: TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  ),
  // SGFIDM/label/medium — 12/18 · 500 · +0.1
  labelMedium: TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 18 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  ),
  // SGFIDM/label/small — 12/14 · 600 · +0.2
  labelSmall: TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 14 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    fontVariations: <FontVariation>[FontVariation('wght', 600)],
  ),
  // SGFIDM/table/header — 12/14 · 500 · +0.2 (CAPS en uso)
  tableHeader: TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 14 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.2,
    fontVariations: <FontVariation>[FontVariation('wght', 500)],
  ),
);

/// Tokens de espaciado para móvil (múltiplos de 4 dp, base 360 dp).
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

/// Tokens de forma. Escala permitida: 0/4/6/10/12/16/999 (spec §02.3).
/// `full` = 999 es el valor canónico del DS para pills; no se usa infinity.
class AppShapeTokens {
  const AppShapeTokens({
    required this.none,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.full,
  });

  final double none;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double full;
}

/// Extensión de tema con la escala de espaciado del DS (`context.spacing`).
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

/// Extensión de tema con los radios del DS (`context.shape`).
class SgfidmShapeTheme extends ThemeExtension<SgfidmShapeTheme> {
  const SgfidmShapeTheme({
    required this.none,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
    required this.full,
  });

  factory SgfidmShapeTheme.fromTokens(AppShapeTokens tokens) =>
      SgfidmShapeTheme(
        none: tokens.none,
        sm: tokens.sm,
        md: tokens.md,
        lg: tokens.lg,
        xl: tokens.xl,
        xxl: tokens.xxl,
        full: tokens.full,
      );

  final double none;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double xxl;
  final double full;

  BorderRadius get radiusNone => BorderRadius.circular(none);
  BorderRadius get radiusSm => BorderRadius.circular(sm);
  BorderRadius get radiusMd => BorderRadius.circular(md);
  BorderRadius get radiusLg => BorderRadius.circular(lg);
  BorderRadius get radiusXl => BorderRadius.circular(xl);
  BorderRadius get radius2xl => BorderRadius.circular(xxl);
  BorderRadius get radiusFull => BorderRadius.circular(full);

  @override
  SgfidmShapeTheme copyWith({
    double? none,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? xxl,
    double? full,
  }) =>
      SgfidmShapeTheme(
        none: none ?? this.none,
        sm: sm ?? this.sm,
        md: md ?? this.md,
        lg: lg ?? this.lg,
        xl: xl ?? this.xl,
        xxl: xxl ?? this.xxl,
        full: full ?? this.full,
      );

  @override
  SgfidmShapeTheme lerp(SgfidmShapeTheme? other, double t) {
    if (other == null) return this;
    double lerpValue(double a, double b) => a + (b - a) * t;
    return SgfidmShapeTheme(
      none: lerpValue(none, other.none),
      sm: lerpValue(sm, other.sm),
      md: lerpValue(md, other.md),
      lg: lerpValue(lg, other.lg),
      xl: lerpValue(xl, other.xl),
      xxl: lerpValue(xxl, other.xxl),
      full: lerpValue(full, other.full),
    );
  }
}

/// Familias de feedback sin slot en el `ColorScheme` de M3.
///
/// `warning` ya existía; FL-DT-06 añade `success` e `info` con la misma
/// estructura (rol / on-rol / container / on-container).
class SgfidmSemanticColors extends ThemeExtension<SgfidmSemanticColors> {
  const SgfidmSemanticColors({
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  @override
  SgfidmSemanticColors copyWith({
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
  }) =>
      SgfidmSemanticColors(
        warning: warning ?? this.warning,
        onWarning: onWarning ?? this.onWarning,
        warningContainer: warningContainer ?? this.warningContainer,
        onWarningContainer: onWarningContainer ?? this.onWarningContainer,
        success: success ?? this.success,
        onSuccess: onSuccess ?? this.onSuccess,
        successContainer: successContainer ?? this.successContainer,
        onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
        info: info ?? this.info,
        onInfo: onInfo ?? this.onInfo,
        infoContainer: infoContainer ?? this.infoContainer,
        onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      );

  @override
  SgfidmSemanticColors lerp(SgfidmSemanticColors? other, double t) {
    if (other == null) return this;
    return SgfidmSemanticColors(
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}

/// Escala `SGFIDM/*` completa como extensión de tema (`context.sgfidmType`).
///
/// Los estilos con slot en M3 también están disponibles por su nombre DS;
/// `dataMedium`, `dataSmall` y `tableHeader` solo existen aquí.
class SgfidmTypographyTheme extends ThemeExtension<SgfidmTypographyTheme> {
  const SgfidmTypographyTheme._(this.tokens);

  factory SgfidmTypographyTheme.fromTokens(AppTypographyTokens tokens) =>
      SgfidmTypographyTheme._(tokens);

  final AppTypographyTokens tokens;

  TextStyle get headlineLarge => tokens.headlineLarge;
  TextStyle get headlineSmall => tokens.headlineSmall;
  TextStyle get titleMedium => tokens.titleMedium;
  TextStyle get titleSmall => tokens.titleSmall;
  TextStyle get bodyLarge => tokens.bodyLarge;
  TextStyle get bodyMedium => tokens.bodyMedium;
  TextStyle get bodySmall => tokens.bodySmall;
  TextStyle get dataMedium => tokens.dataMedium;
  TextStyle get dataSmall => tokens.dataSmall;
  TextStyle get labelLarge => tokens.labelLarge;
  TextStyle get labelMedium => tokens.labelMedium;
  TextStyle get labelSmall => tokens.labelSmall;
  TextStyle get tableHeader => tokens.tableHeader;

  @override
  SgfidmTypographyTheme copyWith({AppTypographyTokens? tokens}) =>
      SgfidmTypographyTheme._(tokens ?? this.tokens);

  @override
  SgfidmTypographyTheme lerp(SgfidmTypographyTheme? other, double t) {
    if (other == null) return this;
    TextStyle? lerp(TextStyle a, TextStyle b) => TextStyle.lerp(a, b, t);
    return SgfidmTypographyTheme._(AppTypographyTokens(
      headlineLarge: lerp(headlineLarge, other.headlineLarge)!,
      headlineSmall: lerp(headlineSmall, other.headlineSmall)!,
      titleMedium: lerp(titleMedium, other.titleMedium)!,
      titleSmall: lerp(titleSmall, other.titleSmall)!,
      bodyLarge: lerp(bodyLarge, other.bodyLarge)!,
      bodyMedium: lerp(bodyMedium, other.bodyMedium)!,
      bodySmall: lerp(bodySmall, other.bodySmall)!,
      dataMedium: lerp(dataMedium, other.dataMedium)!,
      dataSmall: lerp(dataSmall, other.dataSmall)!,
      labelLarge: lerp(labelLarge, other.labelLarge)!,
      labelMedium: lerp(labelMedium, other.labelMedium)!,
      labelSmall: lerp(labelSmall, other.labelSmall)!,
      tableHeader: lerp(tableHeader, other.tableHeader)!,
    ));
  }
}

/// Accesos cortos a las extensiones del DS desde cualquier [BuildContext].
///
/// Sin tema del DS (tests o previews con `MaterialApp` pelado) se usa la
/// escala por defecto de [AppThemeTokens.light] para no romper el árbol.
extension SgfidmThemeContext on BuildContext {
  SgfidmSpacingTheme get spacing =>
      Theme.of(this).extension<SgfidmSpacingTheme>() ??
      SgfidmSpacingTheme.fromTokens(AppThemeTokens.light.spacing);

  SgfidmShapeTheme get shape =>
      Theme.of(this).extension<SgfidmShapeTheme>() ??
      SgfidmShapeTheme.fromTokens(AppThemeTokens.light.shape);

  SgfidmSemanticColors get semanticColors =>
      Theme.of(this).extension<SgfidmSemanticColors>() ??
      SgfidmSemanticColors(
        warning: AppThemeTokens.light.colors.warning,
        onWarning: AppThemeTokens.light.colors.onWarning,
        warningContainer: AppThemeTokens.light.colors.warningContainer,
        onWarningContainer: AppThemeTokens.light.colors.onWarningContainer,
        success: AppThemeTokens.light.colors.success,
        onSuccess: AppThemeTokens.light.colors.onSuccess,
        successContainer: AppThemeTokens.light.colors.successContainer,
        onSuccessContainer: AppThemeTokens.light.colors.onSuccessContainer,
        info: AppThemeTokens.light.colors.info,
        onInfo: AppThemeTokens.light.colors.onInfo,
        infoContainer: AppThemeTokens.light.colors.infoContainer,
        onInfoContainer: AppThemeTokens.light.colors.onInfoContainer,
      );

  SgfidmTypographyTheme get sgfidmTypography =>
      Theme.of(this).extension<SgfidmTypographyTheme>() ??
      SgfidmTypographyTheme.fromTokens(AppThemeTokens.light.typography);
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

  /// Paleta clara: valores exactos de `_tokens.scss` / spec §03.1.
  static const AppThemeTokens light = AppThemeTokens(
    colors: AppColorScheme(
      brightness: Brightness.light,
      // Superficies.
      background: Color(0xFFEDEDED),
      surface: Color(0xFFFFFFFF),
      surfaceVariant: Color(0xFFF5F5F5),
      surfaceContainer: Color(0xFFFAFAFA),
      inverseSurface: Color(0xFF1C1C1C),
      onInverse: Color(0xFFFFFFFF),
      // Acción y contornos.
      primary: Color(0xFF2A2A2A),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFFC6C6C6),
      onSecondary: Color(0xFF1C1C1C),
      outline: Color(0xFFC6C6C6),
      outlineVariant: Color(0xFFDBDBDB),
      focusRing: Color(0xFF2A2A2A),
      // Texto.
      textPrimary: Color(0xFF1C1C1C),
      textSecondary: Color(0xFF575757),
      textMuted: Color(0xFF626262),
      textDisabled: Color(0xFFA3A3A3),
      // Error.
      error: Color(0xFFA9442E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF3E2DB),
      onErrorContainer: Color(0xFF6E2A1C),
      // Éxito.
      success: Color(0xFF3E6B4F),
      onSuccess: Color(0xFFFFFFFF),
      successContainer: Color(0xFFE1EDE5),
      onSuccessContainer: Color(0xFF24402F),
      // Advertencia.
      warning: Color(0xFF8A6414),
      onWarning: Color(0xFFFFFFFF),
      warningContainer: Color(0xFFF4ECD8),
      onWarningContainer: Color(0xFF54400D),
      // Información.
      info: Color(0xFF33566E),
      onInfo: Color(0xFFFFFFFF),
      infoContainer: Color(0xFFE3EAF0),
      onInfoContainer: Color(0xFF1F3748),
      // Otros.
      scrim: Color(0xFF121212),
      shadow: Color(0xFF1A1A1A),
    ),
    typography: _sgfidmTypeScale,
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
      md: 6,
      lg: 10,
      xl: 12,
      xxl: 16,
      full: 999,
    ),
  );

  /// La spec no define modo oscuro (§03.3). Esta paleta deriva los neutros de
  /// la escala ink y conserva los hues de feedback: no introduce morado M3.
  static const AppThemeTokens dark = AppThemeTokens(
    colors: AppColorScheme(
      brightness: Brightness.dark,
      background: Color(0xFF121212),
      surface: Color(0xFF1C1C1C),
      surfaceVariant: Color(0xFF3D3D3D),
      surfaceContainer: Color(0xFF2A2A2A),
      inverseSurface: Color(0xFFF5F5F5),
      onInverse: Color(0xFF1C1C1C),
      primary: Color(0xFFF5F5F5),
      onPrimary: Color(0xFF1C1C1C),
      secondary: Color(0xFF8B8B8B),
      onSecondary: Color(0xFF121212),
      outline: Color(0xFF6E6E6E),
      outlineVariant: Color(0xFF3D3D3D),
      focusRing: Color(0xFFF5F5F5),
      textPrimary: Color(0xFFF5F5F5),
      textSecondary: Color(0xFFDBDBDB),
      textMuted: Color(0xFFA3A3A3),
      textDisabled: Color(0xFF6E6E6E),
      error: Color(0xFFA9442E),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFF3E2DB),
      onErrorContainer: Color(0xFF6E2A1C),
      success: Color(0xFF3E6B4F),
      onSuccess: Color(0xFFFFFFFF),
      successContainer: Color(0xFFE1EDE5),
      onSuccessContainer: Color(0xFF24402F),
      warning: Color(0xFF8A6414),
      onWarning: Color(0xFFFFFFFF),
      warningContainer: Color(0xFFF4ECD8),
      onWarningContainer: Color(0xFF54400D),
      info: Color(0xFF33566E),
      onInfo: Color(0xFFFFFFFF),
      infoContainer: Color(0xFFE3EAF0),
      onInfoContainer: Color(0xFF1F3748),
      scrim: Color(0xFF121212),
      shadow: Color(0xFF1A1A1A),
    ),
    typography: _sgfidmTypeScale,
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
      md: 6,
      lg: 10,
      xl: 12,
      xxl: 16,
      full: 999,
    ),
  );
}

/// Fábrica de [ThemeData] Material 3 a partir de [AppThemeTokens].
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(AppThemeTokens.light);
  static ThemeData dark() => _build(AppThemeTokens.dark);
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
        SgfidmTypographyTheme.fromTokens(tokens.typography),
        SgfidmSemanticColors(
          warning: tokens.colors.warning,
          onWarning: tokens.colors.onWarning,
          warningContainer: tokens.colors.warningContainer,
          onWarningContainer: tokens.colors.onWarningContainer,
          success: tokens.colors.success,
          onSuccess: tokens.colors.onSuccess,
          successContainer: tokens.colors.successContainer,
          onSuccessContainer: tokens.colors.onSuccessContainer,
          info: tokens.colors.info,
          onInfo: tokens.colors.onInfo,
          infoContainer: tokens.colors.infoContainer,
          onInfoContainer: tokens.colors.onInfoContainer,
        ),
      ],
      primaryColor: tokens.colors.primary,
      scaffoldBackgroundColor: tokens.colors.background,
      cardColor: tokens.colors.surface,
      dividerColor: tokens.colors.outlineVariant,
      focusColor: tokens.colors.focusRing.withValues(alpha: 0.12),
      hoverColor: tokens.colors.surfaceVariant,
      splashColor: tokens.colors.focusRing.withValues(alpha: 0.12),
      highlightColor: tokens.colors.focusRing.withValues(alpha: 0.10),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.colors.primary,
          foregroundColor: tokens.colors.onPrimary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
          elevation: 0,
          disabledBackgroundColor: tokens.colors.outlineVariant,
          disabledForegroundColor: tokens.colors.textDisabled,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.colors.primary,
          foregroundColor: tokens.colors.onPrimary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.colors.textPrimary,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          side: BorderSide(color: tokens.colors.outline, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: tokens.colors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.shape.sm),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(color: tokens.colors.outline, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(color: tokens.colors.outline, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(color: tokens.colors.focusRing, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(color: tokens.colors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
          borderSide: BorderSide(color: tokens.colors.error, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.spacing.lg,
          vertical: tokens.spacing.lg,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.lg),
          side: BorderSide(color: tokens.colors.outline, width: 1),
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
        backgroundColor: tokens.colors.surface,
        selectedItemColor: tokens.colors.primary,
        unselectedItemColor: tokens.colors.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: textTheme.labelSmall,
        unselectedLabelStyle: textTheme.labelSmall,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.colors.surface,
        foregroundColor: tokens.colors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge ?? textTheme.titleMedium,
        iconTheme: IconThemeData(color: tokens.colors.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.xl),
          side: BorderSide(color: tokens.colors.outline, width: 1),
        ),
        titleTextStyle: textTheme.titleLarge ?? textTheme.titleMedium,
        contentTextStyle: textTheme.bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.colors.inverseSurface,
          borderRadius: BorderRadius.circular(tokens.shape.sm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: tokens.colors.onInverse),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: tokens.colors.surface,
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
            return tokens.colors.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.surface;
        }),
        checkColor: WidgetStateProperty.all(tokens.colors.onPrimary),
        side: BorderSide(color: tokens.colors.outline, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.sm),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary.withValues(alpha: 0.5);
          }
          return tokens.colors.outlineVariant;
        }),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return tokens.colors.outlineVariant;
          }
          if (states.contains(WidgetState.selected)) {
            return tokens.colors.primary;
          }
          return tokens.colors.outline;
        }),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.shape.md),
        ),
        textStyle: textTheme.bodyMedium,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: tokens.colors.textPrimary,
        unselectedLabelColor: tokens.colors.textMuted,
        indicator: BoxDecoration(
          color: tokens.colors.textPrimary,
          borderRadius: BorderRadius.circular(tokens.shape.sm),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),
    );
  }
}

/// Widget que aplica el tema SGFIDM al árbol de widgets.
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
