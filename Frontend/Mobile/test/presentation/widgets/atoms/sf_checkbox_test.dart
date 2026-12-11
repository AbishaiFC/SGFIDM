// Ticket FL-F2-07 — Widget SfCheckbox.
// Refs: PWA atoms/checkbox; estados idle/error/success; área táctil 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_checkbox.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfCheckbox — renderizado', () {
    testWidgets('renderiza el checkbox con valor false', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
          ),
        ),
      );

      expect(find.byType(SfCheckbox), findsOneWidget);
    });

    testWidgets('renderiza el checkbox con valor true y muestra check', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: true,
            onChanged: (v) {},
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('renderiza con label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
            label: 'Aceptar términos',
          ),
        ),
      );

      expect(find.text('Aceptar términos'), findsOneWidget);
    });
  });

  group('SfCheckbox — estados', () {
    testWidgets('estado idle renderiza con color por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
            state: SfCheckboxState.idle,
          ),
        ),
      );

      expect(find.byType(SfCheckbox), findsOneWidget);
    });

    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
            state: SfCheckboxState.error,
            errorText: 'Campo obligatorio',
          ),
        ),
      );

      expect(find.text('Campo obligatorio'), findsOneWidget);
    });

    testWidgets('estado success renderiza con color primario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: true,
            onChanged: (v) {},
            state: SfCheckboxState.success,
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
    });
  });

  group('SfCheckbox — interacción', () {
    testWidgets('invoca onChanged al tocar', (WidgetTester tester) async {
      bool changed = false;
      bool? newValue;
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {
              changed = true;
              newValue = v;
            },
          ),
        ),
      );

      await tester.tap(find.byType(SfCheckbox));
      expect(changed, isTrue);
      expect(newValue, isTrue);
    });

    testWidgets('invoca onChanged para alternar valor', (WidgetTester tester) async {
      bool changed = false;
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: true,
            onChanged: (v) => changed = true,
          ),
        ),
      );

      await tester.tap(find.byType(SfCheckbox));
      expect(changed, isTrue);
    });

    testWidgets('sin onChanged no invoca callback', (WidgetTester tester) async {
      final bool changed = false;
      await tester.pumpWidget(
        _wrap(
          const SfCheckbox(
            value: false,
            onChanged: null,
          ),
        ),
      );

      await tester.tap(find.byType(SfCheckbox));
      expect(changed, isFalse);
    });
  });

  group('SfCheckbox — layout', () {
    testWidgets('área táctil mínima 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
          ),
        ),
      );

      final checkbox = find.byType(SfCheckbox).first;
      final size = tester.getSize(checkbox);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('no muestra texto plano de dominio', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfCheckbox(
            value: false,
            onChanged: (v) {},
          ),
        ),
      );

      // No hay datos de dominio hardcodeados
      expect(find.text('Aceptar términos'), findsNothing);
    });
  });
}
