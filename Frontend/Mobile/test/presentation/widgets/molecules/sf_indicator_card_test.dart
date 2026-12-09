// Ticket FL-F2-17 — Widget SfIndicatorCard.
// Refs: PWA molecules/indicator-card; eyebrow/value/delta; rejilla 1-2 columnas según ancho.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_indicator_card.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfIndicatorCard — estructura', () {
    testWidgets('renderiza eyebrow, value y delta', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfIndicatorCard(
            eyebrow: 'VENTAS DEL DÍA',
            value: '\$4,820.50',
            delta: '▲ 12% vs. ayer',
          ),
        ),
      );

      expect(find.text('VENTAS DEL DÍA'), findsOneWidget);
      expect(find.text('\$4,820.50'), findsOneWidget);
      expect(find.text('▲ 12% vs. ayer'), findsOneWidget);
    });

    testWidgets('sin delta no muestra delta', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfIndicatorCard(
            eyebrow: 'VENTAS',
            value: '100',
          ),
        ),
      );

      expect(find.text('VENTAS'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(2));
    });

    testWidgets('eyebrow se convierte a mayúsculas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfIndicatorCard(
            eyebrow: 'ventas',
            value: '100',
          ),
        ),
      );

      expect(find.text('VENTAS'), findsOneWidget);
    });
  });

  group('SfIndicatorCard — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfIndicatorCard(
            eyebrow: 'METRICA',
            value: '42',
          ),
        ),
      );

      expect(find.text('METRICA'), findsOneWidget);
      expect(find.text('42'), findsOneWidget);
    });
  });
}
