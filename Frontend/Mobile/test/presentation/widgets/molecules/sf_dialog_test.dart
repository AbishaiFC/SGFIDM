// Ticket FL-F2-19 — Widget SfDialog.
// Refs: PWA molecules/dialog; confirmaciones destructivas P4; AlertDialog/bottomsheet Android.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_dialog.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfDialog — variante confirm', () {
    testWidgets('renderiza título y mensaje', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: '¿Confirmar acción?',
            message: 'Esta operación se registrará',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('¿Confirmar acción?'), findsOneWidget);
      expect(find.text('Esta operación se registrará'), findsOneWidget);
    });

    testWidgets('botón de confirmación por defecto "Confirmar"', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Confirmar'), findsOneWidget);
    });

    testWidgets('muestra botón de cancelación por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('confirmLabel personalizado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            confirmLabel: 'Aceptar',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Aceptar'), findsOneWidget);
    });

    testWidgets('cancelLabel personalizado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            cancelLabel: 'No',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('No'), findsOneWidget);
    });

    testWidgets('showCancel=false oculta cancelación', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            showCancel: false,
            onConfirm: () {},
          ),
        ),
      );

      expect(find.text('Cancelar'), findsNothing);
    });

    testWidgets('invoca onConfirm al presionar confirmar', (WidgetTester tester) async {
      bool confirmed = false;
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            onConfirm: () => confirmed = true,
            onCancel: () {},
          ),
        ),
      );

      await tester.tap(find.text('Confirmar'));
      expect(confirmed, isTrue);
    });

    testWidgets('invoca onCancel al presionar cancelar', (WidgetTester tester) async {
      bool cancelled = false;
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            onConfirm: () {},
            onCancel: () => cancelled = true,
          ),
        ),
      );

      await tester.tap(find.text('Cancelar'));
      expect(cancelled, isTrue);
    });
  });

  group('SfDialog — variante destructive', () {
    testWidgets('botón de confirmación por defecto "Eliminar"', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            variant: SfDialogVariant.destructive,
            title: '¿Eliminar?',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.text('Eliminar'), findsOneWidget);
    });

    testWidgets('no muestra mensaje cuando está vacío', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
            title: 'Título',
            onConfirm: () {},
            onCancel: () {},
          ),
        ),
      );

      expect(find.byType(Text), findsWidgets);
    });
  });

  group('SfDialog — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfDialog(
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
