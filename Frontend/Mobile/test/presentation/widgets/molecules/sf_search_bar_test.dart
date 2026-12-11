// Ticket FL-F2-10 — Widget SfSearchBar.
// Refs: PWA molecules/search-bar; búsqueda local; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_search_bar.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfSearchBar — renderizado', () {
    testWidgets('renderiza el campo de búsqueda con hintText', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar productos',
          ),
        ),
      );

      expect(find.text('Buscar productos'), findsOneWidget);
    });

    testWidgets('muestra ícono de lupa', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar',
          ),
        ),
      );

      expect(find.byIcon(Icons.search), findsOneWidget);
    });
  });

  group('SfSearchBar — entrada de texto', () {
    testWidgets('permite escribir en el campo', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'producto');
      expect(controller.text, 'producto');
    });

    testWidgets('invoca onSubmitted al enviar', (WidgetTester tester) async {
      String? submittedValue;
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
            onSubmitted: (value) => submittedValue = value,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'producto');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submittedValue, 'producto');
    });

    testWidgets('borra el texto al tocar el botón de clear', (WidgetTester tester) async {
      final controller = TextEditingController(text: 'producto');
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
            clearButton: true,
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      expect(controller.text, isEmpty);
    });

    testWidgets('no muestra botón de clear cuando clearButton es false', (WidgetTester tester) async {
      final controller = TextEditingController(text: 'producto');
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
            clearButton: false,
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsNothing);
    });
  });

  group('SfSearchBar — estados', () {
    testWidgets('estado disabled no permite escribir', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
            state: SfSearchBarState.disabled,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'producto');
      expect(controller.text, isEmpty);
    });

    testWidgets('estado error muestra mensaje de error', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar',
            state: SfSearchBarState.error,
            errorText: 'Búsqueda inválida',
          ),
        ),
      );

      expect(find.text('Búsqueda inválida'), findsOneWidget);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar',
            state: SfSearchBarState.loading,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('readOnly no permite editar', (WidgetTester tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        _wrap(
          SfSearchBar(
            hintText: 'Buscar',
            controller: controller,
            readOnly: true,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'producto');
      expect(controller.text, isEmpty);
    });
  });

  group('SfSearchBar — layout', () {
    testWidgets('target táctil mínimo 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar',
          ),
        ),
      );

      final searchBar = find.byType(SfSearchBar).first;
      final size = tester.getSize(searchBar);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfSearchBar(
            hintText: 'Buscar',
          ),
        ),
      );

      // El hintText es proporcionado externamente, no hardcodeado
      expect(find.text('Buscar'), findsOneWidget);
    });
  });
}
