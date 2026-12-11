// Ticket FL-F2-05 — Widget SfPasswordField.
// Refs: PWA molecules/password-field; toggle de visibilidad; política 8/1 mayúscula/1 número; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_text_field.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_password_field.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfPasswordField — renderizado', () {
    testWidgets('renderiza el campo de contraseña con label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      expect(find.text('Contraseña'), findsOneWidget);
    });

    testWidgets('renderiza ícono de candado como prefijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });

    testWidgets('renderiza ícono de visibilidad como sufijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });
  });

  group('SfPasswordField — toggle de visibilidad', () {
    testWidgets('inicia con texto oculto (visibility_off)', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('al tocar el ícono cambia a visibilidad', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      expect(find.byIcon(Icons.visibility), findsOneWidget);
    });

    testWidgets('al tocar de nuevo vuelve a ocultar', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });
  });

  group('SfPasswordField — estados', () {
    testWidgets('estado disabled no permite cambiar visibilidad', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            state: SfTextFieldState.disabled,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      // Debe seguir mostrando visibility_off (no cambió)
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });

    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            state: SfTextFieldState.error,
            errorText: 'Contraseña inválida',
          ),
        ),
      );

      expect(find.text('Contraseña inválida'), findsOneWidget);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            state: SfTextFieldState.loading,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('SfPasswordField — layout', () {
    testWidgets('muestra hintText cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            hintText: 'Ingresa tu contraseña',
          ),
        ),
      );

      expect(find.text('Ingresa tu contraseña'), findsOneWidget);
    });

    testWidgets('muestra contador de caracteres', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            counterText: '0/50',
          ),
        ),
      );

      expect(find.text('0/50'), findsOneWidget);
    });

    testWidgets('target táctil mínimo 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
          ),
        ),
      );

      final field = find.byType(SfTextField).first;
      final size = tester.getSize(field);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('readOnly no permite cambiar visibilidad', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfPasswordField(
            label: 'Contraseña',
            readOnly: true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.visibility_off));
      await tester.pump();

      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });
  });
}
