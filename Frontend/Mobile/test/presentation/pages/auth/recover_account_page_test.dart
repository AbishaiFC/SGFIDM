// Recuperación de cuenta — validación de correo, envío y error visible.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recover_account_page.dart';

Widget _wrap(RecoverAccountPage page) => MaterialApp(home: page);

void main() {
  testWidgets('renderiza formulario y botón de envío', (tester) async {
    await tester.pumpWidget(_wrap(const RecoverAccountPage()));
    await tester.pumpAndSettle();

    expect(find.text('Recupera tu cuenta'), findsOneWidget);
    expect(find.text('Enviar instrucciones'), findsOneWidget);
    expect(find.text('Volver al inicio de sesión'), findsOneWidget);
  });

  testWidgets('correo inválido: error visible y no llama onRecover',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_wrap(RecoverAccountPage(
      onRecover: (email) async => calls++,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'correo-malo');
    await tester.tap(find.text('Enviar instrucciones'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(
      find.text('Ingresa un correo electrónico válido.'),
      findsOneWidget,
    );
  });

  testWidgets('envío válido: llama onRecover con el correo recortado',
      (tester) async {
    String? sent;
    await tester.pumpWidget(_wrap(RecoverAccountPage(
      onRecover: (email) async => sent = email,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      '  ana@empresa.com ',
    );
    await tester.tap(find.text('Enviar instrucciones'));
    await tester.pumpAndSettle();

    expect(sent, 'ana@empresa.com');
  });

  testWidgets('error del repositorio: mensaje visible sin éxito falso',
      (tester) async {
    await tester.pumpWidget(_wrap(RecoverAccountPage(
      onRecover: (email) async => throw Exception('red'),
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'ana@empresa.com');
    await tester.tap(find.text('Enviar instrucciones'));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo enviar el correo. Inténtalo de nuevo.'),
      findsOneWidget,
    );
  });
}
