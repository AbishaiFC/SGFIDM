// Ticket FL-F1-06 — Cliente HTTP (Dio), rutas API e interceptor mock.
// Dispositivo base: Android (URL emulador por defecto http://10.0.2.2:3000/api).

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    final String body = json.encode(<String, dynamic>{
      'source': 'real-backend',
      'path': options.path,
    });
    return ResponseBody.fromString(
      body,
      200,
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

  test('ApiConfig usa URL de emulador Android y USE_MOCK=true por defecto', () {
    const ApiConfig config = ApiConfig.fromEnvironment();
    expect(config.baseUrl, 'http://10.0.2.2:3000/api');
    expect(config.useMock, isTrue);

    final ApiClient client = ApiClient(config: config);
    expect(client.dio.options.baseUrl, 'http://10.0.2.2:3000/api');
    expect(client.mockStore, isNotNull);
  });

  test(
    'Cambiar API_BASE_URL y USE_MOCK=false conmuta al backend real',
    () async {
      final _StubHttpClientAdapter adapter = _StubHttpClientAdapter();
      final Dio realDio = Dio(
        BaseOptions(baseUrl: 'https://api.sgfidm.example/v1'),
      )..httpClientAdapter = adapter;

      final ApiClient client = ApiClient(
        config: const ApiConfig(
          baseUrl: 'https://api.sgfidm.example/v1/',
          useMock: false,
        ),
        dio: realDio,
      );

      expect(client.mockStore, isNull);
      expect(client.dio.interceptors.whereType<MockApiInterceptor>(), isEmpty);

      final Response<dynamic> response = await client.get('/products');
      expect(response.statusCode, 200);
      expect(
        adapter.lastRequest?.uri.toString(),
        'https://api.sgfidm.example/v1/products',
      );
      expect((response.data as Map<String, dynamic>)['source'], 'real-backend');
    },
  );

  test(
    'Espera hidratación de caché sin responder vacío en el primer request',
    () async {
      final Completer<Map<String, dynamic>> completer =
          Completer<Map<String, dynamic>>();

      final ApiClient client = ApiClient(seedLoader: () => completer.future);

      final Future<Response<dynamic>> firstRequest = client.get('/products');

      // Simula lectura asíncrona de disco/caché antes de completar hidratación.
      await Future<void>.delayed(const Duration(milliseconds: 25));
      completer.complete(<String, dynamic>{
        'products': <Map<String, dynamic>>[
          <String, dynamic>{'code': 'PROD-900', 'name': 'Producto hidratado'},
        ],
      });

      final Response<dynamic> response = await firstRequest;
      expect(response.statusCode, 200);
      final List<dynamic> items = response.data as List<dynamic>;
      expect(items, hasLength(1));
      expect((items.first as Map<String, dynamic>)['code'], 'PROD-900');
    },
  );

  test(
    'Responde todos los recursos canónicos desde assets/data/seed.json',
    () async {
      final ApiClient client = ApiClient();

      for (final String resource in ApiResources.all) {
        final Response<dynamic> response = await client.get('/$resource');
        expect(response.statusCode, 200, reason: 'Falló GET /$resource');
        expect(response.data, isA<List<dynamic>>());
      }

      final Response<dynamic> products = await client.get('/products');
      expect((products.data as List<dynamic>), isNotEmpty);

      final Response<dynamic> single = await client.get('/products/PROD-018');
      expect(single.statusCode, 200);
      expect((single.data as Map<String, dynamic>)['name'], 'Café de altura');
    },
  );

  test(
    'Soporta GET, POST, PATCH y DELETE con persistencia en caché mock',
    () async {
      final InMemoryMockCache cache = InMemoryMockCache();
      final ApiClient client = ApiClient(cache: cache);

      // POST genera código automáticamente con prefijo PROD
      final Response<dynamic> created = await client.post(
        '/products',
        data: <String, dynamic>{'name': 'Espresso doble', 'salePrice': 55},
      );
      expect(created.statusCode, 201);
      final Map<String, dynamic> createdMap =
          created.data as Map<String, dynamic>;
      final String code = createdMap['code'] as String;
      expect(code, startsWith('PROD-'));

      // GET por código
      final Response<dynamic> fetched = await client.get('/products/$code');
      expect(fetched.statusCode, 200);
      expect((fetched.data as Map<String, dynamic>)['name'], 'Espresso doble');

      // PATCH actualiza y persiste en caché
      final Response<dynamic> patched = await client.patch(
        '/products/$code',
        data: <String, dynamic>{'salePrice': 60},
      );
      expect(patched.statusCode, 200);
      expect((patched.data as Map<String, dynamic>)['salePrice'], 60);

      final List<Map<String, dynamic>>? cachedProducts = await cache
          .getCollection('collection:products');
      expect(
        cachedProducts?.any(
          (Map<String, dynamic> p) => p['code'] == code && p['salePrice'] == 60,
        ),
        isTrue,
      );

      // PATCH a singleton settings (sin campo code)
      final Response<dynamic> updatedSettings = await client.patch(
        '/settings',
        data: <String, dynamic>{
          'receipt': <String, dynamic>{
            'format': 'thermal-58',
            'issuerName': 'Mi negocio',
            'nonFiscalLegend': 'No válido como factura',
            'legendEnabled': true,
          },
        },
      );
      expect(updatedSettings.statusCode, 200);
      final Map<String, dynamic> settingsMap =
          updatedSettings.data as Map<String, dynamic>;
      expect(
        (settingsMap['receipt'] as Map<String, dynamic>)['format'],
        'thermal-58',
      );
      expect(settingsMap['updatedAt'], isNot('2026-12-07T09:00:00.000Z'));

      // DELETE elimina y posterior GET devuelve 404
      final Response<dynamic> deleted = await client.delete('/products/$code');
      expect(deleted.statusCode, 204);

      await expectLater(
        client.get('/products/$code'),
        throwsA(
          isA<DioException>().having(
            (DioException e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    },
  );

  test(
    'Soporta flujo /auth/* (login, sesión única S1, me, logout) y 404',
    () async {
      final ApiClient client = ApiClient();

      // Login inválido -> 401
      await expectLater(
        client.post(
          AuthEndpoints.login,
          data: <String, dynamic>{'identifier': 'EMP-999'},
        ),
        throwsA(
          isA<DioException>().having(
            (DioException e) => e.response?.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      // Login válido -> crea sesión y revoca la anterior
      final Response<dynamic> loginRes = await client.post(
        AuthEndpoints.login,
        data: <String, dynamic>{'identifier': 'EMP-003'},
      );
      expect(loginRes.statusCode, 200);
      final Map<String, dynamic> loginBody =
          loginRes.data as Map<String, dynamic>;
      expect(loginBody['requiresBranchSelection'], isTrue);
      expect(
        (loginBody['employee'] as Map<String, dynamic>)['code'],
        'EMP-003',
      );

      final Response<dynamic> meRes = await client.get(AuthEndpoints.me);
      expect(meRes.statusCode, 200);
      expect((meRes.data as Map<String, dynamic>)['code'], 'EMP-003');

      final Response<dynamic> logoutRes = await client.post(
        AuthEndpoints.logout,
      );
      expect(logoutRes.statusCode, 200);

      final Response<dynamic> activeAfterLogout = await client.get(
        AuthEndpoints.session,
      );
      expect(activeAfterLogout.data, isNull);

      await expectLater(
        client.get('/recurso-inexistente'),
        throwsA(
          isA<DioException>().having(
            (DioException e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    },
  );
}
