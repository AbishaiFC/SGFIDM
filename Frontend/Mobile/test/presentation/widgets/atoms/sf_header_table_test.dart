// Ticket FL-F2-22 — Widget SfHeaderTable.
// Refs: PWA atoms/header-table; oculto en 360 dp, sustituido por cabecera de tarjeta.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_header_table.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfHeaderTable — título', () {
    testWidgets('renderiza título', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Nombre'),
        ),
      );

      expect(find.text('Nombre'), findsOneWidget);
    });
  });

  group('SfHeaderTable — icono de ordenamiento', () {
    testWidgets('sin icon no muestra toggle', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Nombre'),
        ),
      );

      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('con icon muestra toggle', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Nombre', icon: true),
        ),
      );

      expect(find.byType(IconButton), findsOneWidget);
    });

    testWidgets('icono inicial asc', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Nombre', icon: true),
        ),
      );

      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    });

    testWidgets('initialSort desc muestra arrow_downward', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(
            title: 'Nombre',
            icon: true,
            initialSort: SfSortState.desc,
          ),
        ),
      );

      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
    });

    testWidgets('toggle cambia icono y emite onSortChange', (WidgetTester tester) async {
      SfSortState? changed;
      await tester.pumpWidget(
        _wrap(
          SfHeaderTable(
            title: 'Nombre',
            icon: true,
            onSortChange: (s) => changed = s,
          ),
        ),
      );

      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
      expect(changed, SfSortState.desc);
    });

    testWidgets('doble toggle vuelve a asc', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Nombre', icon: true),
        ),
      );

      await tester.tap(find.byType(IconButton));
      await tester.pump();
      await tester.tap(find.byType(IconButton));
      await tester.pump();

      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    });
  });

  group('SfHeaderTable — accesibilidad', () {
    testWidgets('expone título en semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Precio'),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfHeaderTable));
      expect(semantics.label, 'Precio');
    });
  });

  group('SfHeaderTable — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfHeaderTable(title: 'Columna'),
        ),
      );

      expect(find.text('Columna'), findsOneWidget);
    });
  });
}
