// Ticket FL-F1-07 — Repositorio de autenticación.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.1-2.9.

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';

class _ErrorHttpAdapter implements HttpClientAdapter {
  _ErrorHttpAdapter({
    this.statusCode,
    this.message,
    this.connectionError = false,
  });

  final int? statusCode;
  final String? message;
  final bool connectionError;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (connectionError) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Sin conexión',
      );
    }
    return ResponseBody.fromString(
      json.encode(<String, dynamic>{
        'status': statusCode,
        'message': message ?? 'Error HTTP',
      }),
      statusCode ?? 500,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'HttpAuthRepository implementa el contrato abstracto AuthRepository',
    () {
      final AuthRepository repo = HttpAuthRepository(apiClient: ApiClient());
      expect(repo, isA<AuthRepository>());
    },
  );

  test('Login de propietario, empleado EMP-XXX, OTP, currentUser, currentSession y logout', () async {
    final ApiClient api = ApiClient();
    final AuthRepository repo = HttpAuthRepository(apiClient: api);

    // Login de propietario con correo
    final LoginResult adminLogin = await repo.login(
      email: 'ana@minegocio.mx',
      password: 'Password1!',
    );
    expect(adminLogin.employee.code, 'EMP-003');
    expect(adminLogin.role.kind, RoleKind.owner);
    expect(adminLogin.requiresBranchSelection, isTrue);
    expect(await repo.isAuthenticated(), isTrue);

    final AuthUser? currentUser = await repo.getCurrentUser();
    expect(currentUser?.code, 'EMP-003');
    expect(currentUser?.rol, 'Propietario');

    final Session? activeSession = await repo.getCurrentSession();
    expect(activeSession?.accountCode, 'EMP-003');
    expect(activeSession?.isActive, isTrue);

    await repo.logout();
    expect(await repo.getCurrentSession(), isNull);

    // Login de empleado con código EMP-XXX y detección de caja huérfana
    final LoginResult employeeLogin = await repo.loginEmployee(
      code: 'EMP-004',
      password: 'Password1!',
    );
    expect(employeeLogin.employee.code, 'EMP-004');
    expect(employeeLogin.role.code, 'ROL-CAJERO');
    expect(employeeLogin.pendingCashCode, 'CAJ-002');

    // OTP con EMP-XXX (revoca la sesión anterior de EMP-004)
    final LoginResult otpLogin = await repo.verifyOtp(
      code: 'EMP-004',
      otp: '123456',
    );
    expect(otpLogin.session.accountCode, 'EMP-004');
    expect(otpLogin.session.isActive, isTrue);

    // Logout cierra la sesión vigente
    await repo.logout();
    expect(await repo.getCurrentSession(), isNull);
    expect(await repo.getCurrentUser(), isNull);
    expect(await repo.isAuthenticated(), isFalse);
  });

  test(
    'loginEmployee y verifyOtp rechazan correos o códigos distintos de EMP-XXX',
    () async {
      final AuthRepository repo = HttpAuthRepository(apiClient: ApiClient());

      await expectLater(
        repo.loginEmployee(code: 'carlos@minegocio.mx', password: 'Password1!'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.invalidEmployeeCode,
          ),
        ),
      );

      await expectLater(
        repo.verifyOtp(code: '  ', otp: '123456'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.invalidEmployeeCode,
          ),
        ),
      );
    },
  );

  test('Soporta createAccount, recoveryAccount y resetPassword', () async {
    final AuthRepository repo = HttpAuthRepository(apiClient: ApiClient());

    final Account created = await repo.createAccount(
      name: 'Nuevo Empleado',
      email: 'nuevo@minegocio.mx',
      password: 'Password1!',
    );
    expect(created.code, startsWith('EMP-'));
    expect(created.status, AccountStatus.active);

    await repo.recoveryAccount('ana@minegocio.mx');
    await repo.resetPassword(token: 'tok-123', newPassword: 'Password2!');
  });

  test(
    'Mapea errores HTTP y cuentas bloqueadas a AuthException tipado',
    () async {
      final ApiClient mockApi = ApiClient();
      final AuthRepository mockRepo = HttpAuthRepository(apiClient: mockApi);

      // 401 credenciales inválidas
      await expectLater(
        mockRepo.login(email: 'noexiste@minegocio.mx', password: 'x'),
        throwsA(
          isA<AuthException>()
              .having(
                (AuthException e) => e.code,
                'code',
                AuthErrorCode.invalidCredentials,
              )
              .having((AuthException e) => e.statusCode, 'statusCode', 401),
        ),
      );

      // C4: cuenta bloqueada no permite acceso
      await mockApi.patch(
        '/accounts/EMP-004',
        data: <String, dynamic>{'status': 'blocked', 'failedAttempts': 5},
      );
      await expectLater(
        mockRepo.loginEmployee(code: 'EMP-004', password: 'Password1!'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.accountBlocked,
          ),
        ),
      );

      // 403 -> sessionRevoked
      final AuthRepository revokedRepo = HttpAuthRepository(
        apiClient: ApiClient(
          config: const ApiConfig(
            baseUrl: 'https://api.sgfidm.test/api',
            useMock: false,
          ),
          dio: Dio(BaseOptions(baseUrl: 'https://api.sgfidm.test/api'))
            ..httpClientAdapter = _ErrorHttpAdapter(
              statusCode: 403,
              message: 'Sesión revocada',
            ),
        ),
      );
      await expectLater(
        revokedRepo.getCurrentSession(),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.sessionRevoked,
          ),
        ),
      );

      // 500 -> server
      final AuthRepository serverRepo = HttpAuthRepository(
        apiClient: ApiClient(
          config: const ApiConfig(
            baseUrl: 'https://api.sgfidm.test/api',
            useMock: false,
          ),
          dio: Dio(BaseOptions(baseUrl: 'https://api.sgfidm.test/api'))
            ..httpClientAdapter = _ErrorHttpAdapter(
              statusCode: 500,
              message: 'Falla interna',
            ),
        ),
      );
      await expectLater(
        serverRepo.login(email: 'ana@minegocio.mx', password: 'Password1!'),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.server,
          ),
        ),
      );

      // connectionError -> network
      final AuthRepository offlineRepo = HttpAuthRepository(
        apiClient: ApiClient(
          config: const ApiConfig(
            baseUrl: 'https://api.sgfidm.test/api',
            useMock: false,
          ),
          dio: Dio(BaseOptions(baseUrl: 'https://api.sgfidm.test/api'))
            ..httpClientAdapter = _ErrorHttpAdapter(connectionError: true),
        ),
      );
      await expectLater(
        offlineRepo.getCurrentUser(),
        throwsA(
          isA<AuthException>().having(
            (AuthException e) => e.code,
            'code',
            AuthErrorCode.network,
          ),
        ),
      );
    },
  );
}
