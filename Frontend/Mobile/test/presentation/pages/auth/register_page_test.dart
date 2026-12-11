// Registro de Propietario — validación, éxito y error sin navegación falsa.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/register_page.dart';

Widget _wrap(RegisterPage page) => MaterialApp(home: page);

Future<void> _fillValid(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '  Ana Martínez  ');
  await tester.enterText(find.byType(TextField).at(1), 'ana@empresa.com');
  await tester.enterText(find.byType(TextField).at(2), 'Segura123');
  await tester.enterText(find.byType(TextField).at(3), 'Segura123');
}

void main() {
  testWidgets('renderiza campos y botón de crear cuenta', (tester) async {
    await tester.pumpWidget(_wrap(const RegisterPage()));
    await tester.pumpAndSettle();

    expect(find.text('Crea tu cuenta'), findsOneWidget);
    expect(find.text('Nombre del administrador'), findsOneWidget);
    expect(find.text('Confirmar contraseña'), findsOneWidget);
    expect(find.text('Crear cuenta'), findsOneWidget);
    expect(find.text('Volver al inicio de sesión'), findsOneWidget);
  });

  testWidgets('validación: vacíos muestran errores y no llaman onRegister',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_wrap(RegisterPage(
      onRegister: (name, email, password) async => calls++,
    )));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(find.text('Ingresa el nombre del administrador.'), findsOneWidget);
    expect(
      find.text('Ingresa un correo electrónico válido.'),
      findsOneWidget,
    );
    expect(find.textContaining('al menos 8 caracteres'), findsOneWidget);
  });

  testWidgets('validación: correo inválido y contraseñas distintas',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(_wrap(RegisterPage(
      onRegister: (name, email, password) async => calls++,
    )));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Ana');
    await tester.enterText(find.byType(TextField).at(1), 'no-es-correo');
    await tester.enterText(find.byType(TextField).at(2), 'Segura123');
    await tester.enterText(find.byType(TextField).at(3), 'Otra1234');
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(
      find.text('Ingresa un correo electrónico válido.'),
      findsOneWidget,
    );
    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
  });

  testWidgets('éxito: llama onRegister con datos recortados', (tester) async {
    String? name;
    String? email;
    String? password;
    await tester.pumpWidget(_wrap(RegisterPage(
      onRegister: (n, e, p) async {
        name = n;
        email = e;
        password = p;
      },
    )));
    await tester.pumpAndSettle();

    await _fillValid(tester);
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(name, 'Ana Martínez');
    expect(email, 'ana@empresa.com');
    expect(password, 'Segura123');
  });

  testWidgets('error del repositorio: visible y sin éxito falso',
      (tester) async {
    await tester.pumpWidget(_wrap(RegisterPage(
      onRegister: (n, e, p) async => throw Exception('duplicado'),
    )));
    await tester.pumpAndSettle();

    await _fillValid(tester);
    await tester.tap(find.text('Crear cuenta'));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo registrar. Inténtalo de nuevo.'),
      findsOneWidget,
    );
    expect(find.text('Crear cuenta'), findsOneWidget);
  });

  testWidgets('volver al inicio de sesión invoca el callback', (tester) async {
    var back = false;
    await tester.pumpWidget(_wrap(RegisterPage(
      onBackToLogin: () => back = true,
    )));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Volver al inicio de sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volver al inicio de sesión'));
    await tester.pumpAndSettle();

    expect(back, isTrue);
  });
}
