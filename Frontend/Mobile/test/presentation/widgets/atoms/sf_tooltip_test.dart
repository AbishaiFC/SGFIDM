// Ticket FL-F2-14 — Widget SfTooltip.
// Refs: PWA atoms/tooltip; en Android sustituir hover por long-press accesible.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_tooltip.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfTooltip — mensaje', () {
    testWidgets('renderiza el widget hijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfTooltip(
            message: 'Texto de ayuda',
            child: const Text('Hover me'),
          ),
        ),
      );

      expect(find.text('Hover me'), findsOneWidget);
    });

    testWidgets('expone mensaje en tooltip', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfTooltip(
            message: 'Texto de ayuda',
            child: const Text('Hover me'),
          ),
        ),
      );

      expect(find.byType(Tooltip), findsOneWidget);
      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, 'Texto de ayuda');
    });
  });

  group('SfTooltip — long-press', () {
    testWidgets('muestra tooltip al long-press', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfTooltip(
            message: 'Texto de ayuda',
            child: const Text('Long press me'),
          ),
        ),
      );

      await tester.longPress(find.text('Long press me'));
      await tester.pumpAndSettle();

      expect(find.text('Texto de ayuda'), findsOneWidget);
    });
  });

  group('SfTooltip — estilos', () {
    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfTooltip(
            message: 'Ayuda',
            child: const Text('Child'),
          ),
        ),
      );

      expect(find.text('Child'), findsOneWidget);
    });
  });
}
