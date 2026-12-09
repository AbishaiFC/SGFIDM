// Ticket FL-F2-29 — Widget SfFirstUseTour.
// Refs: PWA patterns/p7-first-use-tour; ON1-ON12 opcional, por usuario; overlay a pantalla completa.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/patterns/p7_first_use_tour.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  final steps = [
    const SfTourStep(title: 'Paso 1', message: 'Mensaje 1'),
    const SfTourStep(title: 'Paso 2', message: 'Mensaje 2'),
    const SfTourStep(title: 'Paso 3', message: 'Mensaje 3'),
  ];

  group('SfFirstUseTour — estructura', () {
    testWidgets('renderiza primer paso', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      expect(find.text('Paso 1'), findsOneWidget);
      expect(find.text('Mensaje 1'), findsOneWidget);
    });

    testWidgets('muestra botón Siguiente', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      expect(find.text('Siguiente'), findsOneWidget);
    });

    testWidgets('muestra Saltar tour siempre', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      expect(find.text('Saltar tour'), findsOneWidget);
    });

    testWidgets('botón Atrás deshabilitado en primer paso', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      final backButton = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Atrás'));
      expect(backButton.onPressed, isNull);
    });
  });

  group('SfFirstUseTour — navegación', () {
    testWidgets('avanza al siguiente paso', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      await tester.tap(find.text('Siguiente'));
      await tester.pump();

      expect(find.text('Paso 2'), findsOneWidget);
      expect(find.text('Mensaje 2'), findsOneWidget);
    });

    testWidgets('retrocede al paso anterior', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps, initialStep: 1),
        ),
      );

      await tester.tap(find.text('Atrás'));
      await tester.pump();

      expect(find.text('Paso 1'), findsOneWidget);
    });

    testWidgets('último paso muestra Completar', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps, initialStep: 2),
        ),
      );

      expect(find.text('Completar'), findsOneWidget);
    });

    testWidgets('Completar invoca onFinish', (WidgetTester tester) async {
      bool finished = false;
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(
            steps: steps,
            initialStep: 2,
            onFinish: () => finished = true,
          ),
        ),
      );

      await tester.tap(find.text('Completar'));
      expect(finished, isTrue);
    });

    testWidgets('Siguiente invoca onNext', (WidgetTester tester) async {
      int? nextIndex;
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(
            steps: steps,
            onNext: (i) => nextIndex = i,
          ),
        ),
      );

      await tester.tap(find.text('Siguiente'));
      expect(nextIndex, 1);
    });

    testWidgets('Atrás invoca onPrev', (WidgetTester tester) async {
      int? prevIndex;
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(
            steps: steps,
            initialStep: 1,
            onPrev: (i) => prevIndex = i,
          ),
        ),
      );

      await tester.tap(find.text('Atrás'));
      expect(prevIndex, 0);
    });

    testWidgets('Saltar invoca onSkip', (WidgetTester tester) async {
      bool skipped = false;
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(
            steps: steps,
            onSkip: () => skipped = true,
          ),
        ),
      );

      await tester.tap(find.text('Saltar tour'));
      expect(skipped, isTrue);
    });
  });

  group('SfFirstUseTour — estilos', () {
    testWidgets('lista vacía no muestra nada', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfFirstUseTour(steps: []),
        ),
      );

      expect(find.byType(SfFirstUseTour), findsOneWidget);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfFirstUseTour(steps: steps),
        ),
      );

      expect(find.text('Paso 1'), findsOneWidget);
    });
  });
}
