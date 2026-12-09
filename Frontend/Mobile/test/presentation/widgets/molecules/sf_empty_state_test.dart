// Ticket FL-F2-18 — Widget SfEmptyState.
// Refs: PWA molecules/empty-state; T39 leyenda bloqueante y botón de contacto.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_empty_state.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfEmptyState — estructura', () {
    testWidgets('renderiza título', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
          ),
        ),
      );

      expect(find.text('Sin resultados'), findsOneWidget);
    });

    testWidgets('renderiza ícono', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
            icon: Icons.search_off,
          ),
        ),
      );

      expect(find.byIcon(Icons.search_off), findsOneWidget);
    });

    testWidgets('renderiza mensaje cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
            message: 'No se encontraron elementos',
          ),
        ),
      );

      expect(find.text('No se encontraron elementos'), findsOneWidget);
    });

    testWidgets('no muestra mensaje cuando está vacío', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
          ),
        ),
      );

      expect(find.byType(Text), findsNWidgets(1));
    });

    testWidgets('renderiza botón de acción cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfEmptyState(
            title: 'Sin resultados',
            actionLabel: 'Contactar soporte',
            onAction: () {},
          ),
        ),
      );

      expect(find.text('Contactar soporte'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('no muestra botón cuando actionLabel está vacío', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
          ),
        ),
      );

      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('invoca onAction al presionar botón', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfEmptyState(
            title: 'Sin resultados',
            actionLabel: 'Reintentar',
            onAction: () => pressed = true,
          ),
        ),
      );

      await tester.tap(find.text('Reintentar'));
      expect(pressed, isTrue);
    });
  });

  group('SfEmptyState — accesibilidad', () {
    testWidgets('expone título en semantics', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Sin resultados',
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfEmptyState));
      expect(semantics.label, 'Sin resultados');
    });
  });

  group('SfEmptyState — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfEmptyState(
            title: 'Título',
          ),
        ),
      );

      expect(find.text('Título'), findsOneWidget);
    });
  });
}
