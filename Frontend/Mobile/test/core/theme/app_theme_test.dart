// Ticket FL-F2-01 — Tema y tokens.
// Refs: PWA styles/_tokens.scss, styles/_material-theme.scss; Figma DS 189:1724;
//       Material 3 móvil, escala tipográfica y espaciado a 360 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

void main() {
  group('AppThemeTokens — tokens de diseño', () {
    test('tokens claros tienen brillo claro', () {
      expect(AppThemeTokens.light.colors.brightness, Brightness.light);
    });

    test('tokens oscuros tienen brillo oscuro', () {
      expect(AppThemeTokens.dark.colors.brightness, Brightness.dark);
    });

    test('espaciado usa múltiplos de 4 dp (base 360 dp)', () {
      // Escala alineada a $sgfidm-space-* del PWA (4, 8, 12, 16, 24, 32, 48).
      expect(AppThemeTokens.light.spacing.xs, 4);
      expect(AppThemeTokens.light.spacing.sm, 8);
      expect(AppThemeTokens.light.spacing.md, 12);
      expect(AppThemeTokens.light.spacing.lg, 16);
      expect(AppThemeTokens.light.spacing.xl, 24);
      expect(AppThemeTokens.light.spacing.xxl, 32);
      expect(AppThemeTokens.light.spacing.xxxl, 48);
    });

    test('formato de radios de borde', () {
      expect(AppThemeTokens.light.shape.none, 0);
      expect(AppThemeTokens.light.shape.sm, 4);
      expect(AppThemeTokens.light.shape.md, 8);
      expect(AppThemeTokens.light.shape.lg, 12);
      expect(AppThemeTokens.light.shape.xl, 16);
      expect(AppThemeTokens.light.shape.full, double.infinity);
    });

    test('tipografía tiene todos los estilos definidos', () {
      final t = AppThemeTokens.light.typography;
      expect(t.displayLarge.fontSize, 57);
      expect(t.headlineLarge.fontSize, 32);
      expect(t.titleLarge.fontSize, 16);
      expect(t.bodyLarge.fontSize, 16);
      expect(t.labelLarge.fontSize, 14);
    });

    test('colores semánticos no son null en tema claro', () {
      final c = AppThemeTokens.light.colors;
      expect(c.primary, isNotNull);
      expect(c.surface, isNotNull);
      expect(c.error, isNotNull);
      expect(c.onSurface, isNotNull);
      expect(c.outline, isNotNull);
    });

    test('colores claros y oscuros son distintos', () {
      expect(AppThemeTokens.light.colors.primary,
          isNot(equals(AppThemeTokens.dark.colors.primary)));
      expect(AppThemeTokens.light.colors.surface,
          isNot(equals(AppThemeTokens.dark.colors.surface)));
    });

    test('colores contenedor existen para estados', () {
      final c = AppThemeTokens.light.colors;
      expect(c.primaryContainer, isNotNull);
      expect(c.secondaryContainer, isNotNull);
      expect(c.errorContainer, isNotNull);
    });
  });

  group('AppTheme — construcción de ThemeData', () {
    test('tema claro usa Material 3', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
    });

    test('tema oscuro usa Material 3', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
    });

    test('color primario claro coincide con tokens', () {
      final theme = AppTheme.light();
      expect(theme.colorScheme.primary, AppThemeTokens.light.colors.primary);
      expect(theme.primaryColor, AppThemeTokens.light.colors.primary);
    });

    test('color primario oscuro coincide con tokens', () {
      final theme = AppTheme.dark();
      expect(theme.colorScheme.primary, AppThemeTokens.dark.colors.primary);
      expect(theme.primaryColor, AppThemeTokens.dark.colors.primary);
    });

    test('superficie de fondo coincide con tokens', () {
      final theme = AppTheme.light();
      expect(theme.scaffoldBackgroundColor,
          AppThemeTokens.light.colors.surface);
    });

    test('color de tarjeta coincide con tokens', () {
      final theme = AppTheme.light();
      expect(theme.cardColor, AppThemeTokens.light.colors.surfaceContainer);
    });

    test('fromTokens construye tema desde tokens personalizados', () {
      final tokens = AppThemeTokens.light.copyWith(
        colors: AppThemeTokens.light.colors.copyWith(
          primary: const Color(0xFF0066CC),
        ),
      );
      final theme = AppTheme.fromTokens(tokens);
      expect(theme.colorScheme.primary, const Color(0xFF0066CC));
    });

    test('tema claro y oscuro tienen color primario diferente', () {
      expect(AppTheme.light().colorScheme.primary,
          isNot(equals(AppTheme.dark().colorScheme.primary)));
    });
  });

  group('SgfidmTheme — widget de tema reutilizable', () {
    testWidgets('aplica tema claro al árbol de widgets', (WidgetTester tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(
          child: Text('Hola', style: TextStyle(fontSize: 16)),
        ),
      );

      final theme = Theme.of(tester.element(find.text('Hola')));
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
    });

    testWidgets('aplica tema oscuro cuando se pasan tokens oscuros', (WidgetTester tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(
          tokens: AppThemeTokens.dark,
          child: Text('Hola', style: TextStyle(fontSize: 16)),
        ),
      );

      final theme = Theme.of(tester.element(find.text('Hola')));
      expect(theme.brightness, Brightness.dark);
    });

    testWidgets('renderiza el hijo dentro del tema', (WidgetTester tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(
          child: Text('Contenido de prueba'),
        ),
      );

      expect(find.text('Contenido de prueba'), findsOneWidget);
    });
  });

  group('sgfidmLightTheme / sgfidmDarkTheme — temas predefinidos', () {
    test('sgfidmLightTheme es un tema claro', () {
      expect(sgfidmLightTheme.brightness, Brightness.light);
      expect(sgfidmLightTheme.useMaterial3, isTrue);
    });

    test('sgfidmDarkTheme es un tema oscuro', () {
      expect(sgfidmDarkTheme.brightness, Brightness.dark);
      expect(sgfidmDarkTheme.useMaterial3, isTrue);
    });

    test('temas predefinidos coinciden con AppTheme', () {
      expect(sgfidmLightTheme.colorScheme.primary,
          AppTheme.light().colorScheme.primary);
      expect(sgfidmDarkTheme.colorScheme.primary,
          AppTheme.dark().colorScheme.primary);
    });
  });
}

extension on AppColorScheme {
  AppColorScheme copyWith({Color? primary}) {
    return AppColorScheme(
      brightness: brightness,
      primary: primary ?? this.primary,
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
      warning: warning,
      onWarning: onWarning,
      warningContainer: warningContainer,
      onWarningContainer: onWarningContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainer: surfaceContainer,
      surfaceVariant: surfaceVariant,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      scrim: scrim,
      inverseSurface: inverseSurface,
      inversePrimary: inversePrimary,
      shadow: shadow,
    );
  }
}

extension on AppThemeTokens {
  AppThemeTokens copyWith({AppColorScheme? colors}) {
    return AppThemeTokens(
      colors: colors ?? this.colors,
      typography: typography,
      spacing: spacing,
      shape: shape,
    );
  }
}
