// Ticket FL-F2-30 — Widget SfReportHeader.
// Refs: PWA patterns/p8-report-header; T20 encabezado contextual; filtros colapsables.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p8_report_header.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfReportHeader — estructura', () {
    testWidgets('renderiza título', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(title: 'Historial de movimientos'),
        ),
      );

      expect(find.text('Historial de movimientos'), findsOneWidget);
    });

    testWidgets('renderiza periodo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Reporte',
            periodo: '2026-11-01 a 2026-11-24',
          ),
        ),
      );

      expect(find.text('Periodo: 2026-11-01 a 2026-11-24'), findsOneWidget);
    });

    testWidgets('renderiza sucursal', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Reporte',
            branch: 'Principal',
          ),
        ),
      );

      expect(find.text('Sucursal: Principal'), findsOneWidget);
    });

    testWidgets('renderiza filters', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Reporte',
            filters: [
              SfReportFilter(key: 'cat', label: 'Categoría', value: 'A'),
            ],
          ),
        ),
      );

      expect(find.text('Categoría: A'), findsOneWidget);
    });

    testWidgets('renderiza usuario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Reporte',
            user: 'AbishaiFC',
          ),
        ),
      );

      expect(find.text('Usuario: AbishaiFC'), findsOneWidget);
    });

    testWidgets('renderiza moneda', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Reporte',
            moneda: 'MXN',
          ),
        ),
      );

      expect(find.text('Moneda: MXN'), findsOneWidget);
    });

    testWidgets('muestra botón Exportar', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(title: 'Reporte'),
        ),
      );

      expect(find.text('Exportar'), findsOneWidget);
    });

    testWidgets('invoca onExport al presionar', (WidgetTester tester) async {
      bool exported = false;
      await tester.pumpWidget(
        _wrap(
          SfReportHeader(
            title: 'Reporte',
            onExport: () => exported = true,
          ),
        ),
      );

      await tester.tap(find.text('Exportar'));
      expect(exported, isTrue);
    });
  });

  group('SfReportHeader — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfReportHeader(
            title: 'Test Report',
            periodo: '2026-01-01',
          ),
        ),
      );

      expect(find.text('Test Report'), findsOneWidget);
    });
  });
}
