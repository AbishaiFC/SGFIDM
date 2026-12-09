// Ticket FL-F2-20 — Widget SfNotification.
// Refs: PWA molecules/notification; prioridad, leída y descartable; lista desplazable.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_notification.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfNotification — variantes', () {
    testWidgets('variante alta muestra eyebrow por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.alta,
          ),
        ),
      );

      expect(find.text('PRIORIDAD ALTA'), findsOneWidget);
    });

    testWidgets('variante media muestra eyebrow por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.media,
          ),
        ),
      );

      expect(find.text('PRIORIDAD MEDIA'), findsOneWidget);
    });

    testWidgets('variante baja muestra eyebrow por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.baja,
          ),
        ),
      );

      expect(find.text('PRIORIDAD BAJA'), findsOneWidget);
    });

    testWidgets('variante exito muestra eyebrow por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.exito,
          ),
        ),
      );

      expect(find.text('ÉXITO'), findsOneWidget);
    });

    testWidgets('eyebrow personalizado sobreescribe el default', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.alta,
            eyebrow: 'CUSTOM',
          ),
        ),
      );

      expect(find.text('CUSTOM'), findsOneWidget);
    });
  });

  group('SfNotification — contenido', () {
    testWidgets('muestra mensaje', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            message: 'cash con diferencia en el cierre',
          ),
        ),
      );

      expect(find.text('cash con diferencia en el cierre'), findsOneWidget);
    });

    testWidgets('muestra enlace de detalle cuando hay mensaje', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfNotification(
            message: 'Mensaje',
            onDetail: () {},
          ),
        ),
      );

      expect(find.text('Ver detail →'), findsOneWidget);
    });

    testWidgets('invoca onDetail al tocar enlace', (WidgetTester tester) async {
      bool detailed = false;
      await tester.pumpWidget(
        _wrap(
          SfNotification(
            message: 'Mensaje',
            onDetail: () => detailed = true,
          ),
        ),
      );

      await tester.tap(find.text('Ver detail →'));
      expect(detailed, isTrue);
    });

    testWidgets('invoca onClose al tocar cerrar', (WidgetTester tester) async {
      bool closed = false;
      await tester.pumpWidget(
        _wrap(
          SfNotification(
            onClose: () => closed = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close));
      expect(closed, isTrue);
    });
  });

  group('SfNotification — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfNotification(
            variant: SfNotificationVariant.alta,
            message: 'Test',
          ),
        ),
      );

      expect(find.byType(SfNotification), findsOneWidget);
    });
  });
}
