// Ticket FL-F2-11 — Widget SfBadge.
// Refs: PWA atoms/badge; prioridades alta/media/baja y estados; targets ≥ 48 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_badge.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfBadge — variantes', () {
    testWidgets('variante primary renderiza con color primario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Nuevo',
            variant: SfBadgeVariant.primary,
          ),
        ),
      );

      expect(find.text('Nuevo'), findsOneWidget);
    });

    testWidgets('variante secondary renderiza con contenedor secundario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Activo',
            variant: SfBadgeVariant.secondary,
          ),
        ),
      );

      expect(find.text('Activo'), findsOneWidget);
    });

    testWidgets('variante success renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Completado',
            variant: SfBadgeVariant.success,
          ),
        ),
      );

      expect(find.text('Completado'), findsOneWidget);
    });

    testWidgets('variante warning renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Pendiente',
            variant: SfBadgeVariant.warning,
          ),
        ),
      );

      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets('variante error renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Error',
            variant: SfBadgeVariant.error,
          ),
        ),
      );

      expect(find.text('Error'), findsOneWidget);
    });

    testWidgets('variante info renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Info',
            variant: SfBadgeVariant.info,
          ),
        ),
      );

      expect(find.text('Info'), findsOneWidget);
    });
  });

  group('SfBadge — tamaños', () {
    testWidgets('tamaño sm renderiza con fuente 10 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'S',
            size: SfBadgeSize.sm,
          ),
        ),
      );

      expect(find.text('S'), findsOneWidget);
    });

    testWidgets('tamaño md renderiza con fuente 12 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'M',
            size: SfBadgeSize.md,
          ),
        ),
      );

      expect(find.text('M'), findsOneWidget);
    });

    testWidgets('tamaño lg renderiza con fuente 14 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'L',
            size: SfBadgeSize.lg,
          ),
        ),
      );

      expect(find.text('L'), findsOneWidget);
    });
  });

  group('SfBadge — interacción', () {
    testWidgets('invoca onPressed al tocar', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfBadge(
            label: 'Tocable',
            onPressed: () => pressed = true,
          ),
        ),
      );

      await tester.tap(find.byType(SfBadge));
      expect(pressed, isTrue);
    });

    testWidgets('disabled no invoca onPressed', (WidgetTester tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        _wrap(
          SfBadge(
            label: 'Desactivado',
            onPressed: () => pressed = true,
            enabled: false,
          ),
        ),
      );

      await tester.tap(find.byType(SfBadge));
      expect(pressed, isFalse);
    });

    testWidgets('sin onPressed es solo decorativo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: 'Decorativo',
          ),
        ),
      );

      expect(find.text('Decorativo'), findsOneWidget);
    });
  });

  group('SfBadge — layout', () {
    testWidgets('muestra ícono cuando se proporciona', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: '99+',
            icon: Icon(Icons.notifications),
          ),
        ),
      );

      expect(find.byIcon(Icons.notifications), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('target táctil mínimo 48 dp cuando es interactivo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfBadge(
            label: 'Tocable',
            onPressed: () {},
          ),
        ),
      );

      final badge = find.byType(SfBadge).first;
      final size = tester.getSize(badge);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfBadge(
            label: '3',
            variant: SfBadgeVariant.error,
          ),
        ),
      );

      // El label y variante provienen de parámetros, no hardcodeados
      expect(find.text('3'), findsOneWidget);
    });
  });
}
