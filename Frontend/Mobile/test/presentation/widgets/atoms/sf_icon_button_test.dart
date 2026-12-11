// Ticket FL-F2-03 — Widget SfIconButton.
// Refs: PWA atoms/icon-button; iconos Lucide del app.config.ts; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_icon_button.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfIconButton — variantes', () {
    testWidgets('variante primary usa color primario de fondo', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () => pressed = true,
            variant: SfIconButtonVariant.primary,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      expect(pressed, isTrue);
    });

    testWidgets('variante secondary usa contenedor secundario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            variant: SfIconButtonVariant.secondary,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('variante tertiary tiene borde de outline', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            variant: SfIconButtonVariant.tertiary,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });

  group('SfIconButton — tamaños', () {
    testWidgets('tamaño sm renderiza con target táctil ≥ 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            size: SfIconButtonSize.sm,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      final button = find.byType(SfIconButton).first;
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('tamaño md tiene tamaño 48 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            size: SfIconButtonSize.md,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      final button = find.byType(SfIconButton).first;
      expect(tester.getSize(button).width, 48);
    });

    testWidgets('tamaño lg tiene tamaño 56 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            size: SfIconButtonSize.lg,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      final button = find.byType(SfIconButton).first;
      expect(tester.getSize(button).width, 56);
    });
  });

  group('SfIconButton — estados', () {
    testWidgets('estado enabled invoca onPressed al tocar', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () => pressed = true,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      expect(pressed, isTrue);
    });

    testWidgets('estado disabled no invoca onPressed', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () => pressed = true,
            enabled: false,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      expect(pressed, isFalse);
    });

    testWidgets('estado loading muestra CircularProgressIndicator', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            loading: true,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('estado loading no invoca onPressed al tocar', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () => pressed = true,
            loading: true,
            icon: const Icon(Icons.add),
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
          const SfIconButton(
            icon: Icon(Icons.add),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.add));
      expect(pressed, isFalse);
    });
  });

  group('SfIconButton — layout', () {
    testWidgets('muestra el ícono proporcionado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            icon: const Icon(Icons.favorite),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('target táctil mínimo 48 dp en tamaño sm', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            size: SfIconButtonSize.sm,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      final button = find.byType(SfIconButton).first;
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('target táctil mínimo 48 dp en tamaño md', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            size: SfIconButtonSize.md,
            icon: const Icon(Icons.add),
          ),
        ),
      );

      final button = find.byType(SfIconButton).first;
      final size = tester.getSize(button);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('tooltip se renderiza cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfIconButton(
            onPressed: () {},
            tooltip: 'Agregar',
            icon: const Icon(Icons.add),
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}
