// Confirmación de recuperación enviada — correo enmascarado y reenvío real.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recovery_sent_page.dart';

Widget _wrap(RecoverySentPage page) => MaterialApp(home: page);

void main() {
  testWidgets('muestra el correo enmascarado y las instrucciones',
      (tester) async {
    await tester.pumpWidget(_wrap(const RecoverySentPage(
      email: 'ana.martinez@empresa.com',
    )));
    await tester.pumpAndSettle();

    expect(find.text('Instrucciones enviadas'), findsOneWidget);
    expect(find.text('a•••••@empresa.com'), findsOneWidget);
    expect(find.textContaining('correo no deseado'), findsOneWidget);
    expect(find.text('Enviar de nuevo'), findsOneWidget);
    expect(find.text('Volver al inicio de sesión'), findsOneWidget);
  });

  testWidgets('sin correo en contexto: fallback enmascarado y sin reenvío',
      (tester) async {
    await tester.pumpWidget(_wrap(const RecoverySentPage()));
    await tester.pumpAndSettle();

    expect(find.text('e•••••@empresa.com'), findsOneWidget);
    expect(find.text('Enviar de nuevo'), findsNothing);
  });

  testWidgets('reenviar: llama onResend con el correo y confirma',
      (tester) async {
    String? resent;
    await tester.pumpWidget(_wrap(RecoverySentPage(
      email: 'ana@empresa.com',
      onResend: (email) async => resent = email,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enviar de nuevo'));
    await tester.pumpAndSettle();

    expect(resent, 'ana@empresa.com');
    expect(
      find.text('Te enviamos un nuevo enlace de recuperación.'),
      findsOneWidget,
    );
  });

  testWidgets('reenviar con error: mensaje visible', (tester) async {
    await tester.pumpWidget(_wrap(RecoverySentPage(
      email: 'ana@empresa.com',
      onResend: (email) async => throw Exception('red'),
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enviar de nuevo'));
    await tester.pumpAndSettle();

    expect(find.text('No se pudo reenviar el correo.'), findsOneWidget);
  });

  testWidgets('volver al inicio de sesión invoca el callback', (tester) async {
    var back = false;
    await tester.pumpWidget(_wrap(RecoverySentPage(
      email: 'ana@empresa.com',
      onBackToLogin: () => back = true,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Volver al inicio de sesión'));
    await tester.pumpAndSettle();

    expect(back, isTrue);
  });
}
