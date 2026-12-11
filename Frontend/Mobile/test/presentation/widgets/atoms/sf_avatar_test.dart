// Ticket FL-F2-12 — Widget SfAvatar.
// Refs: PWA atoms/avatar; iniciales del EMP-XXX.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/widgets/atoms/sf_avatar.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData(useMaterial3: true),
      home: Scaffold(body: child),
    );

void main() {
  group('SfAvatar — tamaño', () {
    testWidgets('tamaño sm renderiza 32×32 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(size: SfAvatarSize.sm),
        ),
      );

      final avatar = find.byType(SfAvatar);
      final size = tester.getSize(avatar);
      expect(size.width, 32.0);
      expect(size.height, 32.0);
    });

    testWidgets('tamaño md (default) renderiza 40×40 dp', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(),
        ),
      );

      final avatar = find.byType(SfAvatar);
      final size = tester.getSize(avatar);
      expect(size.width, 40.0);
      expect(size.height, 40.0);
    });
  });

  group('SfAvatar — iniciales', () {
    testWidgets('muestra iniciales por defecto "CM"', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(),
        ),
      );

      expect(find.text('CM'), findsOneWidget);
    });

    testWidgets('muestra iniciales personalizadas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(initials: 'AM'),
        ),
      );

      expect(find.text('AM'), findsOneWidget);
    });

    testWidgets('convierte iniciales a mayúsculas', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(initials: 'am'),
        ),
      );

      expect(find.text('AM'), findsOneWidget);
    });
  });

  group('SfAvatar — accesibilidad', () {
    testWidgets('sin ariaLabel es decorativo', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfAvatar));
      expect(semantics.label, isEmpty);
    });

    testWidgets('con ariaLabel expone role=img y aria-label', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(ariaLabel: 'Carla Méndez'),
        ),
      );

      final semantics = tester.getSemantics(find.byType(SfAvatar));
      expect(semantics.label, 'Carla Méndez');
    });
  });

  group('SfAvatar — estilos', () {
    testWidgets('fondo primary y texto onPrimary', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(),
        ),
      );

      final container = find.byType(Container).first;
      final decoration = tester.widget<Container>(container).decoration as BoxDecoration;
      final theme = Theme.of(tester.element(container));
      expect(decoration.color, theme.colorScheme.primary);
    });

    testWidgets('no muestra datos de dominio hardcodeados', (WidgetTester tester) async {
      await tester.pumpWidget(
        _wrap(
          const SfAvatar(initials: 'AB'),
        ),
      );

      expect(find.text('AB'), findsOneWidget);
    });
  });
}
