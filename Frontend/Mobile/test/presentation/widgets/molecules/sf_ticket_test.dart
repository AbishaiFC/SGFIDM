// Ticket FL-F2-21 — Widget SfTicket.
// Refs: PWA molecules/ticket; B1 ticket 80 mm adaptativo 58 mm; leyenda T17; impresión nativa Android en FL-F5-07.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_ticket.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfTicket — encabezado', () {
    testWidgets('renderiza company, branch y folio', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            company: 'FERRETERÍA EL FARO',
            branch: 'Sucursal Centro',
            folio: 'VTA-0282',
            total: '\$600.00',
          ),
        ),
      );

      expect(find.text('FERRETERÍA EL FARO'), findsOneWidget);
      expect(find.text('Sucursal Centro'), findsOneWidget);
      expect(find.text('VTA-0282'), findsOneWidget);
    });

    testWidgets('sin company no muestra encabezado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            total: '\$100.00',
          ),
        ),
      );

      expect(find.text('Comprobante'), findsNothing);
    });
  });

  group('SfTicket — cuerpo', () {
    testWidgets('renderiza child', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            company: 'Empresa',
            total: '\$100.00',
            child: Text('Línea de detalle'),
          ),
        ),
      );

      expect(find.text('Línea de detalle'), findsOneWidget);
    });
  });

  group('SfTicket — footer', () {
    testWidgets('muestra total y leyenda por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            company: 'Empresa',
            total: '\$600.00',
          ),
        ),
      );

      expect(find.textContaining('TOTAL'), findsOneWidget);
      expect(find.textContaining('\$600.00'), findsOneWidget);
      expect(find.text('"No válido como factura"'), findsOneWidget);
    });

    testWidgets('showFooter=false oculta footer', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            company: 'Empresa',
            total: '\$600.00',
            showFooter: false,
          ),
        ),
      );

      expect(find.text('"No válido como factura"'), findsNothing);
    });
  });

  group('SfTicket — accesibilidad', () {
    testWidgets('expone label Comprobante', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            total: '\$100.00',
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfTicket));
      expect(semantics.label, 'Comprobante');
    });
  });

  group('SfTicket — estilos', () {
    testWidgets('ancho 240 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            total: '\$100.00',
          ),
        ),
      );

      final size = tester.getSize(find.byType(SfTicket));
      expect(size.width, 240.0);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTicket(
            company: 'Mi Empresa',
            total: '\$50.00',
          ),
        ),
      );

      expect(find.text('Mi Empresa'), findsOneWidget);
    });
  });
}
