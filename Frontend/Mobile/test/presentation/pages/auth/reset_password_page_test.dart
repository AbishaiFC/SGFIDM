// Restablecimiento de contraseña — token, validaciones y estados.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/reset_password_page.dart';

Widget _wrap(ResetPasswordPage page) => MaterialApp(home: page);

void main() {
  testWidgets('sin token: estado de enlace inválido', (tester) async {
    var requested = false;
    await tester.pumpWidget(_wrap(ResetPasswordPage(
      onRequestNewLink: () => requested = true,
    )));
    await tester.pumpAndSettle();

    expect(find.text('Enlace inválido'), findsOneWidget);
    expect(
      find.text('El enlace es incorrecto o ya se usó. Solicita uno nuevo.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Solicitar un nuevo enlace'));
    await tester.pumpAndSettle();
    expect(requested, isTrue);
  });

  testWidgets('validación: contraseñas distintas no llaman onReset',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_wrap(ResetPasswordPage(
      token: 'tok-123',
      onReset: (token, password) async => calls++,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Segura123');
    await tester.enterText(find.byType(TextField).at(1), 'Otra1234');
    await tester.tap(find.text('Guardar nueva contraseña'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
  });

  testWidgets('validación: fortaleza mínima (8+, mayúscula, número)',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_wrap(ResetPasswordPage(
      token: 'tok-123',
      onReset: (token, password) async => calls++,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'segura');
    await tester.enterText(find.byType(TextField).at(1), 'segura');
    await tester.tap(find.text('Guardar nueva contraseña'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(find.textContaining('al menos 8 caracteres'), findsOneWidget);
  });

  testWidgets('éxito: envía token y contraseña y muestra confirmación',
      (tester) async {
    String? token;
    String? password;
    var back = false;
    await tester.pumpWidget(_wrap(ResetPasswordPage(
      token: 'tok-123',
      onReset: (t, p) async {
        token = t;
        password = p;
      },
      onBackToLogin: () => back = true,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'NuevaSegura1');
    await tester.enterText(find.byType(TextField).at(1), 'NuevaSegura1');
    await tester.tap(find.text('Guardar nueva contraseña'));
    await tester.pumpAndSettle();

    expect(token, 'tok-123');
    expect(password, 'NuevaSegura1');
    expect(find.text('Contraseña actualizada'), findsOneWidget);

    await tester.tap(find.text('Ir a iniciar sesión'));
    await tester.pumpAndSettle();
    expect(back, isTrue);
  });

  testWidgets('error del repositorio: visible y sin estado de éxito',
      (tester) async {
    await tester.pumpWidget(_wrap(ResetPasswordPage(
      token: 'tok-123',
      onReset: (t, p) async => throw Exception('token expirado'),
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'NuevaSegura1');
    await tester.enterText(find.byType(TextField).at(1), 'NuevaSegura1');
    await tester.tap(find.text('Guardar nueva contraseña'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No se pudo actualizar la contraseña'),
      findsOneWidget,
    );
    expect(find.text('Contraseña actualizada'), findsNothing);
  });
}
