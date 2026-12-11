// Ticket FL-F2-01 — Tema y tokens.
// Corregido por FL-DT-06 — Alineación con el DS SGFIDM.
// Refs: PWA styles/_tokens.scss; spec §§02.3, 02.4, 03.1; Material 3 a 360 dp.
//
// Las aserciones de hex son la fuente de verdad: impiden que la paleta
// baseline de M3 (#6750A4 y afines) vuelva a colarse en el tema.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Paleta baseline de Material 3: colores del DS SGFIDM *prohibidos*.
final _m3Baseline = <Color>{
  const Color(0xFF6750A4),
  const Color(0xFFFFFFFF), // permitido como `surface` (se excluye en el bucle)
  const Color(0xFF625B71),
  const Color(0xFF7D5260),
  const Color(0xFFADD8FF),
  const Color(0xFFE8DEF8),
  const Color(0xFFFFD8E4),
  const Color(0xFFB3261E),
  const Color(0xFFF9DEDC),
  const Color(0xFF410E0B),
  const Color(0xFFE7E0EC),
  const Color(0xFF49454F),
  const Color(0xFF79747E),
  const Color(0xFFC7C5CF),
  const Color(0xFF313033),
  const Color(0xFFD0BCFF),
  const Color(0xFFCCC2DC),
  const Color(0xFFEFB8C8),
  const Color(0xFF4F378B),
  const Color(0xFF633B48),
  const Color(0xFF1C1B1F),
  const Color(0xFF331B23),
  const Color(0xFF492532),
  const Color(0xFF601410),
  const Color(0xFF8C1D18),
  const Color(0xFF5C4712),
  const Color(0xFFE8B44A),
  const Color(0xFF3A2A04),
  const Color(0xFFF9E7C3),
};

const _white = Color(0xFFFFFFFF);

int _hex(Color color) => color.toARGB32();

List<Color> _palette(AppColorScheme c) => <Color>[
      c.background,
      c.surface,
      c.surfaceVariant,
      c.surfaceContainer,
      c.inverseSurface,
      c.onInverse,
      c.primary,
      c.onPrimary,
      c.secondary,
      c.onSecondary,
      c.outline,
      c.outlineVariant,
      c.focusRing,
      c.textPrimary,
      c.textSecondary,
      c.textMuted,
      c.textDisabled,
      c.error,
      c.onError,
      c.errorContainer,
      c.onErrorContainer,
      c.success,
      c.onSuccess,
      c.successContainer,
      c.onSuccessContainer,
      c.warning,
      c.onWarning,
      c.warningContainer,
      c.onWarningContainer,
      c.info,
      c.onInfo,
      c.infoContainer,
      c.onInfoContainer,
      c.scrim,
      c.shadow,
    ];

void main() {
  group('AppThemeTokens — paleta exacta (spec §03.1 / _tokens.scss)', () {
    test('tokens claros tienen brillo claro', () {
      expect(AppThemeTokens.light.colors.brightness, Brightness.light);
      expect(AppThemeTokens.dark.colors.brightness, Brightness.dark);
    });

    test('paleta clara: superficies, acción, contornos y texto', () {
      final c = AppThemeTokens.light.colors;
      expect(_hex(c.background), 0xFFEDEDED);
      expect(_hex(c.surface), 0xFFFFFFFF);
      expect(_hex(c.surfaceVariant), 0xFFF5F5F5);
      expect(_hex(c.surfaceContainer), 0xFFFAFAFA);
      expect(_hex(c.inverseSurface), 0xFF1C1C1C);
      expect(_hex(c.onInverse), 0xFFFFFFFF);
      expect(_hex(c.primary), 0xFF2A2A2A);
      expect(_hex(c.onPrimary), 0xFFFFFFFF);
      expect(_hex(c.secondary), 0xFFC6C6C6);
      expect(_hex(c.onSecondary), 0xFF1C1C1C);
      expect(_hex(c.outline), 0xFFC6C6C6);
      expect(_hex(c.outlineVariant), 0xFFDBDBDB);
      expect(_hex(c.focusRing), 0xFF2A2A2A);
      expect(_hex(c.textPrimary), 0xFF1C1C1C);
      expect(_hex(c.textSecondary), 0xFF575757);
      expect(_hex(c.textMuted), 0xFF626262);
      expect(_hex(c.textDisabled), 0xFFA3A3A3);
      expect(_hex(c.scrim), 0xFF121212);
      expect(_hex(c.shadow), 0xFF1A1A1A);
    });

    test('paleta clara: cuatro familias de feedback', () {
      final c = AppThemeTokens.light.colors;
      expect(_hex(c.error), 0xFFA9442E);
      expect(_hex(c.onError), 0xFFFFFFFF);
      expect(_hex(c.errorContainer), 0xFFF3E2DB);
      expect(_hex(c.onErrorContainer), 0xFF6E2A1C);
      expect(_hex(c.success), 0xFF3E6B4F);
      expect(_hex(c.onSuccess), 0xFFFFFFFF);
      expect(_hex(c.successContainer), 0xFFE1EDE5);
      expect(_hex(c.onSuccessContainer), 0xFF24402F);
      expect(_hex(c.warning), 0xFF8A6414);
      expect(_hex(c.onWarning), 0xFFFFFFFF);
      expect(_hex(c.warningContainer), 0xFFF4ECD8);
      expect(_hex(c.onWarningContainer), 0xFF54400D);
      expect(_hex(c.info), 0xFF33566E);
      expect(_hex(c.onInfo), 0xFFFFFFFF);
      expect(_hex(c.infoContainer), 0xFFE3EAF0);
      expect(_hex(c.onInfoContainer), 0xFF1F3748);
    });

    test('paleta oscura: neutros ink y mismos hues de feedback', () {
      final c = AppThemeTokens.dark.colors;
      expect(_hex(c.background), 0xFF121212);
      expect(_hex(c.surface), 0xFF1C1C1C);
      expect(_hex(c.surfaceVariant), 0xFF3D3D3D);
      expect(_hex(c.surfaceContainer), 0xFF2A2A2A);
      expect(_hex(c.primary), 0xFFF5F5F5);
      expect(_hex(c.onPrimary), 0xFF1C1C1C);
      expect(_hex(c.outline), 0xFF6E6E6E);
      expect(_hex(c.outlineVariant), 0xFF3D3D3D);
      expect(_hex(c.textPrimary), 0xFFF5F5F5);
      expect(_hex(c.textSecondary), 0xFFDBDBDB);
      expect(_hex(c.error), 0xFFA9442E);
      expect(_hex(c.success), 0xFF3E6B4F);
      expect(_hex(c.warning), 0xFF8A6414);
      expect(_hex(c.info), 0xFF33566E);
    });

    test('ningún rol usa la paleta baseline de M3 (anti-morado)', () {
      for (final tokens in <AppThemeTokens>[
        AppThemeTokens.light,
        AppThemeTokens.dark,
      ]) {
        for (final color in _palette(tokens.colors)) {
          if (color != _white) {
            expect(
              _m3Baseline.contains(color),
              isFalse,
              reason: 'Hex ${color.toARGB32().toRadixString(16)} es de la '
                  'paleta M3 baseline, no del DS SGFIDM',
            );
          }
          final hsv = HSVColor.fromColor(color);
          if (hsv.saturation > 0.08) {
            expect(
              hsv.hue,
              isNot(inInclusiveRange(250, 340)),
              reason: 'Tono morado/violeta no autorizado por el DS '
                  '(hue ${hsv.hue.toStringAsFixed(1)})',
            );
          }
        }
      }
    });

    test('ColorScheme puente no expone el tertiary morado de M3', () {
      final light = AppThemeTokens.light.colors;
      final scheme = light.toColorScheme();
      expect(_hex(scheme.primary), 0xFF2A2A2A);
      expect(_hex(scheme.surface), 0xFFFFFFFF);
      expect(_hex(scheme.outlineVariant), 0xFFDBDBDB);
      expect(_hex(scheme.tertiary), _hex(light.info),
          reason: 'tertiary está deprecado: se mapea a info');
      expect(_hex(scheme.onTertiary), _hex(light.onInfo));
      expect(_hex(scheme.primaryContainer), _hex(light.surfaceVariant));
    });
  });

  group('AppThemeTokens — tipografía SGFIDM/* a 360 dp', () {
    test('no hay estilos Display (máximo 28 px)', () {
      final textTheme = AppThemeTokens.light.typography.toTextTheme();
      expect(textTheme.displayLarge, isNull);
      expect(textTheme.displayMedium, isNull);
      expect(textTheme.displaySmall, isNull);
      expect(AppThemeTokens.light.typography.headlineLarge.fontSize, 28);
    });

    test('escala exacta de los 13 estilos del DS', () {
      final t = AppThemeTokens.light.typography;
      expect(t.headlineLarge.fontSize, 28);
      expect(t.headlineSmall.fontSize, 20);
      expect(t.titleMedium.fontSize, 16);
      expect(t.titleSmall.fontSize, 14);
      expect(t.bodyLarge.fontSize, 16);
      expect(t.bodyMedium.fontSize, 14);
      expect(t.bodySmall.fontSize, 12);
      expect(t.dataMedium.fontSize, 12);
      expect(t.dataSmall.fontSize, 10);
      expect(t.labelLarge.fontSize, 14);
      expect(t.labelMedium.fontSize, 12);
      expect(t.labelSmall.fontSize, 12);
      expect(t.tableHeader.fontSize, 12);
    });

    test('familia Inter y eje wght en todos los estilos', () {
      final styles = <TextStyle>[
        AppThemeTokens.light.typography.headlineLarge,
        AppThemeTokens.light.typography.headlineSmall,
        AppThemeTokens.light.typography.titleMedium,
        AppThemeTokens.light.typography.titleSmall,
        AppThemeTokens.light.typography.bodyLarge,
        AppThemeTokens.light.typography.bodyMedium,
        AppThemeTokens.light.typography.bodySmall,
        AppThemeTokens.light.typography.dataMedium,
        AppThemeTokens.light.typography.dataSmall,
        AppThemeTokens.light.typography.labelLarge,
        AppThemeTokens.light.typography.labelMedium,
        AppThemeTokens.light.typography.labelSmall,
        AppThemeTokens.light.typography.tableHeader,
      ];
      for (final style in styles) {
        expect(style.fontFamily, 'Inter');
        expect(
          style.fontVariations?.any((v) => v.axis == 'wght' && v.value >= 400),
          isTrue,
          reason: 'Inter es variable font: el peso debe fijarse en wght',
        );
      }
    });

    test('interlínea y tracking de referencia (headline/large, table/header)', () {
      final t = AppThemeTokens.light.typography;
      expect(t.headlineLarge.height, closeTo(36 / 28, 1e-6));
      expect(t.headlineLarge.letterSpacing, -0.25);
      expect(t.tableHeader.letterSpacing, 0.2);
      expect(t.headlineLarge.fontWeight, FontWeight.w600);
    });
  });

  group('AppThemeTokens — espaciado y forma', () {
    test('espaciado alineado con la escala PWA', () {
      final spacing = AppThemeTokens.light.spacing;
      expect(
        [spacing.xs, spacing.sm, spacing.md, spacing.lg, spacing.xl,
          spacing.xxl, spacing.xxxl],
        [4.0, 8.0, 12.0, 16.0, 24.0, 32.0, 48.0],
      );
    });

    test('radios: solo 0/4/6/10/12/16/999', () {
      final shape = AppThemeTokens.light.shape;
      expect(
        [shape.none, shape.sm, shape.md, shape.lg, shape.xl, shape.xxl,
          shape.full],
        [0.0, 4.0, 6.0, 10.0, 12.0, 16.0, 999.0],
      );
      expect(AppThemeTokens.dark.shape.md, shape.md);
    });
  });

  group('Extensiones del DS', () {
    test('warning, success e info disponibles con la misma estructura', () {
      final extension = AppThemeTokens.light.colors;
      expect(_hex(extension.warning), 0xFF8A6414);
      expect(_hex(extension.success), 0xFF3E6B4F);
      expect(_hex(extension.info), 0xFF33566E);
      final theme = AppTheme.light();
      final semantic = theme.extension<SgfidmSemanticColors>();
      expect(semantic, isNotNull);
      expect(_hex(semantic!.warningContainer), 0xFFF4ECD8);
      expect(_hex(semantic.successContainer), 0xFFE1EDE5);
      expect(_hex(semantic.infoContainer), 0xFFE3EAF0);
    });

    test('forma y tipografía se exponen como extensiones', () {
      final theme = AppTheme.light();
      expect(theme.extension<SgfidmShapeTheme>()?.md, 6);
      expect(theme.extension<SgfidmSpacingTheme>()?.lg, 16);
      expect(
        theme.extension<SgfidmTypographyTheme>()?.dataMedium.fontSize,
        12,
      );
      expect(
        theme.extension<SgfidmTypographyTheme>()?.tableHeader.fontSize,
        12,
      );
    });
  });

  group('AppTheme — construcción de ThemeData', () {
    test('tema claro usa Material 3 y el fondo de la app es background', () {
      final theme = AppTheme.light();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppThemeTokens.light.colors.primary);
      expect(theme.primaryColor, AppThemeTokens.light.colors.primary);
      expect(_hex(theme.scaffoldBackgroundColor), 0xFFEDEDED);
    });

    test('tema oscuro usa Material 3 y su propia paleta', () {
      final theme = AppTheme.dark();
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppThemeTokens.dark.colors.primary);
      expect(theme.primaryColor, AppThemeTokens.dark.colors.primary);
      expect(AppTheme.light().colorScheme.primary,
          isNot(AppTheme.dark().colorScheme.primary));
    });

    test('tarjetas y separadores usan tokens del DS', () {
      final theme = AppTheme.light();
      expect(_hex(theme.cardColor), 0xFFFFFFFF);
      expect(_hex(theme.cardTheme.color!), 0xFFFFFFFF);
      expect(_hex(theme.dividerColor), 0xFFDBDBDB);
      expect(theme.cardTheme.elevation, 0);
    });

    test('foco y error usan anillo de 1.5 px del DS', () {
      final input = AppTheme.light().inputDecorationTheme;
      expect(input.focusedBorder, isA<OutlineInputBorder>());
      final focus = input.focusedBorder as OutlineInputBorder;
      expect(focus.borderSide.width, 1.5);
      expect(_hex(focus.borderSide.color), 0xFF2A2A2A);
      final error = input.errorBorder as OutlineInputBorder;
      expect(error.borderSide.width, 1.5);
      expect(_hex(error.borderSide.color), 0xFFA9442E);
    });

    test('fromTokens construye tema desde tokens oscuros', () {
      final theme = AppTheme.fromTokens(AppThemeTokens.dark);
      expect(theme.colorScheme.primary, AppThemeTokens.dark.colors.primary);
      expect(theme.extension<SgfidmShapeTheme>()?.full, 999);
    });
  });

  group('SgfidmTheme — widget de tema reutilizable', () {
    testWidgets('aplica tema claro al árbol de widgets', (tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(child: Text('Hola', style: TextStyle(fontSize: 16))),
      );
      final theme = Theme.of(tester.element(find.text('Hola')));
      expect(theme.brightness, Brightness.light);
      expect(theme.useMaterial3, isTrue);
      expect(_hex(theme.colorScheme.primary), 0xFF2A2A2A);
    });

    testWidgets('aplica tema oscuro cuando se pasan tokens oscuros', (tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(
          tokens: AppThemeTokens.dark,
          child: Text('Hola', style: TextStyle(fontSize: 16)),
        ),
      );
      expect(
        Theme.of(tester.element(find.text('Hola'))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('renderiza el hijo dentro del tema', (tester) async {
      await tester.pumpWidget(
        const SgfidmTheme(child: Text('Contenido de prueba')),
      );
      expect(find.text('Contenido de prueba'), findsOneWidget);
    });
  });

  group('sgfidmLightTheme / sgfidmDarkTheme — temas predefinidos', () {
    test('coinciden con AppTheme y usan el DS', () {
      expect(sgfidmLightTheme.brightness, Brightness.light);
      expect(sgfidmDarkTheme.brightness, Brightness.dark);
      expect(sgfidmLightTheme.useMaterial3, isTrue);
      expect(sgfidmDarkTheme.useMaterial3, isTrue);
      expect(sgfidmLightTheme.colorScheme.primary,
          AppTheme.light().colorScheme.primary);
      expect(sgfidmDarkTheme.colorScheme.primary,
          AppTheme.dark().colorScheme.primary);
      expect(_hex(sgfidmLightTheme.colorScheme.primary), 0xFF2A2A2A);
    });
  });
}
