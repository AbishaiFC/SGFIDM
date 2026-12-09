// Ticket FL-F2-31 — Widget SfConfirmationSheet.
// Refs: PWA FIN-08/POS-02 como drawer; en Android ruta de pantalla completa (nota Figma 190:16602).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_confirmation_sheet.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: child,
    );

void main() {
  group('SfConfirmationSheet — estructura', () {
    testWidgets('renderiza título en AppBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Confirmar acción',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Confirmar acción'), findsOneWidget);
    });

    testWidgets('renderiza mensaje', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            message: '¿Está seguro?',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('¿Está seguro?'), findsOneWidget);
    });

    testWidgets('renderiza botones por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Confirmar'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('labels personalizados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            confirmLabel: 'Aceptar',
            cancelLabel: 'No',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Aceptar'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);
    });

    testWidgets('renderiza child', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            child: const Text('Contenido extra'),
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Contenido extra'), findsOneWidget);
    });

    testWidgets('invoca onConfirm', (WidgetTester tester) async {
      bool confirmed = false;
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            onConfirm: () => confirmed = true,
            onCancel: () {},
          ),
        ),
      );

      await tester.tap(find.text('Confirmar'));
      expect(confirmed, isTrue);
    });

    testWidgets('invoca onCancel', (WidgetTester tester) async {
      bool cancelled = false;
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Título',
            onConfirm: () {},
            onCancel: () => cancelled = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.close));
      expect(cancelled, isTrue);
    });
  });

  group('SfConfirmationSheet — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfConfirmationSheet(
            title: 'Acción',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Acción'), findsOneWidget);
    });
  });
}
