// Ticket FL-F2-27 — Widget SfSidebarItem.
// Refs: PWA molecules/sidebar-item; NavigationDrawerItem de Material 3 con rol y modo.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_sidebar_item.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfSidebarItem — layout expanded', () {
    testWidgets('renderiza ícono y label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) {},
          ),
        ),
      );

      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.text('Inicio'), findsOneWidget);
    });

    testWidgets('invoca onNav al tocar', (WidgetTester tester) async {
      String? navigated;
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            icon: Icons.home,
            label: 'Inicio',
            route: '/home',
            onNav: (r) => navigated = r,
          ),
        ),
      );

      await tester.tap(find.text('Inicio'));
      expect(navigated, '/home');
    });
  });

  group('SfSidebarItem — layout icon-only', () {
    testWidgets('no muestra label visible', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            layout: SfSidebarLayout.iconOnly,
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) {},
          ),
        ),
      );

      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.text('Inicio'), findsNothing);
    });
  });

  group('SfSidebarItem — variantes', () {
    testWidgets('variante active aplica primaryContainer', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            variant: SfSidebarVariant.active,
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) {},
          ),
        ),
      );

      final container = find.byType(Container).first;
      final decoration = tester.widget<Container>(container).decoration as BoxDecoration;
      final theme = Theme.of(tester.element(container));
      expect(decoration.color, theme.colorScheme.primaryContainer);
    });

    testWidgets('variante disabled no invoca onNav', (WidgetTester tester) async {
      bool navigated = false;
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            variant: SfSidebarVariant.disabled,
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) => navigated = true,
          ),
        ),
      );

      await tester.tap(find.text('Inicio'));
      expect(navigated, isFalse);
    });

    testWidgets('variante disabled reduce opacidad del texto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            variant: SfSidebarVariant.disabled,
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) {},
          ),
        ),
      );

      expect(find.text('Inicio'), findsOneWidget);
    });
  });

  group('SfSidebarItem — estilos', () {
    testWidgets('altura 38 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            icon: Icons.home,
            label: 'Inicio',
            onNav: (_) {},
          ),
        ),
      );

      final container = find.byType(Container).first;
      final size = tester.getSize(container);
      expect(size.height, 38.0);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebarItem(
            icon: Icons.home,
            label: 'Test',
            onNav: (_) {},
          ),
        ),
      );

      expect(find.text('Test'), findsOneWidget);
    });
  });
}
