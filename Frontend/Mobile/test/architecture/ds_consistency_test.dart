// Consistencia del Design System.
//
// Prevención automática: este test falla si en `lib/presentation` reaparecen
// radios de borde literales o colores de paleta crudos (`Colors.red`, etc.).
// Los valores deben venir de los tokens del tema (`context.shape`,
// `context.semanticColors`, `colorScheme`).
//
// Excepción documentada: `sf_progress.dart` usa radio 2.0 para la barra de
// progreso, sin token equivalente en la escala de forma del DS.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sgfidm_mobile/core/theme/app_theme.dart';

/// Archivos exentos de la regla de radios literales, con su justificación.
const _radiusLiteralAllowlist = <String, String>{
  'sf_progress.dart':
      'radio 2.0 propio de la barra de progreso; sin token en la escala',
};

/// Colores crudos de paleta prohibidos en la capa de presentación.
/// `Colors.transparent` sí está permitido (no es un color de paleta).
final _rawColorPattern = RegExp(
  r'Colors\.(red|orange|green|blue|grey|amber|purple|pink|teal|brown|'
  r'indigo|cyan|lime|yellow|deepOrange|lightGreen)\b',
);

/// Radio de borde literal: `BorderRadius.circular(<número>)` o
/// `Radius.circular(<número>)`.
final _literalRadiusPattern = RegExp(r'(BorderRadius|Radius)\.circular\(\s*\d');

List<File> _dartFiles(Directory dir) {
  if (!dir.existsSync()) return const [];
  return dir
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
}

List<String> _offenders(
  Iterable<File> files,
  RegExp pattern,
  bool Function(File file) exempt,
) {
  final offenders = <String>[];
  for (final file in files) {
    if (exempt(file)) continue;
    final lines = file.readAsStringSync().split('\n');
    for (var i = 0; i < lines.length; i++) {
      if (pattern.hasMatch(lines[i])) {
        offenders.add('${p.basename(file.path)}:${i + 1}: ${lines[i].trim()}');
      }
    }
  }
  return offenders;
}

void main() {
  group('DS consistency', () {
    late List<File> presentationFiles;

    setUpAll(() {
      final root = Directory(p.join(Directory.current.path, 'lib', 'presentation'));
      expect(root.existsSync(), isTrue,
          reason: 'lib/presentation debe existir');
      presentationFiles = _dartFiles(root);
      expect(presentationFiles, isNotEmpty);
    });

    test('sin radios de borde literales en presentation', () {
      final offenders = _offenders(
        presentationFiles,
        _literalRadiusPattern,
        (f) => _radiusLiteralAllowlist.containsKey(p.basename(f.path)),
      );
      expect(
        offenders,
        isEmpty,
        reason: 'Usa context.shape (radiusSm/Md/Lg/Xl) en vez de literales.\n'
            '${offenders.join('\n')}',
      );
    });

    test('sin colores de paleta crudos (Colors.*) en presentation', () {
      final offenders = _offenders(
        presentationFiles,
        _rawColorPattern,
        (_) => false,
      );
      expect(
        offenders,
        isEmpty,
        reason: 'Usa colorScheme / context.semanticColors del tema.\n'
            '${offenders.join('\n')}',
      );
    });

    test('sin uso de colorScheme.tertiary en presentation (rol deprecado)', () {
      final offenders = _offenders(
        presentationFiles,
        RegExp(r'(colorScheme|c|colors)\.tertiary\b'),
        (_) => false,
      );
      expect(
        offenders,
        isEmpty,
        reason: 'El DS no define tertiary: usa context.semanticColors.\n'
            '${offenders.join('\n')}',
      );
    });

    test('tokens de espaciado alineados con la escala PWA', () {
      final spacing = AppThemeTokens.light.spacing;
      expect(
        [
          spacing.xs,
          spacing.sm,
          spacing.md,
          spacing.lg,
          spacing.xl,
          spacing.xxl,
          spacing.xxxl,
        ],
        [4.0, 8.0, 12.0, 16.0, 24.0, 32.0, 48.0],
      );
      final darkSpacing = AppThemeTokens.dark.spacing;
      expect(darkSpacing.md, spacing.md);
      expect(darkSpacing.xl, spacing.xl);
    });

    test('tokens de forma alineados con la escala PWA (0/4/6/10/12/16/999)', () {
      final shape = AppThemeTokens.light.shape;
      expect(
        [shape.none, shape.sm, shape.md, shape.lg, shape.xl, shape.xxl,
          shape.full],
        [0.0, 4.0, 6.0, 10.0, 12.0, 16.0, 999.0],
      );
      final darkShape = AppThemeTokens.dark.shape;
      expect(darkShape.md, shape.md);
      expect(darkShape.lg, shape.lg);
    });

    test('feedback semántico claro y oscuro según la spec', () {
      for (final colors in <AppColorScheme>[
        AppThemeTokens.light.colors,
        AppThemeTokens.dark.colors,
      ]) {
        expect(colors.warning.toARGB32(), 0xFF8A6414);
        expect(colors.onWarning.toARGB32(), 0xFFFFFFFF);
        expect(colors.warningContainer.toARGB32(), 0xFFF4ECD8);
        expect(colors.onWarningContainer.toARGB32(), 0xFF54400D);
        expect(colors.success.toARGB32(), 0xFF3E6B4F);
        expect(colors.successContainer.toARGB32(), 0xFFE1EDE5);
        expect(colors.info.toARGB32(), 0xFF33566E);
        expect(colors.infoContainer.toARGB32(), 0xFFE3EAF0);
      }
    });

    test('sin hex de la paleta baseline M3 en lib (anti-morado)', () {
      final forbidden = RegExp(
        r'0xFF(6750A4|625B71|7D5260|ADD8FF|E8DEF8|FFD8E4|B3261E|F9DEDC|'
        r'410E0B|E7E0EC|49454F|79747E|C7C5CF|313033|D0BCFF|CCC2DC|'
        r'EFB8C8|4F378B|633B48|1C1B1F|331B23|492532|601410|8C1D18|'
        r'5C4712|E8B44A|3A2A04|F9E7C3)\b',
        caseSensitive: false,
      );
      final lib = Directory(p.join(Directory.current.path, 'lib'));
      final offenders = _offenders(
        _dartFiles(lib),
        forbidden,
        (_) => false,
      );
      expect(
        offenders,
        isEmpty,
        reason: 'Ningún color del baseline M3 debe aparecer en lib/.\n'
            '${offenders.join('\n')}',
      );
    });
  });
}
