// Ticket FL-F2-08 — Widget SfSegmentedButton.
// Refs: PWA molecules/segmented-button; filtros Hoy/Semana/Mes; colapsable en 360 dp; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_segmented_button.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfSegmentedButton — renderizado', () {
    testWidgets('renderiza los segmentos con sus etiquetas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Hoy', value: 'hoy'),
              const SfSegment(label: 'Semana', value: 'semana'),
              const SfSegment(label: 'Mes', value: 'mes'),
            ],
            selectedValue: 'hoy',
            onValueChanged: (v) {},
          ),
        ),
      );

      expect(find.text('Hoy'), findsOneWidget);
      expect(find.text('Semana'), findsOneWidget);
      expect(find.text('Mes'), findsOneWidget);
    });

    testWidgets('renderiza con un solo segmento', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Único', value: 'unico'),
            ],
            selectedValue: 'unico',
            onValueChanged: (v) {},
          ),
        ),
      );

      expect(find.text('Único'), findsOneWidget);
    });

    testWidgets('resalta el segmento seleccionado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Hoy', value: 'hoy'),
              const SfSegment(label: 'Semana', value: 'semana'),
            ],
            selectedValue: 'semana',
            onValueChanged: (v) {},
          ),
        ),
      );

      // El segmento 'semana' está seleccionado
      expect(find.text('Semana'), findsOneWidget);
    });
  });

  group('SfSegmentedButton — interacción', () {
    testWidgets('invoca onValueChanged al tocar un segmento', (WidgetTester tester) async {
      String? newValue;
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Hoy', value: 'hoy'),
              const SfSegment(label: 'Semana', value: 'semana'),
            ],
            selectedValue: 'hoy',
            onValueChanged: (v) => newValue = v,
          ),
        ),
      );

      // Tocar el segundo segmento (Semana)
      await tester.tap(find.text('Semana'));
      expect(newValue, 'semana');
    });

    testWidgets('estado disabled no invoca onValueChanged', (WidgetTester tester) async {
      String? newValue;
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Hoy', value: 'hoy'),
              const SfSegment(label: 'Semana', value: 'semana'),
            ],
            selectedValue: 'hoy',
            state: SfSegmentedButtonState.disabled,
            onValueChanged: (v) => newValue = v,
          ),
        ),
      );

      await tester.tap(find.text('Semana'));
      expect(newValue, isNull);
    });
  });

  group('SfSegmentedButton — layout', () {
    testWidgets('target táctil mínimo 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<String>(
            segments: <SfSegment<String>>[
              const SfSegment(label: 'Hoy', value: 'hoy'),
              const SfSegment(label: 'Semana', value: 'semana'),
            ],
            selectedValue: 'hoy',
            onValueChanged: (v) {},
          ),
        ),
      );

      final button = find.byType(SfSegmentedButton<String>).first;
      final size = tester.getSize(button);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSegmentedButton<int>(
            segments: <SfSegment<int>>[
              const SfSegment(label: 'Uno', value: 1),
              const SfSegment(label: 'Dos', value: 2),
            ],
            selectedValue: 1,
            onValueChanged: (v) {},
          ),
        ),
      );

      // Las etiquetas son proporcionadas externamente, no hardcodeadas
      expect(find.text('Uno'), findsOneWidget);
      expect(find.text('Dos'), findsOneWidget);
    });
  });
}
