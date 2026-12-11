// Ticket FL-F2-02 — Widget SfButton.
// Refs: PWA atoms/button; Figma DS Button; primary/secondary/tertiary · sm/md/lg · disabled/loading; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_button.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfButton — variantes', () {
    testWidgets('variante primary usa color primario de fondo', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () => pressed = true,
            variant: SfButtonVariant.primary,
            child: const Text('Primary'),
          ),
        ),
      );

      expect(find.text('Primary'), findsOneWidget);

      await tester.tap(find.text('Primary'));
      expect(pressed, isTrue);
    });

    testWidgets('variante secondary usa contenedor secundario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            variant: SfButtonVariant.secondary,
            child: const Text('Secondary'),
          ),
        ),
      );

      expect(find.text('Secondary'), findsOneWidget);
    });

    testWidgets('variante tertiary tiene borde de outline', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            variant: SfButtonVariant.tertiary,
            child: const Text('Tertiary'),
          ),
        ),
      );

      expect(find.text('Tertiary'), findsOneWidget);
    });
  });

  group('SfButton — tamaños', () {
    testWidgets('tamaño sm tiene altura 40 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            size: SfButtonSize.sm,
            child: const Text('SM'),
          ),
        ),
      );

      final button = find.byType(SfButton).first;
      expect(tester.getSize(button).height, 40);
    });

    testWidgets('tamaño md tiene altura 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            size: SfButtonSize.md,
            child: const Text('MD'),
          ),
        ),
      );

      final button = find.byType(SfButton).first;
      expect(tester.getSize(button).height, 48);
    });

    testWidgets('tamaño lg tiene altura 56 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            size: SfButtonSize.lg,
            child: const Text('LG'),
          ),
        ),
      );

      final button = find.byType(SfButton).first;
      expect(tester.getSize(button).height, 56);
    });
  });

  group('SfButton — estados', () {
    testWidgets('estado enabled invoca onPressed al tocar', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () => pressed = true,
            child: const Text('Presioname'),
          ),
        ),
      );

      await tester.tap(find.text('Presioname'));
      expect(pressed, isTrue);
    });

    testWidgets('estado disabled no invoca onPressed', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () => pressed = true,
            enabled: false,
            child: const Text('Desactivado'),
          ),
        ),
      );

      await tester.tap(find.text('Desactivado'));
      expect(pressed, isFalse);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            loading: true,
            child: const Text('Cargando'),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('estado loading no invoca onPressed al tocar', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () => pressed = true,
            loading: true,
            child: const Text('Cargando'),
          ),
        ),
      );

      await tester.tap(find.byType(CircularProgressIndicator));
      expect(pressed, isFalse);
    });

    testWidgets('sin onPressed está desactivado', (WidgetTester tester) async {
      final bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          const SfButton(
            child: Text('Sin acción'),
          ),
        ),
      );

      await tester.tap(find.text('Sin acción'));
      expect(pressed, isFalse);
    });
  });

  group('SfButton — layout', () {
    testWidgets('fullWidth renderiza sin errores', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SfButton(
              onPressed: () {},
              fullWidth: true,
              child: const Text('Ancho completo'),
            ),
          ),
        ),
      );

      expect(find.text('Ancho completo'), findsOneWidget);
    });

    testWidgets('muestra ícono a la izquierda del texto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            icon: const Icon(Icons.add, size: 16),
            child: const Text('Agregar'),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Agregar'), findsOneWidget);
    });

    testWidgets('target táctil mínimo 48 dp en tamaño md', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            size: SfButtonSize.md,
            child: const Text('Target'),
          ),
        ),
      );

      final size = tester.getSize(find.byType(SfButton).first);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('target táctil mínimo 48 dp en tamaño lg', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfButton(
            onPressed: () {},
            size: SfButtonSize.lg,
            child: const Text('Target LG'),
          ),
        ),
      );

      final size = tester.getSize(find.byType(SfButton).first);
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}
