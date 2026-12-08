// Ticket FL-F1-13 — Repositorio del dashboard.
// Refs: Docs/01-Specs/Specs_v2.3.md §3.5-3.9;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';

// ---------------------------------------------------------------------------
// Semilla mínima
// ---------------------------------------------------------------------------

const String _ts = '2026-12-09T10:00:00.000Z';

/// Catálogo de widgets completo (reducido a los esenciales para tests).
List<Map<String, dynamic>> _widgetCatalog() => <Map<String, dynamic>>[
  <String, dynamic>{
    'key': 'cash-status',
    'label': 'Estado de Caja Activa',
    'kind': 'critical',
    'presets': <String>['independiente', 'con-sucursales', 'con-empleados'],
  },
  <String, dynamic>{
    'key': 'requires-attention',
    'label': 'Requiere tu Atención',
    'kind': 'critical',
    'presets': <String>['independiente', 'con-sucursales', 'con-empleados'],
  },
  <String, dynamic>{
    'key': 'sales-today',
    'label': 'Ventas del Día',
    'kind': 'optional',
    'presets': <String>['independiente'],
  },
  <String, dynamic>{
    'key': 'branch-comparison',
    'label': 'Comparativa entre Sucursales',
    'kind': 'optional',
    'presets': <String>['con-sucursales'],
  },
  <String, dynamic>{
    'key': 'quick-actions',
    'label': 'Acceso Rápido a Operaciones',
    'kind': 'optional',
    'presets': <String>['independiente', 'con-sucursales', 'con-empleados'],
  },
];

Map<String, dynamic> _buildSeed({
  List<Map<String, dynamic>>? indicators,
  List<Map<String, dynamic>>? alerts,
  List<Map<String, dynamic>>? widgets,
  List<Map<String, dynamic>>? widgetPreferences,
}) => <String, dynamic>{
  'dashboard-indicators':
      indicators ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'eyebrow': 'VENTAS DEL DÍA',
          'value': r'$6,240',
          'delta': '+12% vs ayer',
          'range': 'hoy',
        },
        <String, dynamic>{
          'eyebrow': 'TRANSACCIONES',
          'value': '18',
          'delta': '+3 vs ayer',
          'range': 'hoy',
        },
        <String, dynamic>{
          'eyebrow': 'VENTAS SEMANA',
          'value': r'$42,000',
          'delta': '',
          'range': 'semana',
        },
      ],
  'dashboard-alerts':
      alerts ??
      <Map<String, dynamic>>[
        <String, dynamic>{
          'title': 'Productos con bajo stock',
          'detail': '3 productos por debajo del mínimo',
          'route': '/inventory/alerts',
          'action': 'Ir a Inventario',
          'priority': 'alta',
        },
        <String, dynamic>{
          'title': 'Caja pendiente de cierre',
          'detail': 'La Caja de ayer sigue abierta',
          'route': '/cash',
          'action': 'Ir a Caja',
          'priority': 'media',
        },
      ],
  'widgets': widgets ?? _widgetCatalog(),
  'widget-preferences': widgetPreferences != null
      ? widgetPreferences
      : <Map<String, dynamic>>[
          <String, dynamic>{
            'code': 'EMP-001', // mock store lookup key
            'accountCode': 'EMP-001',
            'order': <String>[
              'cash-status',
              'requires-attention',
              'sales-today',
            ],
            'hidden': <String>[],
            'deleted': <String>[],
            'updatedAt': _ts,
          },
        ],
};

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HttpDashboardRepository — contrato', () {
    test('implementa DashboardRepository', () {
      final DashboardRepository repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
      expect(repo, isA<DashboardRepository>());
    });
  });

  // -------------------------------------------------------------------------
  // Indicadores — rango Hoy por defecto (RF6)
  // -------------------------------------------------------------------------

  group('Indicadores', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('getIndicators() usa rango Hoy por defecto (RF6)', () async {
      final List<DashboardIndicator> indicators = await repo.getIndicators();
      expect(
        indicators.every((DashboardIndicator i) => i.range == DateRangeKey.hoy),
        isTrue,
      );
      expect(indicators, hasLength(2));
    });

    test(
      'getIndicators(range: semana) devuelve indicadores de semana',
      () async {
        final List<DashboardIndicator> indicators = await repo.getIndicators(
          range: DateRangeKey.semana,
        );
        expect(indicators, hasLength(1));
        expect(indicators.first.range, DateRangeKey.semana);
        expect(indicators.first.eyebrow, 'VENTAS SEMANA');
      },
    );

    test(
      'getIndicators(range: mes) devuelve lista vacía si no hay datos',
      () async {
        final List<DashboardIndicator> indicators = await repo.getIndicators(
          range: DateRangeKey.mes,
        );
        expect(indicators, isEmpty);
      },
    );
  });

  // -------------------------------------------------------------------------
  // Alertas
  // -------------------------------------------------------------------------

  group('Alertas', () {
    test('getAlerts devuelve todas las alertas de la semilla', () async {
      final DashboardRepository repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );

      final List<DashboardAlert> alerts = await repo.getAlerts();
      expect(alerts, hasLength(2));
      expect(
        alerts.any(
          (DashboardAlert a) => a.priority == NotificationPriority.alta,
        ),
        isTrue,
      );
    });
  });

  // -------------------------------------------------------------------------
  // Catálogo de widgets y preset (W9)
  // -------------------------------------------------------------------------

  group('Catálogo de widgets', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('listWidgetDefinitions devuelve todos los widgets', () async {
      final List<WidgetDefinition> all = await repo.listWidgetDefinitions();
      expect(all, hasLength(5));
    });

    test(
      'getWidgetsByPreset(independiente) devuelve widgets del preset (W9)',
      () async {
        final List<WidgetDefinition> widgets = await repo.getWidgetsByPreset(
          BusinessPreset.independiente,
        );
        // cash-status, requires-attention, sales-today, quick-actions
        expect(widgets, hasLength(4));
        expect(
          widgets.every(
            (WidgetDefinition w) =>
                w.presets.contains(BusinessPreset.independiente),
          ),
          isTrue,
        );
      },
    );

    test(
      'getWidgetsByPreset(conSucursales) incluye branch-comparison',
      () async {
        final List<WidgetDefinition> widgets = await repo.getWidgetsByPreset(
          BusinessPreset.conSucursales,
        );
        expect(
          widgets.any(
            (WidgetDefinition w) => w.key == WidgetKey.branchComparison,
          ),
          isTrue,
        );
      },
    );

    test('getWidgetsByPreset(conSucursales) no incluye sales-today', () async {
      final List<WidgetDefinition> widgets = await repo.getWidgetsByPreset(
        BusinessPreset.conSucursales,
      );
      expect(
        widgets.any((WidgetDefinition w) => w.key == WidgetKey.salesToday),
        isFalse,
      );
    });
  });

  // -------------------------------------------------------------------------
  // Preferencias por cuenta (W4/W8)
  // -------------------------------------------------------------------------

  group('Preferencias — lectura', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('getPreferences devuelve preferencias existentes', () async {
      final WidgetPreference? prefs = await repo.getPreferences('EMP-001');
      expect(prefs, isNotNull);
      expect(prefs!.accountCode, 'EMP-001');
      expect(prefs.order, hasLength(3));
    });

    test('getPreferences devuelve null si no existen', () async {
      final WidgetPreference? prefs = await repo.getPreferences('EMP-999');
      expect(prefs, isNull);
    });
  });

  group('Preferencias — inicialización con preset (W9)', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(
          seedLoader: () async =>
              _buildSeed(widgetPreferences: <Map<String, dynamic>>[]),
        ),
      );
    });

    test(
      'initPreferencesFromPreset crea prefs con widgets del preset',
      () async {
        final WidgetPreference prefs = await repo.initPreferencesFromPreset(
          accountCode: 'EMP-002',
          preset: BusinessPreset.independiente,
        );

        expect(prefs.accountCode, 'EMP-002');
        expect(prefs.hidden, isEmpty);
        expect(prefs.deleted, isEmpty);
        // Widgets del preset independiente: cash-status, requires-attention,
        // sales-today, quick-actions
        expect(prefs.order, hasLength(4));
        expect(prefs.order.contains(WidgetKey.cashStatus), isTrue);
        expect(prefs.order.contains(WidgetKey.salesToday), isTrue);
      },
    );
  });

  // -------------------------------------------------------------------------
  // Reordenamiento
  // -------------------------------------------------------------------------

  group('Preferencias — reordenamiento', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('reorderWidgets actualiza el orden', () async {
      final WidgetPreference updated = await repo.reorderWidgets(
        accountCode: 'EMP-001',
        order: <WidgetKey>[
          WidgetKey.salesToday,
          WidgetKey.cashStatus,
          WidgetKey.requiresAttention,
        ],
      );

      expect(updated.order.first, WidgetKey.salesToday);
      expect(updated.order[1], WidgetKey.cashStatus);
    });
  });

  // -------------------------------------------------------------------------
  // Ocultar / restaurar / eliminar (W7)
  // -------------------------------------------------------------------------

  group('Preferencias — ocultar y restaurar', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('hideWidget mueve el widget a hidden y lo quita de order', () async {
      final WidgetPreference updated = await repo.hideWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday,
      );

      expect(updated.hidden.contains(WidgetKey.salesToday), isTrue);
      expect(updated.order.contains(WidgetKey.salesToday), isFalse);
    });

    test('hideWidget es idempotente si ya está oculto', () async {
      await repo.hideWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday,
      );
      final WidgetPreference second = await repo.hideWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday,
      );
      expect(
        second.hidden.where((WidgetKey k) => k == WidgetKey.salesToday),
        hasLength(1),
      );
    });

    test('restoreWidget lo devuelve a order y lo quita de hidden', () async {
      await repo.hideWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday,
      );
      final WidgetPreference restored = await repo.restoreWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday,
      );

      expect(restored.hidden.contains(WidgetKey.salesToday), isFalse);
      expect(restored.order.contains(WidgetKey.salesToday), isTrue);
    });
  });

  group('Preferencias — eliminar widget (W7)', () {
    late DashboardRepository repo;

    setUp(() {
      repo = HttpDashboardRepository(
        apiClient: ApiClient(seedLoader: () async => _buildSeed()),
      );
    });

    test('deleteWidget(optional) mueve a deleted y quita de order', () async {
      final WidgetPreference updated = await repo.deleteWidget(
        accountCode: 'EMP-001',
        widgetKey: WidgetKey.salesToday, // opcional
      );

      expect(updated.deleted.contains(WidgetKey.salesToday), isTrue);
      expect(updated.order.contains(WidgetKey.salesToday), isFalse);
    });

    test(
      'deleteWidget(critical) convierte la acción en ocultamiento (W7)',
      () async {
        final WidgetPreference updated = await repo.deleteWidget(
          accountCode: 'EMP-001',
          widgetKey: WidgetKey.cashStatus, // crítico
        );

        // W7: nunca aparece en deleted; sí en hidden.
        expect(updated.deleted.contains(WidgetKey.cashStatus), isFalse);
        expect(updated.hidden.contains(WidgetKey.cashStatus), isTrue);
      },
    );

    test(
      'restoreWidget recupera widget eliminado al final del order',
      () async {
        await repo.deleteWidget(
          accountCode: 'EMP-001',
          widgetKey: WidgetKey.salesToday,
        );
        final WidgetPreference restored = await repo.restoreWidget(
          accountCode: 'EMP-001',
          widgetKey: WidgetKey.salesToday,
        );

        expect(restored.deleted.contains(WidgetKey.salesToday), isFalse);
        expect(restored.order.last, WidgetKey.salesToday);
      },
    );
  });

  // -------------------------------------------------------------------------
  // Reset al preset (W5)
  // -------------------------------------------------------------------------

  group('Preferencias — reset al preset (W5)', () {
    test(
      'resetToPreset restaura hidden/deleted vacíos y orden del preset',
      () async {
        final DashboardRepository repo = HttpDashboardRepository(
          apiClient: ApiClient(seedLoader: () async => _buildSeed()),
        );

        // Primero oculta y elimina algo.
        await repo.hideWidget(
          accountCode: 'EMP-001',
          widgetKey: WidgetKey.requiresAttention,
        );
        await repo.deleteWidget(
          accountCode: 'EMP-001',
          widgetKey: WidgetKey.salesToday,
        );

        // Ahora resetea.
        final WidgetPreference reset = await repo.resetToPreset(
          accountCode: 'EMP-001',
          preset: BusinessPreset.independiente,
        );

        expect(reset.hidden, isEmpty);
        expect(reset.deleted, isEmpty);
        // Widgets del preset independiente.
        expect(reset.order, hasLength(4));
      },
    );
  });

  // -------------------------------------------------------------------------
  // Preferencias — error si no existen
  // -------------------------------------------------------------------------

  group('Preferencias — error en cuenta sin prefs', () {
    test('reorderWidgets lanza notFound si la cuenta no tiene prefs', () async {
      final DashboardRepository repo = HttpDashboardRepository(
        apiClient: ApiClient(
          seedLoader: () async =>
              _buildSeed(widgetPreferences: <Map<String, dynamic>>[]),
        ),
      );

      await expectLater(
        repo.reorderWidgets(
          accountCode: 'EMP-999',
          order: <WidgetKey>[WidgetKey.cashStatus],
        ),
        throwsA(
          isA<DashboardException>().having(
            (DashboardException e) => e.code,
            'code',
            DashboardErrorCode.notFound,
          ),
        ),
      );
    });
  });
}
