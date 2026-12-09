// Ticket FL-F2-28 — Widget SfSidebar.
// Refs: PWA organisms/sidebar (248 px solo referencia visual); en Android NavigationDrawer, nunca sidebar fijo; SafeArea y back gesture.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/organisms/sf_sidebar.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  final items = [
    const SfSidebarNavItem(icon: Icons.home, label: 'Inicio', route: '/home'),
    const SfSidebarNavItem(icon: Icons.settings, label: 'Config', route: '/settings'),
  ];

  group('SfSidebar — estructura', () {
    testWidgets('renderiza nombre del negocio', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            nameNegocio: 'Mi Tienda',
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Mi Tienda'), findsOneWidget);
    });

    testWidgets('renderiza items de navegación', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Config'), findsOneWidget);
    });

    testWidgets('renderiza nombre de usuario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            nameUser: 'Juan Pérez',
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Juan Pérez'), findsOneWidget);
    });

    testWidgets('renderiza iniciales del usuario', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            initials: 'JP',
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('JP'), findsOneWidget);
    });
  });

  group('SfSidebar — icon-only', () {
    testWidgets('oculta textos en modo icon-only', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            isIconOnly: true,
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Inicio'), findsNothing);
      expect(find.byIcon(Icons.home), findsOneWidget);
    });
  });

  group('SfSidebar — navegación', () {
    testWidgets('invoca onNav al seleccionar item', (WidgetTester tester) async {
      String? navigated;
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            items: items,
            onNav: (r) => navigated = r,
          ),
        ),
      );

      await tester.pumpAndSettle();
      // Tap the first ListTile
      final listTile = find.byType(ListTile).last;
      await tester.tap(listTile);
      await tester.pump();
      expect(navigated, '/settings');
    });
  });

  group('SfSidebar — estilos', () {
    testWidgets('usa SafeArea', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(SafeArea), findsAtLeastNWidgets(1));
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          SfSidebar(
            nameNegocio: 'Test Business',
            items: items,
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Test Business'), findsOneWidget);
    });
  });
}
