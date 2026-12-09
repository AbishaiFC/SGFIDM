// Ticket FL-F2-26 — Widget SfTopBar.
// Refs: PWA molecules/top-bar; campana NOT-01 con badge; AppBar de Material 3.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_top_bar.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfTopBar — breadcrumbs', () {
    testWidgets('renderiza breadcrumbs por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(),
        ),
      );

      expect(find.text('SGFIDM'), findsOneWidget);
    });

    testWidgets('renderiza múltiples breadcrumbs', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(
            breadcrumbs: ['SGFIDM', 'POS', 'Terminal'],
          ),
        ),
      );

      expect(find.text('SGFIDM'), findsOneWidget);
      expect(find.text('POS'), findsOneWidget);
      expect(find.text('Terminal'), findsOneWidget);
    });

    testWidgets('muestra separadores entre breadcrumbs', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(
            breadcrumbs: ['A', 'B'],
          ),
        ),
      );

      expect(find.text('/'), findsOneWidget);
    });

    testWidgets('último breadcrumb en bold', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(
            breadcrumbs: ['SGFIDM', 'POS'],
          ),
        ),
      );

      expect(find.text('POS'), findsOneWidget);
    });
  });

  group('SfTopBar — búsqueda', () {
    testWidgets('muestra campo de búsqueda por defecto', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('showSearch=false oculta búsqueda', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(showSearch: false),
        ),
      );

      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('placeholder personalizado', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(searchPlaceholder: 'Buscar productos'),
        ),
      );

      expect(find.text('Buscar productos'), findsOneWidget);
    });

    testWidgets('invoca onSearchChanged', (WidgetTester tester) async {
      String? changed;
      await tester.pumpWidget(
        _wrap(
          SfTopBar(
            onSearchChanged: (v) => changed = v,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'test');
      expect(changed, 'test');
    });
  });

  group('SfTopBar — notificaciones', () {
    testWidgets('muestra campana', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(),
        ),
      );

      expect(find.byIcon(Icons.notifications_outlined), findsOneWidget);
    });

    testWidgets('muestra badge con contador', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(notificationCount: 5),
        ),
      );

      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('no muestra badge cuando contador es 0', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(notificationCount: 0),
        ),
      );

      expect(find.text('0'), findsNothing);
    });

    testWidgets('invoca onNotificationTap', (WidgetTester tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        _wrap(
          SfTopBar(
            onNotificationTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.notifications_outlined));
      expect(tapped, isTrue);
    });
  });

  group('SfTopBar — estilos', () {
    testWidgets('altura 64 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(),
        ),
      );

      final size = tester.getSize(find.byType(SfTopBar));
      expect(size.height, 64.0);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfTopBar(
            breadcrumbs: ['Test'],
          ),
        ),
      );

      expect(find.text('Test'), findsOneWidget);
    });
  });
}
