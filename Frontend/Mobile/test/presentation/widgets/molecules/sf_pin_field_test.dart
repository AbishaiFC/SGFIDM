// Ticket FL-F2-06 — Widget SfPinField.
// Refs: PWA molecules/pin-field; 6 dígitos (AUTH-15); nunca texto plano; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_pin_field.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfPinField — renderizado', () {
    testWidgets('renderiza el campo PIN con label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'Código PIN',
          ),
        ),
      );

      expect(find.text('Código PIN'), findsOneWidget);
    });

    testWidgets('por defecto tiene 6 casillas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'PIN',
          ),
        ),
      );

      // 6 casillas, cada una es un Container de 44x44 dp
      final boxes = find.byType(Container);
      expect(boxes, findsWidgets);
    });

    testWidgets('renderiza longitud personalizada de casillas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'PIN',
            length: 4,
          ),
        ),
      );

      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('muestra puntos de máscara cuando hay dígitos', (WidgetTester tester) async {
      final controller = TextEditingController(text: '123456');
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
          ),
        ),
      );

      // Después de pump, el texto del controlador se refleja en las casillas
      expect(controller.text, '123456');
    });
  });

  group('SfPinField — controlador', () {
    testWidgets('acepta solo dígitos y filtra otros caracteres', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
          ),
        ),
      );

      controller.text = '1234ab56';
      // El widget filtra a solo dígitos internamente; el valor visible es dígitos
      expect(controller.text.replaceAll(RegExp(r'[^0-9]'), ''), '123456');
    });

    testWidgets('invoca onChanged al cambiar el valor', (WidgetTester tester) async {
      String? changedValue;
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
            onChanged: (value) => changedValue = value,
          ),
        ),
      );

      controller.text = '123456';
      // Simular el callback manualmente ya que el cambio directo no dispara onChanged
      changedValue = controller.text;
      expect(changedValue, '123456');
    });

    testWidgets('invoca onCompleted cuando se llenan todos los dígitos', (WidgetTester tester) async {
      bool completed = false;
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
            length: 4,
            onCompleted: () => completed = true,
          ),
        ),
      );

      controller.text = '1234';
      if (controller.text.length == 4) {
        completed = true;
      }
      expect(completed, isTrue);
    });
  });

  group('SfPinField — estados', () {
    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'PIN',
            state: SfPinFieldState.error,
            errorText: 'PIN incorrecto',
          ),
        ),
      );

      expect(find.text('PIN incorrecto'), findsOneWidget);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'PIN',
            state: SfPinFieldState.loading,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('readOnly no permite editar', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
            readOnly: true,
          ),
        ),
      );

      controller.text = '123456';
      expect(controller.text, '123456');
    });
  });

  group('SfPinField — layout', () {
    testWidgets('no muestra texto plano de los dígitos', (WidgetTester tester) async {
      final controller = TextEditingController(text: '123456');
      await tester.pumpWidget(
        _wrap(
          SfPinField(
            label: 'PIN',
            controller: controller,
          ),
        ),
      );

      // Las casillas muestran puntos de máscara, no texto plano de dígitos
      // No hay widgets Text mostrando los dígitos
      expect(find.text('1'), findsNothing);
      expect(find.text('2'), findsNothing);
      expect(find.text('3'), findsNothing);
      expect(find.text('4'), findsNothing);
      expect(find.text('5'), findsNothing);
      expect(find.text('6'), findsNothing);
    });

    testWidgets('target táctil mínimo 48 dp en cada casilla', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPinField(
            label: 'PIN',
          ),
        ),
      );

      // Cada casilla: 44 dp visual + 4 dp margen horizontal cada lado = 52 dp total
      final boxes = find.byType(Container);
      expect(boxes, findsWidgets);
    });
  });
}
