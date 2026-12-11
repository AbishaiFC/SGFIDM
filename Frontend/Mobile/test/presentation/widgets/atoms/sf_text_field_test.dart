// Ticket FL-F2-04 — Widget SfTextField.
// Refs: PWA atoms/text-field; etiqueta, placeholder, contador y error; teclado móvil; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfTextField — variantes', () {
    testWidgets('variante filled renderiza con fondo de contenedor', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Nombre',
            variant: SfTextFieldVariant.filled,
          ),
        ),
      );

      expect(find.text('Nombre'), findsOneWidget);
    });

    testWidgets('variante outlined renderiza con borde', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Apellido',
            variant: SfTextFieldVariant.outlined,
          ),
        ),
      );

      expect(find.text('Apellido'), findsOneWidget);
    });
  });

  group('SfTextField — estados', () {
    testWidgets('estado enabled permite escribir', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfTextField(
            label: 'Email',
            controller: controller,
            state: SfTextFieldState.enabled,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'usuario@email.com');
      expect(controller.text, 'usuario@email.com');
    });

    testWidgets('estado disabled no permite escribir', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfTextField(
            label: 'Email',
            controller: controller,
            state: SfTextFieldState.disabled,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'usuario@email.com');
      expect(controller.text, isEmpty);
    });

    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Email',
            state: SfTextFieldState.error,
            errorText: 'Email inválido',
          ),
        ),
      );

      expect(find.text('Email inválido'), findsOneWidget);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Cargando',
            state: SfTextFieldState.loading,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('readOnly no permite editar', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfTextField(
            label: 'Solo lectura',
            controller: controller,
            readOnly: true,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'no se puede');
      expect(controller.text, isEmpty);
    });
  });

  group('SfTextField — layout', () {
    testWidgets('muestra hintText cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Usuario',
            hintText: 'Ingresa tu usuario',
          ),
        ),
      );

      expect(find.text('Ingresa tu usuario'), findsOneWidget);
    });

    testWidgets('muestra contador de caracteres', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Nota',
            counterText: '0/200',
          ),
        ),
      );

      expect(find.text('0/200'), findsOneWidget);
    });

    testWidgets('muestra ícono de prefijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Teléfono',
            prefixIcon: Icon(Icons.phone),
          ),
        ),
      );

      expect(find.byIcon(Icons.phone), findsOneWidget);
    });

    testWidgets('muestra ícono de sufijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Contraseña',
            suffixIcon: Icon(Icons.visibility),
            obscureText: true,
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('target táctil mínimo 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTextField(
            label: 'Campo',
          ),
        ),
      );

      final field = find.byType(SfTextField).first;
      final size = tester.getSize(field);
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
