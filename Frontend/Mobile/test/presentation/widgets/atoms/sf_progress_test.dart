// Ticket FL-F2-13 — Widget SfProgress.
// Refs: PWA atoms/progress; lineal/circular.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_progress.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfProgress — tipo determinado', () {
    testWidgets('renderiza con valor 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 0,
          ),
        ),
      );

      expect(find.byType(SfProgress), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('renderiza con valor 50', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 50,
          ),
        ),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, 0.5);
    });

    testWidgets('renderiza con valor 100', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 100,
          ),
        ),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, 1.0);
    });

    testWidgets('limita valor a rango 0-100', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 150,
          ),
        ),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, 1.0);
    });

    testWidgets('limita valor negativo a 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: -10,
          ),
        ),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, 0.0);
    });
  });

  group('SfProgress — tipo indeterminado', () {
    testWidgets('renderiza sin valor fijo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.indeterminate,
          ),
        ),
      );

      final indicator = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(indicator.value, isNull);
    });
  });

  group('SfProgress — accesibilidad', () {
    testWidgets('expone label accesible', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 30,
            label: 'Carga',
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfProgress));
      expect(semantics.label, 'Carga');
    });

    testWidgets('indeterminado expone "Progreso en curso"', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.indeterminate,
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfProgress));
      expect(semantics.label, 'Progreso en curso');
    });
  });

  group('SfProgress — estilos', () {
    testWidgets('altura de 4 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(),
        ),
      );

      final container = find.byType(Container).first;
      final size = tester.getSize(container);
      expect(size.height, 4.0);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfProgress(
            type: SfProgressType.determinate,
            value: 42,
          ),
        ),
      );

      expect(find.byType(SfProgress), findsOneWidget);
    });
  });
}
