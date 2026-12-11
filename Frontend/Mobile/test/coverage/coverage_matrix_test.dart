// Ticket FL-F7-01 — Matriz de cobertura MVP Solo.
// Contrasta la matriz documental con el router real y con los tests en disco.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sgfidm_mobile/core/router/app_router.dart';

/// Fila parseada de la matriz: vista, ruta PWA, ruta Flutter y test.
typedef _MatrixRow = ({String view, String pwa, String flutter, String test});

List<_MatrixRow> _parseMatrix(String source) {
  final rows = <_MatrixRow>[];
  final rowPattern = RegExp(r'^\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|');
  for (final line in source.split('\n')) {
    final match = rowPattern.firstMatch(line.trim());
    if (match == null) continue;
    final view = match.group(1)!.trim();
    final flutter = match.group(3)!.trim();
    if (!flutter.startsWith('/')) continue; // encabezado o separador
    final cells = line
        .trim()
        .split('|')
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();
    rows.add((
      view: view,
      pwa: match.group(2)!.trim(),
      flutter: flutter,
      test: cells.last,
    ));
  }
  return rows;
}

void main() {
  group('Coverage matrix', () {
    late List<_MatrixRow> rows;
    late String matrixSource;

    setUpAll(() {
      final file = File(p.join(
        Directory.current.path,
        '..',
        '..',
        'Docs',
        '04-Quality',
        'cobertura_flutter_solo_mvp.md',
      ));
      expect(file.existsSync(), isTrue,
          reason: 'la matriz debe existir en Docs/04-Quality');
      matrixSource = file.readAsStringSync();
      rows = _parseMatrix(matrixSource);
    });

    test('15 vistas trazadas', () {
      expect(rows, hasLength(15));
      expect(mvpPaths, hasLength(15));
    });

    test('cada ruta Flutter de la matriz existe en el router', () {
      final flutterPaths = rows.map((r) => r.flutter).toSet();
      expect(flutterPaths, hasLength(15), reason: 'sin rutas duplicadas');
      expect(flutterPaths, containsAll(mvpPaths));
      expect(mvpPaths, containsAll(flutterPaths));
    });

    test('cada pantalla tiene su test en disco', () {
      final testFiles = Directory(p.join(Directory.current.path, 'test'))
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .toSet();
      for (final row in rows) {
        expect(
          testFiles,
          contains(row.test),
          reason: '${row.view} (${row.flutter}) referencia ${row.test}',
        );
      }
    });

    test('cada vista declara widget y ruta PWA', () {
      for (final row in rows) {
        expect(row.view, isNotEmpty);
        expect(row.pwa, startsWith('/'),
            reason: '${row.view} debe declarar su ruta PWA');
      }
    });

    test('brechas fuera del MVP documentadas sin inventar', () {
      expect(matrixSource, contains('INV-09'));
      expect(matrixSource, contains('CONF-06'));
      expect(matrixSource, contains('CONF-08'));
      expect(matrixSource, contains('CONF-09'));
      for (final path in mvpPaths) {
        expect(path, isNot(contains('INV-09')));
      }
    });
  });
}
