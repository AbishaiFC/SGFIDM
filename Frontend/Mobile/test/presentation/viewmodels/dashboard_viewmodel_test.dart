// Ticket FL-F1-18 — ViewModel del dashboard.
// Refs: Docs/01-Specs/Specs_v2.3.md §3.5-3.9;

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class MockAuthRepository implements AuthRepository {

  @override
  Future<void> verifyEmail({required String token}) async {}

  @override
  Future<void> resendVerification(String email) async {}
  MockAuthRepository({this.user, this.session});

  final AuthUser? user;
  final Session? session;

  @override
  Future<LoginResult> login({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> loginEmployee(
      {required String code, required String password}) =>
      throw UnimplementedError();

  @override
  Future<LoginResult> verifyOtp({required String code, required String otp}) =>
      throw UnimplementedError();

  @override
  Future<Account> createAccount(
      {required String name,
      required String email,
      required String password}) =>
      throw UnimplementedError();

  @override
  Future<void> recoveryAccount(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword(
      {required String token, required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthUser?> getCurrentUser() async => user;

  @override
  Future<Session?> getCurrentSession() async => session;

  @override
  Future<bool> isAuthenticated() async =>
      session != null && session!.isActive;
}

class MockDashboardRepository implements DashboardRepository {
  MockDashboardRepository({
    this.indicators = const [],
    this.alerts = const [],
    this.widgetDefinitions = const [],
    this.preferences,
    this.throwOnLoad = false,
  });

  final List<DashboardIndicator> indicators;
  final List<DashboardAlert> alerts;
  final List<WidgetDefinition> widgetDefinitions;
  final WidgetPreference? preferences;
  final bool throwOnLoad;

  final List<DateRangeKey> getIndicatorsRanges = <DateRangeKey>[];
  final List<WidgetKey> hideWidgetCalls = <WidgetKey>[];
  final List<WidgetKey> restoreWidgetCalls = <WidgetKey>[];
  final List<List<WidgetKey>> reorderWidgetCalls = <List<WidgetKey>>[];
  final List<BusinessPreset> resetToPresetCalls = <BusinessPreset>[];

  @override
  Future<List<DashboardIndicator>> getIndicators({
    DateRangeKey range = DateRangeKey.hoy,
  }) async {
    getIndicatorsRanges.add(range);
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return indicators;
  }

  @override
  Future<List<DashboardAlert>> getAlerts() async {
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return alerts;
  }

  @override
  Future<List<WidgetDefinition>> listWidgetDefinitions() async {
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return widgetDefinitions;
  }

  @override
  Future<WidgetPreference?> getPreferences(String accountCode) async {
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return preferences;
  }

  @override
  Future<WidgetPreference> initPreferencesFromPreset({
    required String accountCode,
    required BusinessPreset preset,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<WidgetPreference> reorderWidgets({
    required String accountCode,
    required List<WidgetKey> order,
  }) async {
    reorderWidgetCalls.add(order);
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return preferences ??
        WidgetPreference(
          accountCode: accountCode,
          order: order,
          hidden: <WidgetKey>[],
          deleted: <WidgetKey>[],
          updatedAt: '2026-12-08T09:00:00.000Z',
        );
  }

  @override
  Future<WidgetPreference> hideWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) async {
    hideWidgetCalls.add(widgetKey);
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return preferences ??
        WidgetPreference(
          accountCode: accountCode,
          order: <WidgetKey>[],
          hidden: <WidgetKey>[widgetKey],
          deleted: <WidgetKey>[],
          updatedAt: '2026-12-08T09:00:00.000Z',
        );
  }

  @override
  Future<WidgetPreference> restoreWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) async {
    restoreWidgetCalls.add(widgetKey);
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return preferences ??
        WidgetPreference(
          accountCode: accountCode,
          order: <WidgetKey>[],
          hidden: <WidgetKey>[],
          deleted: <WidgetKey>[],
          updatedAt: '2026-12-08T09:00:00.000Z',
        );
  }

  @override
  Future<WidgetPreference> deleteWidget({
    required String accountCode,
    required WidgetKey widgetKey,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<WidgetPreference> resetToPreset({
    required String accountCode,
    required BusinessPreset preset,
  }) async {
    resetToPresetCalls.add(preset);
    if (throwOnLoad) {
      throw const DashboardException(
        code: DashboardErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return preferences ??
        WidgetPreference(
          accountCode: accountCode,
          order: <WidgetKey>[],
          hidden: <WidgetKey>[],
          deleted: <WidgetKey>[],
          updatedAt: '2026-12-08T09:00:00.000Z',
        );
  }

  @override
  Future<List<WidgetDefinition>> getWidgetsByPreset(
    BusinessPreset preset,
  ) async {
    throw UnimplementedError();
  }
}

Role _cashierRole() => const Role(
  code: 'ROL-CAJERO',
  name: 'Cajero',
  kind: RoleKind.predefined,
  description: 'Cajero de punto de venta',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.salesViewOwn,
  ],
  scope: RoleScope(
    branches: ScopeBranches.active,
    sales: SalesScope.own,
    showCosts: false,
    customizeWidgets: false,
    showDestructive: false,
    configureNotifications: false,
  ),
  editable: false,
  deletable: false,
  accountsCount: 0,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Role _adminRole() => const Role(
  code: 'ROL-ADMIN',
  name: 'Admin',
  kind: RoleKind.owner,
  description: 'Administrador del negocio',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.widgetsCustomize,
    PermissionKeys.productsView,
    PermissionKeys.inventoryView,
    PermissionKeys.costsView,
  ],
  scope: RoleScope(
    branches: ScopeBranches.all,
    sales: SalesScope.consolidated,
    showCosts: true,
    customizeWidgets: true,
    showDestructive: true,
    configureNotifications: true,
  ),
  editable: true,
  deletable: true,
  accountsCount: 1,
  createdAt: '2026-12-07T09:00:00.000Z',
);

Account _activeAccount() => const Account(
  code: 'EMP-001',
  status: AccountStatus.active,
  failedAttempts: 0,
  pinFailedAttempts: 0,
);

Session _activeSession(String roleCode) => Session(
  id: 'SES-001',
  accountCode: 'EMP-001',
  roleCode: roleCode,
  activeBranchCode: 'SUC-001',
  startedAt: '2026-12-08T09:00:00.000Z',
  expiresAt: '2026-12-08T18:00:00.000Z',
  lastActivityAt: '2026-12-08T09:00:00.000Z',
  status: SessionStatus.active,
);

AuthUser _singleBranchUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-CAJERO',
  branches: <String>['SUC-001'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

AuthUser _adminUser() => const AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-ADMIN',
  branches: <String>['SUC-001', 'SUC-002'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

WidgetDefinition _widgetSalesToday() => const WidgetDefinition(
  key: WidgetKey.salesToday,
  label: 'Ventas hoy',
  kind: WidgetKind.optional,
  presets: <BusinessPreset>[
    BusinessPreset.independiente,
    BusinessPreset.conSucursales,
    BusinessPreset.conEmpleados,
  ],
);

WidgetDefinition _widgetCashStatus() => const WidgetDefinition(
  key: WidgetKey.cashStatus,
  label: 'Estado de caja',
  kind: WidgetKind.critical,
  presets: <BusinessPreset>[
    BusinessPreset.independiente,
    BusinessPreset.conSucursales,
  ],
);

WidgetDefinition _widgetTopProducts() => const WidgetDefinition(
  key: WidgetKey.topProducts,
  label: 'Productos más vendidos',
  kind: WidgetKind.optional,
  requiredPermission: PermissionKeys.productsView,
  presets: <BusinessPreset>[BusinessPreset.conEmpleados],
);

DashboardIndicator _indicatorSales() => const DashboardIndicator(
  eyebrow: 'Ventas',
  value: '\$1.200',
  delta: '+12 %',
  range: DateRangeKey.hoy,
);

DashboardIndicator _indicatorCash() => const DashboardIndicator(
  eyebrow: 'Caja',
  value: '\$450',
  delta: '-5 %',
  range: DateRangeKey.hoy,
);

DashboardAlert _alertStock() => const DashboardAlert(
  title: 'Stock bajo',
  detail: 'Producto X bajo stock mínimo',
  route: '/inv',
  action: 'revisar',
  priority: NotificationPriority.alta,
);

void main() {
  group('DashboardViewModel — indicadores, alertas y widgets', () {
    SessionViewModel buildSession(Role role, AuthUser user) =>
        SessionViewModel(MockAuthRepository(user: user, session: _activeSession(role.code)))
          ..setSessionData(role: role, account: _activeAccount());

    test('load carga indicadores, alertas y definiciones de widgets', () async {
      final repo = MockDashboardRepository(
        indicators: <DashboardIndicator>[_indicatorSales()],
        alerts: <DashboardAlert>[_alertStock()],
        widgetDefinitions: <WidgetDefinition>[_widgetSalesToday()],
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load();

      expect(vm.indicators.length, 1);
      expect(vm.indicators.first.eyebrow, 'Ventas');
      expect(vm.indicators.first.value, '\$1.200');
      expect(vm.alerts.length, 1);
      expect(vm.alerts.first.title, 'Stock bajo');
      expect(repo.getIndicatorsRanges, equals(<DateRangeKey>[DateRangeKey.hoy]));
    });

    test('load con rango semana filtra indicadores por rango', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load(range: DateRangeKey.semana);

      expect(repo.getIndicatorsRanges, equals(<DateRangeKey>[DateRangeKey.semana]));
    });

    test('indicators devuelve indicadores cargados', () async {
      final repo = MockDashboardRepository(
        indicators: <DashboardIndicator>[_indicatorSales(), _indicatorCash()],
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load();

      expect(vm.indicators.length, 2);
      expect(vm.indicators.first.eyebrow, 'Ventas');
      expect(vm.indicators.last.eyebrow, 'Caja');
    });

    test('alerts devuelve alertas cargadas', () async {
      final repo = MockDashboardRepository(alerts: <DashboardAlert>[_alertStock()]);
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load();

      expect(vm.alerts.length, 1);
      expect(vm.alerts.first.title, 'Stock bajo');
    });

    test('widgets filtra por preset de negocio (UC1 layout fijo por rol)', () async {
      final repo = MockDashboardRepository(
        widgetDefinitions: <WidgetDefinition>[
          _widgetSalesToday(),
          _widgetCashStatus(),
          _widgetTopProducts(),
        ],
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load();

      final keys = vm.widgets.map((WidgetDefinition w) => w.key).toList();
      expect(keys, contains(WidgetKey.salesToday));
      expect(keys, contains(WidgetKey.cashStatus));
      expect(keys, isNot(contains(WidgetKey.topProducts)));
    });

    test('widgets excluye widgets sin permiso requerido', () async {
      final repo = MockDashboardRepository(
        widgetDefinitions: <WidgetDefinition>[_widgetTopProducts()],
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.conEmpleados);

      await vm.load();

      expect(vm.widgets, isEmpty);
    });

    test('widgets incluye widgets con permiso cuando el rol lo tiene', () async {
      final repo = MockDashboardRepository(
        widgetDefinitions: <WidgetDefinition>[_widgetTopProducts()],
      );
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.conEmpleados);

      await vm.load();

      expect(vm.widgets, hasLength(1));
      expect(vm.widgets.first.key, WidgetKey.topProducts);
    });

    test('widgets excluye widgets ocultos en preferencias', () async {
      final repo = MockDashboardRepository(
        widgetDefinitions: <WidgetDefinition>[_widgetSalesToday(), _widgetCashStatus()],
        preferences: const WidgetPreference(
          accountCode: 'EMP-001',
          order: <WidgetKey>[WidgetKey.cashStatus, WidgetKey.salesToday],
          hidden: <WidgetKey>[WidgetKey.salesToday],
          deleted: <WidgetKey>[],
          updatedAt: '2026-12-08T09:00:00.000Z',
        ),
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      await vm.load();

      expect(vm.widgets, hasLength(1));
      expect(vm.widgets.first.key, WidgetKey.cashStatus);
    });

    test('widgets devuelve vacía sin businessPreset configurado', () async {
      final repo = MockDashboardRepository(
        widgetDefinitions: <WidgetDefinition>[_widgetSalesToday()],
      );
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');

      await vm.load();

      expect(vm.widgets, isEmpty);
    });

    test('canCustomize true cuando rol tiene widgetsCustomize (W6 solo Admin)', () {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);

      expect(vm.canCustomize, isTrue);
    });

    test('canCustomize false cuando rol no tiene widgetsCustomize (W6)', () {
      final repo = MockDashboardRepository();
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);

      expect(vm.canCustomize, isFalse);
    });

    test('hideWidget llama al repositorio con la clave correcta', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');

      await vm.hideWidget(widgetKey: WidgetKey.salesToday);

      expect(repo.hideWidgetCalls, equals(<WidgetKey>[WidgetKey.salesToday]));
    });

    test('restoreWidget llama al repositorio con la clave correcta', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');

      await vm.restoreWidget(widgetKey: WidgetKey.cashStatus);

      expect(repo.restoreWidgetCalls, equals(<WidgetKey>[WidgetKey.cashStatus]));
    });

    test('reorderWidgets llama al repositorio con el orden correcto', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');

      await vm.reorderWidgets(
        order: <WidgetKey>[WidgetKey.cashStatus, WidgetKey.salesToday],
      );

      expect(
        repo.reorderWidgetCalls,
        equals(<List<WidgetKey>>[
          <WidgetKey>[WidgetKey.cashStatus, WidgetKey.salesToday]
        ]),
      );
    });

    test('resetToPreset llama al repositorio con el preset correcto', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');

      await vm.resetToPreset(preset: BusinessPreset.conSucursales);

      expect(
        repo.resetToPresetCalls,
        equals(<BusinessPreset>[BusinessPreset.conSucursales]),
      );
    });

    test('hideWidget lanza excepción si accountCode no configurado', () async {
      final repo = MockDashboardRepository();
      final session = buildSession(_adminRole(), _adminUser());
      final vm = DashboardViewModel(repo, session);

      expect(
        () => vm.hideWidget(widgetKey: WidgetKey.salesToday),
        throwsA(isA<DashboardException>()),
      );
    });

    test('load lanza excepción cuando el repositorio falla', () async {
      final repo = MockDashboardRepository(throwOnLoad: true);
      final session = buildSession(_cashierRole(), _singleBranchUser());
      final vm = DashboardViewModel(repo, session);
      vm.setAccountCode('EMP-001');
      vm.setBusinessPreset(BusinessPreset.independiente);

      expect(() => vm.load(), throwsA(isA<DashboardException>()));
    });
  });
}
