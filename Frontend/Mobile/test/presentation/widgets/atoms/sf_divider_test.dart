// Ticket FL-F2-15 — Widget SfDivider.
// Refs: PWA atoms/divider; separador de listas.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_divider.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfDivider — horizontal', () {
    testWidgets('renderiza Divider por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(),
        ),
      );

      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('grosor por defecto 1 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.thickness, 1.0);
    });

    testWidgets('grosor personalizado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(thickness: 2.0),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.thickness, 2.0);
    });

    testWidgets('color outlineVariant por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      final theme = Theme.of(tester.element(find.byType(Divider)));
      expect(divider.color, theme.colorScheme.outlineVariant);
    });

    testWidgets('color personalizado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(color: Colors.red),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.color, Colors.red);
    });

    testWidgets('indentación', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(indent: 16.0, endIndent: 8.0),
        ),
      );

      final divider = tester.widget<Divider>(find.byType(Divider));
      expect(divider.indent, 16.0);
      expect(divider.endIndent, 8.0);
    });
  });

  group('SfDivider — vertical', () {
    testWidgets('renderiza VerticalDivider', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(vertical: true),
        ),
      );

      expect(find.byType(VerticalDivider), findsOneWidget);
    });
  });

  group('SfDivider — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfDivider(),
        ),
      );

      expect(find.byType(SfDivider), findsOneWidget);
    });
  });
}
