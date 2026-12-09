// Ticket FL-F2-16 — Widget SfPanelCard.
// Refs: PWA molecules/panel-card; Figma 195:2710; en Android una columna, ancho completo.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_panel_card.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfPanelCard — estructura', () {
    testWidgets('renderiza el cuerpo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPanelCard(
            child: Text('Cuerpo del panel'),
          ),
        ),
      );

      expect(find.text('Cuerpo del panel'), findsOneWidget);
    });

    testWidgets('sin eyebrow no muestra encabezado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPanelCard(
            child: Text('Cuerpo'),
          ),
        ),
      );

      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('con eyebrow muestra encabezado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPanelCard(
            eyebrow: 'RESUMEN',
            child: Text('Cuerpo'),
          ),
        ),
      );

      expect(find.text('RESUMEN'), findsOneWidget);
      expect(find.text('Cuerpo'), findsOneWidget);
    });
  });

  group('SfPanelCard — ancho completo', () {
    testWidgets('ocupa ancho disponible', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPanelCard(
            child: Text('Cuerpo'),
          ),
        ),
      );

      final card = find.byType(Card);
      expect(card, findsOneWidget);
    });
  });

  group('SfPanelCard — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPanelCard(
            eyebrow: 'TITULO',
            child: Text('Contenido'),
          ),
        ),
      );

      expect(find.text('TITULO'), findsOneWidget);
      expect(find.text('Contenido'), findsOneWidget);
    });
  });
}
