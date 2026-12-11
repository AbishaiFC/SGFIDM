// Ticket FL-F7-02 — Golden tests Android contra Figma.
// Capturas oficiales a 360 × 800 dp; comprobación de overflow a 320 dp.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../widget_test.dart';
import 'golden_bundle.dart';

void main() {
  testWidgets('el bundle cubre 14 frames + 3 pantallas de soporte',
      (WidgetTester tester) async {
    expect(goldenCases, hasLength(17));
    expect(
      goldenCases.map((c) => c.name).toSet(),
      hasLength(17),
      reason: 'nombres de golden únicos',
    );
  });

  for (final goldenCase in goldenCases) {
    testWidgets('golden ${goldenCase.name} a 360 × 800', (tester) async {
      setAndroidPhoneViewport(tester);
      await tester.pumpWidget(goldenApp(goldenCase.build()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull,
          reason: '${goldenCase.name} no debe desbordar a 360 × 800');
      await expectGolden(tester, find.byType(MaterialApp), goldenCase.name);
    });
  }

  testWidgets('ninguna pantalla desborda a 320 dp de ancho', (tester) async {
    for (final goldenCase in goldenCases) {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(goldenApp(goldenCase.build()));
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: '${goldenCase.name} desborda a 320 dp',
      );
    }
  });
}
