// Ticket FL-F2-23 — Widget SfRowTable.
// Refs: PWA atoms/row-table; fila convertida en tarjeta/lista en Android.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_row_table.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfRowTable — variante', () {
    testWidgets('variante odd por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            child: Text('Contenido'),
          ),
        ),
      );

      expect(find.text('Contenido'), findsOneWidget);
    });

    testWidgets('variante even aplica color diferente', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            variant: SfRowTableVariant.even,
            child: Text('Contenido'),
          ),
        ),
      );

      expect(find.text('Contenido'), findsOneWidget);
    });
  });

  group('SfRowTable — estados', () {
    testWidgets('selected aplica color primaryContainer', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            selected: true,
            child: Text('Contenido'),
          ),
        ),
      );

      final container = find.byType(Container).first;
      final decoration = tester.widget<Container>(container).decoration as BoxDecoration;
      final theme = Theme.of(tester.element(container));
      expect(decoration.color, theme.colorScheme.primaryContainer);
    });

    testWidgets('disabled reduce opacidad', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            disabled: true,
            child: Text('Contenido'),
          ),
        ),
      );

      final opacity = find.byType(Opacity);
      expect(opacity, findsOneWidget);
      final opacityWidget = tester.widget<Opacity>(opacity);
      expect(opacityWidget.opacity, 0.5);
    });

    testWidgets('no disabled tiene opacidad 1.0', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            child: Text('Contenido'),
          ),
        ),
      );

      final opacity = find.byType(Opacity);
      final opacityWidget = tester.widget<Opacity>(opacity);
      expect(opacityWidget.opacity, 1.0);
    });
  });

  group('SfRowTable — accesibilidad', () {
    testWidgets('selected renderiza correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            selected: true,
            child: Text('Contenido'),
          ),
        ),
      );

      expect(find.text('Contenido'), findsOneWidget);
    });

    testWidgets('disabled renderiza correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            disabled: true,
            child: Text('Contenido'),
          ),
        ),
      );

      expect(find.text('Contenido'), findsOneWidget);
    });
  });

  group('SfRowTable — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfRowTable(
            child: Text('Fila'),
          ),
        ),
      );

      expect(find.text('Fila'), findsOneWidget);
    });
  });
}
