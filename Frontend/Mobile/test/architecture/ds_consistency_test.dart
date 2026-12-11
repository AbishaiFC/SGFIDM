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

    test('tokens de forma alineados con la escala PWA', () {
      final shape = AppThemeTokens.light.shape;
      expect(
        [shape.none, shape.sm, shape.md, shape.lg, shape.xl],
        [0.0, 4.0, 8.0, 12.0, 16.0],
      );
      expect(shape.full, double.infinity);
      final darkShape = AppThemeTokens.dark.shape;
      expect(darkShape.md, shape.md);
      expect(darkShape.lg, shape.lg);
    });

    test('warning semántico claro y oscuro según tokens PWA', () {
      final light = AppThemeTokens.light.colors;
      expect(light.warning.toARGB32(), 0xFF8A6414);
      expect(light.onWarning.toARGB32(), 0xFFFFFFFF);
      expect(light.warningContainer.toARGB32(), 0xFFF4ECD8);
      expect(light.onWarningContainer.toARGB32(), 0xFF54400D);

      final dark = AppThemeTokens.dark.colors;
      expect(dark.warning.toARGB32(), 0xFFE8B44A);
      expect(dark.onWarning.toARGB32(), 0xFF3A2A04);
      expect(dark.warningContainer.toARGB32(), 0xFF5C4712);
      expect(dark.onWarningContainer.toARGB32(), 0xFFF9E7C3);
    });
  });
}
