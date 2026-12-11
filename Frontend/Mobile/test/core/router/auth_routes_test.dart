// Flujos de autenticación a través del router real (sin _AuthFallback).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recover_account_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recovery_sent_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/register_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/reset_password_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/verify_email_page.dart';
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';

class _FakeAuth extends HttpAuthRepository {
  _FakeAuth() : super(apiClient: ApiClient());

  bool failCreate = false;
  String? createdName;
  String? createdEmail;
  String? createdPassword;
  final List<String> recoveryCalls = <String>[];
  String? resetToken;
  String? resetPasswordValue;
  String? verifiedToken;
  String? resentEmail;

  @override
  Future<Account> createAccount({
    required String name,
    required String email,
    required String password,
  }) async {
    if (failCreate) throw Exception('correo duplicado');
    createdName = name;
    createdEmail = email;
    createdPassword = password;
    return const Account(
      code: 'EMP-010',
      status: AccountStatus.active,
      failedAttempts: 0,
      pinFailedAttempts: 0,
    );
  }

  @override
  Future<void> recoveryAccount(String email) async {
    recoveryCalls.add(email);
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    resetToken = token;
    resetPasswordValue = newPassword;
  }

  @override
  Future<void> verifyEmail({required String token}) async {
    verifiedToken = token;
  }

  @override
  Future<void> resendVerification(String email) async {
    resentEmail = email;
  }
}

Widget _host(GoRouter router, _FakeAuth auth) => ProviderScope(
      overrides: [
        shellAuthProvider.overrideWithValue(auth),
        shellContextProvider.overrideWith(
          (ref) => Future.value(
            const ShellContext(
              nameNegocio: '',
              nameUser: '',
              rol: 'Administrador',
              mode: 'solo',
              unreadCount: 0,
            ),
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  group('rutas de autenticación del MVP', () {
    testWidgets('ninguna muestra el placeholder por nombre de ruta',
        (tester) async {
      const expected = <String, Type>{
        '/auth/admin/register': RegisterPage,
        '/auth/admin/verify-email': VerifyEmailPage,
        '/auth/admin/recover-account': RecoverAccountPage,
        '/auth/admin/recovery-sent': RecoverySentPage,
        '/auth/admin/reset-password': ResetPasswordPage,
      };

      for (final entry in expected.entries) {
        await tester.pumpWidget(_host(
          createAppRouter(initialLocation: entry.key),
          _FakeAuth(),
        ));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(entry.value), findsOneWidget,
            reason: '${entry.key} debe mostrar su vista real');
        expect(find.text(entry.key.split('/').last), findsNothing,
            reason: '${entry.key} no debe ser solo el nombre de la ruta');

        await _unmount(tester);
      }
    });

    testWidgets('registro exitoso crea la cuenta y navega a verificar correo',
        (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_host(createAppRouter(), auth));
      await tester.pumpAndSettle();
      expect(find.byType(LoginPage), findsOneWidget);

      await tester.tap(find.text('Registrarse'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterPage), findsOneWidget);

      await tester.enterText(find.byType(TextField).at(0), 'Ana Martínez');
      await tester.enterText(
          find.byType(TextField).at(1), 'ana@empresa.com');
      await tester.enterText(find.byType(TextField).at(2), 'Segura123');
      await tester.enterText(find.byType(TextField).at(3), 'Segura123');
      await tester.ensureVisible(find.text('Crear cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crear cuenta'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(auth.createdEmail, 'ana@empresa.com');
      expect(find.byType(VerifyEmailPage), findsOneWidget);
      final EditableText emailField = tester.widget<EditableText>(
        find.descendant(
          of: find.byType(VerifyEmailPage),
          matching: find.byType(EditableText),
        ),
      );
      expect(emailField.controller.text, 'ana@empresa.com');

      await _unmount(tester);
    });

    testWidgets('registro con error no navega y muestra el error',
        (tester) async {
      final auth = _FakeAuth()..failCreate = true;
      await tester.pumpWidget(_host(
        createAppRouter(initialLocation: '/auth/admin/register'),
        auth,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Ana Martínez');
      await tester.enterText(
          find.byType(TextField).at(1), 'ana@empresa.com');
      await tester.enterText(find.byType(TextField).at(2), 'Segura123');
      await tester.enterText(find.byType(TextField).at(3), 'Segura123');
      await tester.ensureVisible(find.text('Crear cuenta'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.byType(RegisterPage), findsOneWidget);
      expect(
        find.text('No se pudo registrar. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      expect(find.byType(VerifyEmailPage), findsNothing);
    });

    testWidgets('recuperación envía el correo y navega a instrucciones enviadas',
        (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_host(createAppRouter(), auth));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Recuperar contraseña'));
      await tester.pumpAndSettle();
      expect(find.byType(RecoverAccountPage), findsOneWidget);

      await tester.enterText(
          find.byType(TextField).first, 'ana@empresa.com');
      await tester.tap(find.text('Enviar instrucciones'));
      await tester.pumpAndSettle();

      expect(auth.recoveryCalls, ['ana@empresa.com']);
      expect(find.byType(RecoverySentPage), findsOneWidget);
      expect(find.text('a•••••@empresa.com'), findsOneWidget);

      // Reenvío real desde la confirmación.
      await tester.tap(find.text('Enviar de nuevo'));
      await tester.pumpAndSettle();
      expect(auth.recoveryCalls, hasLength(2));
    });

    testWidgets('restablecer por enlace usa el token de la URL', (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_host(
        createAppRouter(
          initialLocation: '/auth/admin/reset-password?token=tok-enlace',
        ),
        auth,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'NuevaSegura1');
      await tester.enterText(find.byType(TextField).at(1), 'NuevaSegura1');
      await tester.ensureVisible(find.text('Guardar nueva contraseña'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guardar nueva contraseña'));
      await tester.pumpAndSettle();

      expect(auth.resetToken, 'tok-enlace');
      expect(auth.resetPasswordValue, 'NuevaSegura1');
      expect(find.text('Contraseña actualizada'), findsOneWidget);
    });

    testWidgets('verificar por enlace confirma el token de la URL',
        (tester) async {
      final auth = _FakeAuth();
      await tester.pumpWidget(_host(
        createAppRouter(
          initialLocation: '/auth/admin/verify-email?token=tok-correo',
        ),
        auth,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(auth.verifiedToken, 'tok-correo');
      expect(find.text('Correo verificado'), findsOneWidget);

      await _unmount(tester);
    });
  });
}
