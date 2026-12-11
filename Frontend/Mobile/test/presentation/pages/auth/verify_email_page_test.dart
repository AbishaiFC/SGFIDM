// Verificación de correo — enlace con token, estado pendiente y reenvío.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/verify_email_page.dart';

Widget _wrap(VerifyEmailPage page) => MaterialApp(home: page);

/// Va al final del cooldown (60 s) sin depender de pumpAndSettle (el Timer
/// periódico mantendría frames programados).
Future<void> _advancePastCooldown(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 60));
  await tester.pump();
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  testWidgets('con token válido: verifica y muestra éxito', (tester) async {
    String? seenToken;
    var back = false;
    await tester.pumpWidget(_wrap(VerifyEmailPage(
      token: 'tok-abc',
      onVerifyToken: (token) async => seenToken = token,
      onBackToLogin: () => back = true,
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(seenToken, 'tok-abc');
    expect(find.text('Correo verificado'), findsOneWidget);

    await tester.tap(find.text('Ir a iniciar sesión'));
    await tester.pump();
    expect(back, isTrue);

    await _unmount(tester);
  });

  testWidgets('con token inválido: muestra error diferenciado',
      (tester) async {
    await tester.pumpWidget(_wrap(VerifyEmailPage(
      token: 'tok-malo',
      onVerifyToken: (token) async => throw Exception('expirado'),
    )));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Enlace inválido o expirado'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('pendiente: muestra el correo y el reenvío respeta el cooldown',
      (tester) async {
    final List<String> resent = <String>[];
    await tester.pumpWidget(_wrap(VerifyEmailPage(
      email: 'ana@empresa.com',
      onResend: (email) async => resent.add(email),
    )));
    await tester.pump();

    expect(find.text('Confirma tu correo electrónico'), findsOneWidget);
    expect(find.text('ana@empresa.com'), findsOneWidget);
    expect(find.textContaining('Podrás solicitar otro enlace'), findsOneWidget);

    // Con cooldown activo el botón no envía.
    await tester.tap(find.text('Reenviar correo'));
    await tester.pump();
    expect(resent, isEmpty);

    await _advancePastCooldown(tester);
    await tester.tap(find.text('Reenviar correo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(resent, ['ana@empresa.com']);
    expect(
      find.text('Te enviamos un nuevo enlace de verificación.'),
      findsOneWidget,
    );

    await _unmount(tester);
  });

  testWidgets('pendiente: error al reenviar queda visible', (tester) async {
    await tester.pumpWidget(_wrap(VerifyEmailPage(
      email: 'ana@empresa.com',
      onResend: (email) async => throw Exception('red'),
    )));
    await tester.pump();

    await _advancePastCooldown(tester);
    await tester.tap(find.text('Reenviar correo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('No se pudo reenviar el correo.'), findsOneWidget);

    await _unmount(tester);
  });
}
