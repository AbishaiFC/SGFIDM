// Ticket FL-F2-24 — Widget SfPaginatedTable.
// Refs: PWA patterns/p2-paginated-table; en Android lista con scroll y carga paginada.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p2_paginated_table.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfPaginatedTable — contenido', () {
    testWidgets('muestra items de la página actual', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsNothing);
    });

    testWidgets('muestra mensaje vacío cuando no hay items', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: [],
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
            emptyMessage: 'Sin datos',
          ),
        ),
      );

      expect(find.text('Sin datos'), findsOneWidget);
    });

    testWidgets('muestra paginación cuando hay más de una página', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.text('1 / 2'), findsOneWidget);
    });

    testWidgets('no muestra paginación con una sola página', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B'],
            pageSize: 5,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      expect(find.byIcon(Icons.chevron_left), findsNothing);
    });

    testWidgets('página 2 muestra items correctos', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            page: 1,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      expect(find.text('D'), findsOneWidget);
      expect(find.text('E'), findsOneWidget);
      expect(find.text('F'), findsOneWidget);
      expect(find.text('A'), findsNothing);
    });

    testWidgets('invoca onPageChange al navegar', (WidgetTester tester) async {
      int? newPage;
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            page: 0,
            onPageChange: (p) => newPage = p,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.chevron_right));
      expect(newPage, 1);
    });

    testWidgets('botón anterior deshabilitado en primera página', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            page: 0,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      final prevButton = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.chevron_left));
      expect(prevButton.onPressed, isNull);
    });

    testWidgets('botón siguiente deshabilitado en última página', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfPaginatedTable<String>(
            items: ['A', 'B', 'C', 'D', 'E', 'F'],
            pageSize: 3,
            page: 1,
            itemBuilder: (context, item, index) => ListTile(title: Text(item)),
          ),
        ),
      );

      final nextButton = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.chevron_right));
      expect(nextButton.onPressed, isNull);
    });
  });
}
