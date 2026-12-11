// Arnés de tests visuales del MVP SGFIDM.
// Ticket FL-F0-02 · dispositivo base: Android, 360 × 800 dp (Material 3).
// FL-DT-05: goldens separados por plataforma (el rasterizado de texto difiere
// entre Windows y la CI Ubuntu).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tamaño lógico del dispositivo base. Los golden tests se capturan aquí.
const Size androidPhoneSize = Size(360, 800);

/// Configura el viewport Android antes de bombear cualquier widget.
void setAndroidPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = androidPhoneSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() => tester.view.reset());
}

/// Bombea un widget dentro de un [MaterialApp] a 360 × 800 dp.
Future<void> pumpOnAndroidPhone(WidgetTester tester, Widget widget) async {
  setAndroidPhoneViewport(tester);
  await tester.pumpWidget(MaterialApp(home: widget));
}

/// Comparación golden reutilizable por las vistas del MVP.
/// Windows: `flutter test --update-goldens test/golden/golden_bundle_test.dart`.
/// Linux (CI): job `Regenerar goldens Linux`, artefacto `goldens-linux`.
/// La comparación pixel a pixel permanece activa en ambos sistemas.
Future<void> expectGolden(WidgetTester tester, Finder finder, String name) async {
  final golden = Platform.isLinux ? 'goldens/linux/$name.png' : 'goldens/$name.png';
  await expectLater(finder, matchesGoldenFile(golden));
}

void main() {
  testWidgets('el arnés fuerza el viewport Android 360 × 800', (WidgetTester tester) async {
    const etiqueta = Text('360 × 800');
    await pumpOnAndroidPhone(tester, const Scaffold(body: Center(child: etiqueta)));

    final size = MediaQuery.sizeOf(tester.element(find.text('360 × 800')));
    expect(size, androidPhoneSize);
  });
}
