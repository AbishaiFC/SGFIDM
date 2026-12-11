// Ticket FL-F2-25 — Widget SfAdminTable.
// Refs: PWA patterns/p3-admin-table; NO reutilizar como modelo de dominio; lista de registros.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p3_admin_table.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  final rows = [
    {'id': '1', 'name': 'Alice', 'precio': '100'},
    {'id': '2', 'name': 'Bob', 'precio': '200'},
    {'id': '3', 'name': 'Charlie', 'precio': '300'},
  ];

  group('SfAdminTable — contenido', () {
    testWidgets('muestra headers en mayúsculas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name', 'precio'],
            rows: rows,
          ),
        ),
      );

      expect(find.text('NAME'), findsOneWidget);
      expect(find.text('PRECIO'), findsOneWidget);
    });

    testWidgets('muestra filas de datos', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name', 'precio'],
            rows: rows,
          ),
        ),
      );

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(find.text('Charlie'), findsOneWidget);
    });

    testWidgets('muestra mensaje vacío cuando no hay filas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAdminTable(
            columns: ['name'],
            rows: [],
            emptyMessage: 'Sin registros',
          ),
        ),
      );

      expect(find.text('Sin registros'), findsOneWidget);
    });

    testWidgets('sortedColumn muestra icono de orden', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name', 'precio'],
            rows: rows,
            sortedColumn: 'name',
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    });

    testWidgets('onSort se invoca al tocar header', (WidgetTester tester) async {
      String? sorted;
      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name', 'precio'],
            rows: rows,
            onSort: (col) => sorted = col,
          ),
        ),
      );

      await tester.tap(find.text('NAME'));
      expect(sorted, 'name');
    });
  });

  group('SfAdminTable — paginación', () {
    testWidgets('muestra paginación con más de una página', (WidgetTester tester) async {
      final manyRows = List.generate(15, (i) => {'id': '$i', 'name': 'User $i'});

      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name'],
            rows: manyRows,
            pageSize: 5,
          ),
        ),
      );

      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('no muestra paginación con una sola página', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfAdminTable(
            columns: ['name'],
            rows: rows,
            pageSize: 10,
          ),
        ),
      );

      expect(find.text('1 / 1'), findsNothing);
    });
  });

  group('SfAdminTable — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAdminTable(
            columns: ['name'],
            rows: [
              {'name': 'Test'},
            ],
          ),
        ),
      );

      expect(find.text('Test'), findsOneWidget);
    });
  });
}
