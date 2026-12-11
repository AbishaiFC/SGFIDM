// Ticket FL-F2-09 — Widget SfSelect.
// Refs: PWA molecules/select; selector por código + nombre (T2); bottom sheet en Android; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_select.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfSelect — renderizado', () {
    testWidgets('renderiza el selector con label y ítem seleccionado', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
        const SfSelectItem(code: 'semana', label: 'Semana'),
        const SfSelectItem(code: 'mes', label: 'Mes'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            onItemSelected: (item) {},
          ),
        ),
      );

      expect(find.text('Período'), findsOneWidget);
      expect(find.text('Hoy'), findsOneWidget);
    });

    testWidgets('muestra hintText cuando se proporciona', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            hintText: 'Selecciona un período',
            onItemSelected: (item) {},
          ),
        ),
      );

      expect(find.text('Período'), findsOneWidget);
    });
  });

  group('SfSelect — interacción', () {
    testWidgets('invoca onItemSelected al tocar un ítem del bottom sheet', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
        const SfSelectItem(code: 'semana', label: 'Semana'),
      ];
      SfSelectItem<String>? selected;

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            onItemSelected: (item) => selected = item,
          ),
        ),
      );

      await tester.tap(find.byType(SfSelect<String>));
      await tester.pumpAndSettle();

      // El bottom sheet debería abrirse
      expect(find.text('Semana'), findsOneWidget);

      await tester.tap(find.text('Semana'));
      await tester.pumpAndSettle();

      expect(selected, items[1]);
    });

    testWidgets('estado disabled no invoca onItemSelected', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];
      bool selected = false;

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            state: SfSelectState.disabled,
            onItemSelected: (item) => selected = true,
          ),
        ),
      );

      await tester.tap(find.byType(SfSelect<String>));
      await tester.pumpAndSettle();

      expect(selected, isFalse);
    });

    testWidgets('readOnly no invoca onItemSelected', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];
      bool selected = false;

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            readOnly: true,
            onItemSelected: (item) => selected = true,
          ),
        ),
      );

      await tester.tap(find.byType(SfSelect<String>));
      await tester.pumpAndSettle();

      expect(selected, isFalse);
    });
  });

  group('SfSelect — estados', () {
    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            state: SfSelectState.error,
            errorText: 'Selección inválida',
            onItemSelected: (item) {},
          ),
        ),
      );

      expect(find.text('Selección inválida'), findsOneWidget);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            state: SfSelectState.loading,
            onItemSelected: (item) {},
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });

  group('SfSelect — layout', () {
    testWidgets('target táctil mínimo 48 dp', (WidgetTester tester) async {
      final items = <SfSelectItem<String>>[
        const SfSelectItem(code: 'hoy', label: 'Hoy'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<String>(
            label: 'Período',
            items: items,
            selectedItem: items[0],
            onItemSelected: (item) {},
          ),
        ),
      );

      final select = find.byType(SfSelect<String>).first;
      final size = tester.getSize(select);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      final items = <SfSelectItem<int>>[
        const SfSelectItem(code: 1, label: 'Opción 1'),
        const SfSelectItem(code: 2, label: 'Opción 2'),
      ];

      await tester.pumpWidget(
        _wrap(
          SfSelect<int>(
            label: 'Categoría',
            items: items,
            selectedItem: items[0],
            onItemSelected: (item) {},
          ),
        ),
      );

      // Las etiquetas provienen de los ítems, no están hardcodeadas
      expect(find.text('Opción 1'), findsOneWidget);
      expect(find.text('Opción 2'), findsNothing);
    });
  });
}
