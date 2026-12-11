// Ticket FL-F1-07 — Repositorio de autenticación.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.1-2.9;
//       PWA: core/data/repositories/auth.api.repository.ts.

import 'package:dio/dio.dart';

import '../../domain/entities/identity.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum AuthErrorCode {
  invalidCredentials,
  invalidEmployeeCode,
  accountBlocked,
  sessionRevoked,
  network,
  server,
  unknown,
}

class AuthException implements Exception {
  const AuthException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final AuthErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'AuthException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// Usuario autenticado (/auth/me)
// ---------------------------------------------------------------------------

class AuthUser {
  const AuthUser({
    required this.code,
    required this.name,
    required this.rol,
    this.email,
    this.phone,
    required this.branches,
    required this.cuentaBloqueada,
    required this.intentosFallidos,
  });

  final EmployeeCode code;
  final String name;
  final String rol;
  final String? email;
  final String? phone;
  final List<String> branches;
  final bool cuentaBloqueada;
  final int intentosFallidos;

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
    code: json['code'] as String,
    name: (json['name'] as String?) ?? '',
    rol: (json['rol'] as String?) ?? 'Cajero',
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    branches: (json['branches'] as List<dynamic>? ?? <dynamic>[])
        .cast<String>(),
    cuentaBloqueada: (json['cuentaBloqueada'] as bool?) ?? false,
    intentosFallidos: (json['intentosFallidos'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'name': name,
    'rol': rol,
    'email': email,
    'phone': phone,
    'branches': branches,
    'cuentaBloqueada': cuentaBloqueada,
    'intentosFallidos': intentosFallidos,
  };
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class AuthRepository {
  Future<LoginResult> login({required String email, required String password});

  /// §2.2: acceso de empleado siempre mediante código `EMP-XXX`, nunca correo.
  Future<LoginResult> loginEmployee({
    required String code,
    required String password,
  });

  Future<LoginResult> verifyOtp({required String code, required String otp});

  Future<Account> createAccount({
    required String name,
    required String email,
    required String password,
  });

  /// Confirma el correo con el token del enlace enviado a la bandeja.
  Future<void> verifyEmail({required String token});

  /// Reenvía el correo de verificación a [email].
  Future<void> resendVerification(String email);

  Future<void> recoveryAccount(String email);

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> logout();

  Future<AuthUser?> getCurrentUser();

  Future<Session?> getCurrentSession();

  Future<bool> isAuthenticated();
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository({required ApiClient apiClient}) : _api = apiClient;

  static final RegExp _employeeCodePattern = RegExp(r'^EMP-[A-Za-z0-9_-]+$');

  final ApiClient _api;

  @override
  Future<LoginResult> login({
    required String email,
    required String password,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.post(
      AuthEndpoints.login,
      data: <String, dynamic>{'identifier': email.trim(), 'password': password},
    );
    return _parseLoginResult(response.data);
  });

  @override
  Future<LoginResult> loginEmployee({
    required String code,
    required String password,
  }) => _guard(() async {
    final String normalizedCode = _requireEmployeeCode(code);
    final Response<dynamic> response = await _api.post(
      AuthEndpoints.loginEmployee,
      data: <String, dynamic>{
        'identifier': normalizedCode,
        'password': password,
      },
    );
    return _parseLoginResult(response.data);
  });

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      _guard(() async {
        final String normalizedCode = _requireEmployeeCode(code);
        final Response<dynamic> response = await _api.post(
          AuthEndpoints.otp,
          data: <String, dynamic>{'code': normalizedCode, 'otp': otp.trim()},
        );
        return _parseLoginResult(response.data);
      });

  @override
  Future<Account> createAccount({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final Response<dynamic> response = await _api.post(
      AuthEndpoints.account,
      data: <String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    return Account.fromJson(_asMap(response.data));
  });

  @override
  Future<void> verifyEmail({required String token}) => _guard(() async {
    await _api.post(
      AuthEndpoints.verifyEmail,
      data: <String, dynamic>{'token': token.trim()},
    );
  });

  @override
  Future<void> resendVerification(String email) => _guard(() async {
    await _api.post(
      AuthEndpoints.resendVerification,
      data: <String, dynamic>{'email': email.trim()},
    );
  });

  @override
  Future<void> recoveryAccount(String email) => _guard(() async {
    await _api.post(
      AuthEndpoints.recovery,
      data: <String, dynamic>{'email': email.trim()},
    );
  });

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) => _guard(() async {
    await _api.post(
      AuthEndpoints.resetPassword,
      data: <String, dynamic>{
        'token': token.trim(),
        'newPassword': newPassword,
      },
    );
  });

  @override
  Future<void> logout() => _guard(() async {
    await _api.post(AuthEndpoints.logout, data: const <String, dynamic>{});
  });

  @override
  Future<AuthUser?> getCurrentUser() => _guard(() async {
    final Response<dynamic> response = await _api.get(AuthEndpoints.me);
    if (response.data == null) return null;
    return AuthUser.fromJson(_asMap(response.data));
  });

  @override
  Future<Session?> getCurrentSession() => _guard(() async {
    final Response<dynamic> response = await _api.get(AuthEndpoints.session);
    if (response.data == null) return null;
    return Session.fromJson(_asMap(response.data));
  });

  @override
  Future<bool> isAuthenticated() async {
    final Session? session = await getCurrentSession();
    return session != null && session.isActive;
  }

  String _requireEmployeeCode(String code) {
    final String trimmed = code.trim();
    if (!_employeeCodePattern.hasMatch(trimmed)) {
      throw const AuthException(
        code: AuthErrorCode.invalidEmployeeCode,
        message: 'El acceso de empleado requiere un código EMP-XXX válido.',
      );
    }
    return trimmed;
  }

  LoginResult _parseLoginResult(Object? data) {
    final LoginResult result = LoginResult.fromJson(_asMap(data));
    if (result.account.isBlocked) {
      throw const AuthException(
        code: AuthErrorCode.accountBlocked,
        message: 'Cuenta bloqueada. Solicita desbloqueo administrativo.',
      );
    }
    return result;
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) {
      return data.cast<String, dynamic>();
    }
    throw const AuthException(
      code: AuthErrorCode.server,
      message: 'Respuesta de autenticación inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw AuthException(
        code: AuthErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  AuthException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final String message =
        _extractMessage(error.response?.data) ??
        error.message ??
        'Error de autenticación';

    if (status == 401) {
      return AuthException(
        code: AuthErrorCode.invalidCredentials,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status == 423) {
      return AuthException(
        code: AuthErrorCode.accountBlocked,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status == 403) {
      return AuthException(
        code: AuthErrorCode.sessionRevoked,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return AuthException(
        code: AuthErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return AuthException(
        code: AuthErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return AuthException(
      code: AuthErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }

  String? _extractMessage(Object? data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}
