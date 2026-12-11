// Ticket FL-F1-06 — Cliente HTTP (Dio), rutas API e interceptor mock.
// Refs: Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §4, §6;
//       PWA: core/data/api/api-routes.ts, mock-api.interceptor.ts, mock-api.store.ts.
//       En emulador Android la URL local por defecto es http://10.0.2.2:3000/api.

import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;

const String _envApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: ApiConfig.defaultBaseUrl,
);

const bool _envUseMock = bool.fromEnvironment(
  'USE_MOCK',
  defaultValue: ApiConfig.defaultUseMock,
);

const int _envMockLatencyMs = int.fromEnvironment(
  'MOCK_API_LATENCY_MS',
  defaultValue: 0,
);

// ---------------------------------------------------------------------------
// Configuración vía --dart-define
// ---------------------------------------------------------------------------

class ApiConfig {
  const ApiConfig({
    this.baseUrl = defaultBaseUrl,
    this.useMock = defaultUseMock,
    this.mockLatency = Duration.zero,
  });

  const ApiConfig.fromEnvironment()
    : baseUrl = _envApiBaseUrl,
      useMock = _envUseMock,
      mockLatency = const Duration(milliseconds: _envMockLatencyMs);

  static const String defaultBaseUrl = 'http://10.0.2.2:3000/api';
  static const bool defaultUseMock = true;

  final String baseUrl;
  final bool useMock;
  final Duration mockLatency;

  String get normalizedBaseUrl => baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;
}

// ---------------------------------------------------------------------------
// Catálogo de recursos, endpoints de auth y prefijos de código (api-routes.ts)
// ---------------------------------------------------------------------------

abstract final class ApiResources {
  static const String business = 'business';
  static const String branches = 'branches';
  static const String paymentMethods = 'payment-methods';
  static const String employees = 'employees';
  static const String accounts = 'accounts';
  static const String roles = 'roles';
  static const String permissions = 'permissions';
  static const String sessions = 'sessions';
  static const String terminals = 'terminals';
  static const String products = 'products';
  static const String categories = 'categories';
  static const String priceHistory = 'price-history';
  static const String stock = 'stock';
  static const String inventoryMovements = 'inventory-movements';
  static const String transfers = 'transfers';
  static const String stockAlerts = 'stock-alerts';
  static const String sales = 'sales';
  static const String pendingSales = 'pending-sales';
  static const String returns = 'returns';
  static const String cashSessions = 'cash-sessions';
  static const String cashMovements = 'cash-movements';
  static const String incomes = 'incomes';
  static const String expenses = 'expenses';
  static const String financeCategories = 'finance-categories';
  static const String notifications = 'notifications';
  static const String notificationPreferences = 'notification-preferences';
  static const String reportDefinitions = 'report-definitions';
  static const String exports = 'exports';
  static const String audit = 'audit';
  static const String widgets = 'widgets';
  static const String widgetPreferences = 'widget-preferences';
  static const String dashboardIndicators = 'dashboard-indicators';
  static const String dashboardAlerts = 'dashboard-alerts';
  static const String settings = 'settings';

  static const List<String> all = <String>[
    business,
    branches,
    paymentMethods,
    employees,
    accounts,
    roles,
    permissions,
    sessions,
    terminals,
    products,
    categories,
    priceHistory,
    stock,
    inventoryMovements,
    transfers,
    stockAlerts,
    sales,
    pendingSales,
    returns,
    cashSessions,
    cashMovements,
    incomes,
    expenses,
    financeCategories,
    notifications,
    notificationPreferences,
    reportDefinitions,
    exports,
    audit,
    widgets,
    widgetPreferences,
    dashboardIndicators,
    dashboardAlerts,
    settings,
  ];

  static bool isResource(String value) => all.contains(value);
}

abstract final class AuthEndpoints {
  static const String login = '/auth/login';
  static const String loginEmployee = '/auth/login-employee';
  static const String otp = '/auth/otp';
  static const String me = '/auth/me';
  static const String session = '/auth/session';
  static const String logout = '/auth/logout';
  static const String recovery = '/auth/recovery';
  static const String resetPassword = '/auth/reset-password';
  static const String account = '/auth/account';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerification = '/auth/resend-verification';
}

abstract final class ApiCodePrefixes {
  static const Map<String, String> byResource = <String, String>{
    ApiResources.branches: 'SUC',
    ApiResources.employees: 'EMP',
    ApiResources.accounts: 'EMP',
    ApiResources.roles: 'ROL',
    ApiResources.sessions: 'SES',
    ApiResources.terminals: 'TER',
    ApiResources.products: 'PROD',
    ApiResources.categories: 'CAT',
    ApiResources.priceHistory: 'AUD',
    ApiResources.stock: 'STK',
    ApiResources.inventoryMovements: 'MOV',
    ApiResources.transfers: 'TRF',
    ApiResources.stockAlerts: 'NOT',
    ApiResources.sales: 'VTA',
    ApiResources.pendingSales: 'VTA-PEND',
    ApiResources.returns: 'DEV',
    ApiResources.cashSessions: 'CAJ',
    ApiResources.cashMovements: 'MOVC',
    ApiResources.incomes: 'ING',
    ApiResources.expenses: 'GAS',
    ApiResources.financeCategories: 'CATF',
    ApiResources.notifications: 'NOT',
    ApiResources.exports: 'EXP',
    ApiResources.audit: 'AUD',
  };
}

// ---------------------------------------------------------------------------
// Caché local y carga de semilla mock
// ---------------------------------------------------------------------------

typedef MockSeedLoader = Future<Map<String, dynamic>> Function();

Future<Map<String, dynamic>> defaultAssetSeedLoader() async {
  final String raw = await rootBundle.loadString('assets/data/seed.json');
  return (json.decode(raw) as Map).cast<String, dynamic>();
}

/// Contrato mínimo de persistencia para colecciones del store mock.
abstract interface class MockCacheAdapter {
  Future<List<String>> keys();
  Future<List<Map<String, dynamic>>?> getCollection(String key);
  Future<void> setCollection(String key, List<Map<String, dynamic>> items);
  Future<void> clear();
}

class InMemoryMockCache implements MockCacheAdapter {
  final Map<String, List<Map<String, dynamic>>> _store =
      <String, List<Map<String, dynamic>>>{};

  @override
  Future<List<String>> keys() async => _store.keys.toList();

  @override
  Future<List<Map<String, dynamic>>?> getCollection(String key) async {
    final List<Map<String, dynamic>>? items = _store[key];
    return items == null ? null : _cloneList(items);
  }

  @override
  Future<void> setCollection(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    _store[key] = _cloneList(items);
  }

  @override
  Future<void> clear() async => _store.clear();
}

List<Map<String, dynamic>> _cloneList(List<dynamic> source) => source
    .map((dynamic item) => _cloneMap((item as Map).cast<String, dynamic>()))
    .toList();

Map<String, dynamic> _cloneMap(Map<String, dynamic> source) =>
    (json.decode(json.encode(source)) as Map).cast<String, dynamic>();

String? _codeOf(Map<String, dynamic> record) {
  final Object? code = record['code'] ?? record['id'];
  return code is String ? code : null;
}

class MockApiStore {
  MockApiStore({MockSeedLoader? seedLoader, MockCacheAdapter? cache})
    : _seedLoader = seedLoader ?? defaultAssetSeedLoader,
      _cache = cache ?? InMemoryMockCache() {
    ready = _hydrate();
  }

  final MockSeedLoader _seedLoader;
  final MockCacheAdapter _cache;
  final Map<String, List<Map<String, dynamic>>> _collections =
      <String, List<Map<String, dynamic>>>{};

  /// El interceptor espera a este Future antes de responder cualquier petición.
  late Future<void> ready;

  Future<void> _hydrate() async {
    final Map<String, dynamic> seed = await _seedLoader();
    final List<String> existingKeys = await _cache.keys();

    for (final String resource in ApiResources.all) {
      final String cacheKey = 'collection:$resource';
      final List<Map<String, dynamic>>? stored = existingKeys.contains(cacheKey)
          ? await _cache.getCollection(cacheKey)
          : null;
      final List<Map<String, dynamic>> initial =
          stored ?? _cloneList(seed[resource] as List<dynamic>? ?? <dynamic>[]);
      _collections[resource] = initial;
      if (stored == null) {
        await _cache.setCollection(cacheKey, initial);
      }
    }
  }

  List<Map<String, dynamic>> list(String resource) =>
      _cloneList(_collections[resource] ?? <Map<String, dynamic>>[]);

  Map<String, dynamic>? get(String resource, String code) {
    final List<Map<String, dynamic>> items =
        _collections[resource] ?? <Map<String, dynamic>>[];
    for (final Map<String, dynamic> item in items) {
      if (_codeOf(item) == code) {
        return _cloneMap(item);
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> create(
    String resource,
    Map<String, dynamic> item,
  ) async {
    final List<Map<String, dynamic>> items = _collections.putIfAbsent(
      resource,
      () => <Map<String, dynamic>>[],
    );
    final Map<String, dynamic> cloned = _cloneMap(item);
    items.add(cloned);
    await _persist(resource);
    return _cloneMap(cloned);
  }

  Future<Map<String, dynamic>?> update(
    String resource,
    String code,
    Map<String, dynamic> changes,
  ) async {
    final List<Map<String, dynamic>> items =
        _collections[resource] ?? <Map<String, dynamic>>[];
    final int index = items.indexWhere(
      (Map<String, dynamic> item) => _codeOf(item) == code,
    );
    if (index < 0) return null;

    final Map<String, dynamic> updated = <String, dynamic>{
      ...items[index],
      ..._cloneMap(changes),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
    items[index] = updated;
    await _persist(resource);
    return _cloneMap(updated);
  }

  Future<Map<String, dynamic>?> updateFirst(
    String resource,
    Map<String, dynamic> changes,
  ) async {
    final List<Map<String, dynamic>> items =
        _collections[resource] ?? <Map<String, dynamic>>[];
    if (items.isEmpty) return null;

    final Map<String, dynamic> updated = <String, dynamic>{
      ...items.first,
      ..._cloneMap(changes),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
    items[0] = updated;
    await _persist(resource);
    return _cloneMap(updated);
  }

  Future<bool> remove(String resource, String code) async {
    final List<Map<String, dynamic>> items =
        _collections[resource] ?? <Map<String, dynamic>>[];
    final int previousLength = items.length;
    items.removeWhere((Map<String, dynamic> item) => _codeOf(item) == code);
    if (items.length == previousLength) return false;
    await _persist(resource);
    return true;
  }

  Future<void> reset() async {
    await _cache.clear();
    _collections.clear();
    ready = _hydrate();
    await ready;
  }

  Future<void> _persist(String resource) async {
    await _cache.setCollection(
      'collection:$resource',
      _cloneList(_collections[resource] ?? <Map<String, dynamic>>[]),
    );
  }
}

// ---------------------------------------------------------------------------
// Interceptor mock de Dio
// ---------------------------------------------------------------------------

class MockApiInterceptor extends Interceptor {
  MockApiInterceptor({required this.config, required this.store});

  final ApiConfig config;
  final MockApiStore store;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!config.useMock) {
      handler.next(options);
      return;
    }

    final String? relativePath = _extractRelativePath(options);
    if (relativePath == null) {
      handler.next(options);
      return;
    }

    try {
      await store.ready;
      if (config.mockLatency > Duration.zero) {
        await Future<void>.delayed(config.mockLatency);
      }

      final List<String> segments = relativePath
          .split('/')
          .where((String segment) => segment.isNotEmpty)
          .toList();

      if (segments.isEmpty) {
        _reject(handler, options, 404, 'Ruta mock vacía');
        return;
      }

      final String method = options.method.toUpperCase();
      final Map<String, dynamic> body = _bodyAsMap(options.data);

      if (segments.first == 'auth') {
        await _handleAuth(
          segments: segments,
          method: method,
          body: body,
          options: options,
          handler: handler,
        );
        return;
      }

      await _handleResource(
        segments: segments,
        method: method,
        body: body,
        options: options,
        handler: handler,
      );
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: error.toString(),
        ),
      );
    }
  }

  String? _extractRelativePath(RequestOptions options) {
    final String base = config.normalizedBaseUrl;
    final String fullUrl = options.uri.toString().split('?').first;
    if (fullUrl.startsWith(base)) {
      return fullUrl.substring(base.length);
    }
    final String optBase = options.baseUrl.endsWith('/')
        ? options.baseUrl.substring(0, options.baseUrl.length - 1)
        : options.baseUrl;
    if (optBase == base) {
      return options.path.split('?').first;
    }
    return null;
  }

  Map<String, dynamic> _bodyAsMap(Object? data) {
    if (data is Map) {
      return _cloneMap(data.cast<String, dynamic>());
    }
    return <String, dynamic>{};
  }

  Future<void> _handleAuth({
    required List<String> segments,
    required String method,
    required Map<String, dynamic> body,
    required RequestOptions options,
    required RequestInterceptorHandler handler,
  }) async {
    final String endpoint = '/${segments.join('/')}';

    if (method == 'POST' &&
        (endpoint == AuthEndpoints.login ||
            endpoint == AuthEndpoints.loginEmployee ||
            endpoint == AuthEndpoints.otp)) {
      final String identifier =
          (body['identifier'] ?? body['code'] ?? body['email'] ?? '')
              .toString();

      Map<String, dynamic>? employee;
      for (final Map<String, dynamic> item in store.list(
        ApiResources.employees,
      )) {
        if (item['code'] == identifier || item['email'] == identifier) {
          employee = item;
          break;
        }
      }

      if (employee == null) {
        _reject(handler, options, 401, 'Credenciales inválidas');
        return;
      }

      final String employeeCode = employee['code'] as String;
      final String roleCode = (employee['roleCode'] as String?) ?? 'ROL-CAJERO';
      final Map<String, dynamic>? role = store.get(
        ApiResources.roles,
        roleCode,
      );
      final List<String> branchCodes =
          (employee['branchCodes'] as List<dynamic>? ?? <dynamic>[])
              .cast<String>();

      final List<Map<String, dynamic>> sessions = store.list(
        ApiResources.sessions,
      );
      final DateTime now = DateTime.now().toUtc();
      final String sessionId =
          'SES-${(sessions.length + 1).toString().padLeft(3, '0')}';

      final Map<String, dynamic> session = <String, dynamic>{
        'id': sessionId,
        'accountCode': employeeCode,
        'roleCode': roleCode,
        'activeBranchCode': branchCodes.isNotEmpty
            ? branchCodes.first
            : 'SUC-001',
        'startedAt': now.toIso8601String(),
        'expiresAt': now.add(const Duration(minutes: 30)).toIso8601String(),
        'lastActivityAt': now.toIso8601String(),
        'status': 'active',
      };

      // S1: una sola sesión activa por cuenta; las anteriores se revocan.
      for (final Map<String, dynamic> old in sessions) {
        if (old['accountCode'] == employeeCode && old['status'] == 'active') {
          final String? oldId = _codeOf(old);
          if (oldId != null) {
            await store.update(ApiResources.sessions, oldId, <String, dynamic>{
              'status': 'revoked',
              'revokedAt': now.toIso8601String(),
            });
          }
        }
      }

      await store.create(ApiResources.sessions, <String, dynamic>{
        ...session,
        'code': sessionId,
      });

      String? pendingCashCode;
      for (final Map<String, dynamic> cash in store.list(
        ApiResources.cashSessions,
      )) {
        final Object? status = cash['status'];
        if (cash['employeeCode'] == employeeCode &&
            (status == 'huérfana' || status == 'abierta')) {
          pendingCashCode = cash['code'] as String?;
          break;
        }
      }

      _resolve(handler, options, <String, dynamic>{
        'session': session,
        'account': store.get(ApiResources.accounts, employeeCode),
        'employee': employee,
        'role': role,
        'requiresBranchSelection': branchCodes.length >= 2,
        'pendingCashCode': pendingCashCode,
        'businessState': 'operational',
      });
      return;
    }

    if (method == 'GET' && endpoint == AuthEndpoints.me) {
      _resolve(handler, options, _currentLegacyUser());
      return;
    }

    if (method == 'GET' && endpoint == AuthEndpoints.session) {
      _resolve(handler, options, _activeSession());
      return;
    }

    if (method == 'POST' && endpoint == AuthEndpoints.logout) {
      final Map<String, dynamic>? session = _activeSession();
      final String? sessionId = session == null ? null : _codeOf(session);
      if (sessionId != null) {
        await store.update(ApiResources.sessions, sessionId, <String, dynamic>{
          'status': 'closed',
        });
      }
      _resolve(handler, options, null);
      return;
    }

    if (method == 'POST' &&
        (endpoint == AuthEndpoints.recovery ||
            endpoint == AuthEndpoints.resetPassword)) {
      _resolve(handler, options, null);
      return;
    }

    if (method == 'POST' && endpoint == AuthEndpoints.account) {
      final int nextIndex = store.list(ApiResources.accounts).length + 1;
      final Map<String, dynamic> created = await store.create(
        ApiResources.accounts,
        <String, dynamic>{
          'code': 'EMP-${nextIndex.toString().padLeft(3, '0')}',
          'status': 'active',
          'failedAttempts': 0,
          'pinFailedAttempts': 0,
        },
      );
      _resolve(handler, options, created, statusCode: 201);
      return;
    }

    if (method == 'POST' && endpoint == AuthEndpoints.verifyEmail) {
      final String token = (body['token'] ?? '').toString().trim();
      if (token.isEmpty) {
        _reject(handler, options, 400, 'Token de verificación inválido');
        return;
      }
      _resolve(handler, options, null);
      return;
    }

    if (method == 'POST' &&
        endpoint == AuthEndpoints.resendVerification) {
      _resolve(handler, options, null);
      return;
    }

    _reject(handler, options, 404, 'Endpoint mock desconocido: $endpoint');
  }

  Future<void> _handleResource({
    required List<String> segments,
    required String method,
    required Map<String, dynamic> body,
    required RequestOptions options,
    required RequestInterceptorHandler handler,
  }) async {
    final String resource = segments.first;
    if (!ApiResources.isResource(resource)) {
      _reject(handler, options, 404, 'Recurso mock desconocido: $resource');
      return;
    }

    final String? code = segments.length > 1 ? segments[1] : null;

    if (method == 'GET' && code == null) {
      _resolve(handler, options, store.list(resource));
      return;
    }

    if (method == 'GET' && code != null) {
      final Map<String, dynamic>? item = store.get(resource, code);
      if (item == null) {
        _reject(handler, options, 404, '$resource/$code no encontrado');
        return;
      }
      _resolve(handler, options, item);
      return;
    }

    if (method == 'POST') {
      final Map<String, dynamic> payload = <String, dynamic>{...body};
      if (_codeOf(payload) == null) {
        payload['code'] = _nextCodeFor(resource, store.list(resource));
      }
      final Map<String, dynamic> created = await store.create(
        resource,
        payload,
      );
      _resolve(handler, options, created, statusCode: 201);
      return;
    }

    if (method == 'PATCH' || method == 'PUT') {
      final Map<String, dynamic>? updated =
          (resource == ApiResources.settings || code == null)
          ? await store.updateFirst(resource, body)
          : await store.update(resource, code, body);
      if (updated == null) {
        final String target = code == null ? resource : '$resource/$code';
        _reject(handler, options, 404, '$target no encontrado');
        return;
      }
      _resolve(handler, options, updated);
      return;
    }

    if (method == 'DELETE' && code != null) {
      final bool removed = await store.remove(resource, code);
      if (!removed) {
        _reject(handler, options, 404, '$resource/$code no encontrado');
        return;
      }
      _resolve(handler, options, null, statusCode: 204);
      return;
    }

    _reject(
      handler,
      options,
      405,
      'Método $method no soportado para $resource',
    );
  }

  Map<String, dynamic>? _activeSession() {
    for (final Map<String, dynamic> session in store.list(
      ApiResources.sessions,
    )) {
      if (session['status'] == 'active') {
        return session;
      }
    }
    return null;
  }

  Map<String, dynamic>? _currentLegacyUser() {
    final Map<String, dynamic>? session = _activeSession();
    if (session == null) return null;

    final String accountCode = session['accountCode'] as String;
    final Map<String, dynamic>? employee = store.get(
      ApiResources.employees,
      accountCode,
    );
    if (employee == null) return null;

    final Map<String, dynamic>? account = store.get(
      ApiResources.accounts,
      accountCode,
    );
    final Map<String, dynamic>? role = store.get(
      ApiResources.roles,
      session['roleCode'] as String,
    );

    return <String, dynamic>{
      'code': employee['code'],
      'name': employee['fullName'] ?? '',
      'rol': role?['name'] ?? 'Cajero',
      'email': employee['email'],
      'phone': employee['phone'],
      'branches': employee['branchCodes'] ?? <String>[],
      'cuentaBloqueada': account?['status'] == 'blocked',
      'intentosFallidos': (account?['failedAttempts'] as num?)?.toInt() ?? 0,
    };
  }

  String _nextCodeFor(String resource, List<Map<String, dynamic>> existing) {
    final String prefix = ApiCodePrefixes.byResource[resource] ?? 'ITEM';
    int index = existing.length + 1;
    String candidate = '$prefix-${index.toString().padLeft(3, '0')}';
    while (existing.any(
      (Map<String, dynamic> item) => _codeOf(item) == candidate,
    )) {
      index += 1;
      candidate = '$prefix-${index.toString().padLeft(3, '0')}';
    }
    return candidate;
  }

  void _resolve(
    RequestInterceptorHandler handler,
    RequestOptions options,
    Object? data, {
    int statusCode = 200,
  }) {
    handler.resolve(
      Response<dynamic>(
        requestOptions: options,
        statusCode: statusCode,
        data: data,
      ),
    );
  }

  void _reject(
    RequestInterceptorHandler handler,
    RequestOptions options,
    int statusCode,
    String message,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: statusCode,
          statusMessage: message,
          data: <String, dynamic>{'status': statusCode, 'message': message},
        ),
        type: DioExceptionType.badResponse,
        message: message,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cliente HTTP unificado
// ---------------------------------------------------------------------------

class ApiClient {
  ApiClient({
    ApiConfig? config,
    Dio? dio,
    MockSeedLoader? seedLoader,
    MockCacheAdapter? cache,
  }) : config = config ?? const ApiConfig.fromEnvironment(),
       dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: (config ?? const ApiConfig.fromEnvironment())
                   .normalizedBaseUrl,
               headers: const <String, String>{
                 'Content-Type': 'application/json',
                 'Accept': 'application/json',
               },
             ),
           ) {
    if (dio != null && dio.options.baseUrl.isEmpty) {
      dio.options.baseUrl = this.config.normalizedBaseUrl;
    }

    if (this.config.useMock) {
      final MockApiStore store = MockApiStore(
        seedLoader: seedLoader,
        cache: cache,
      );
      mockStore = store;
      this.dio.interceptors.add(
        MockApiInterceptor(config: this.config, store: store),
      );
    } else {
      mockStore = null;
    }
  }

  final ApiConfig config;
  final Dio dio;
  late final MockApiStore? mockStore;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) => dio.get<dynamic>(path, queryParameters: queryParameters);

  Future<Response<dynamic>> post(String path, {Object? data}) =>
      dio.post<dynamic>(path, data: data);

  Future<Response<dynamic>> patch(String path, {Object? data}) =>
      dio.patch<dynamic>(path, data: data);

  Future<Response<dynamic>> put(String path, {Object? data}) =>
      dio.put<dynamic>(path, data: data);

  Future<Response<dynamic>> delete(String path, {Object? data}) =>
      dio.delete<dynamic>(path, data: data);
}
