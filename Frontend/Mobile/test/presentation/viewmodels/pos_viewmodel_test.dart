// Ticket FL-F1-20 — ViewModel del POS.
// Refs: Docs/01-Specs/Specs_v2.3.md §8.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/sales_repository.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/pos_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class MockAuthRepository implements AuthRepository {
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

class MockSalesRepository implements SalesRepository {
  MockSalesRepository({
    this.sales = const [],
    this.pendingOperations = const [],
    this.shouldThrow = false,
  });

  final List<Sale> sales;
  final List<PendingSaleOperation> pendingOperations;
  final bool shouldThrow;

  final List<Sale> createdSales = <Sale>[];
  final List<PendingSaleOperation> savedPending = <PendingSaleOperation>[];
  final List<String> finalizedPending = <String>[];
  final List<String> cancelledPending = <String>[];

  @override
  Future<List<Sale>> listSales({bool confirmedOnly = false}) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return confirmedOnly
        ? sales.where((Sale s) => s.status == SaleStatus.confirmada).toList()
        : sales;
  }

  @override
  Future<Sale?> getSale(SaleCode code) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final s in sales) {
      if (s.code == code) return s;
    }
    return null;
  }

  @override
  Future<Sale> createSale({
    required String branchCode,
    required String cashierCode,
    required List<CartLine> lines,
    required String paymentMethodCode,
    num globalDiscount = 0,
    String? terminalCode,
    String? customerName,
  }) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final Sale sale = Sale(
      code: 'SALE-${DateTime.now().millisecondsSinceEpoch}',
      branchCode: branchCode,
      cashierCode: cashierCode,
      terminalCode: terminalCode,
      lines: lines
          .map((CartLine l) => SaleLine(
                productCode: l.productCode,
                quantity: l.quantity,
                unitPrice: l.frozenUnitPrice,
                unitCost: l.frozenUnitCost,
                discount: l.discount,
                subtotal: l.subtotal,
              ))
          .toList(),
      globalDiscount: globalDiscount,
      paymentMethodCode: paymentMethodCode,
      customerName: customerName,
      total: lines.fold<num>(0, (acc, l) => acc + l.subtotal) - globalDiscount,
      status: SaleStatus.confirmada,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    createdSales.add(sale);
    return sale;
  }

  @override
  Future<Sale> cancelSale(SaleCode code, {String? reason}) async {
    throw UnimplementedError();
  }

  @override
  Future<PendingSaleOperation?> getPendingOperation(String terminalCode) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final op in pendingOperations) {
      if (op.terminalCode == terminalCode) return op;
    }
    return null;
  }

  @override
  Future<List<PendingSaleOperation>> listPendingOperations({
    String? branchCode,
  }) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return branchCode == null
        ? pendingOperations
        : pendingOperations
            .where((PendingSaleOperation o) => o.branchCode == branchCode)
            .toList();
  }

  @override
  Future<PendingSaleOperation> savePendingOperation({
    required String ownerCode,
    required String terminalCode,
    required String branchCode,
    required List<CartLine> lines,
    num globalDiscount = 0,
    String? paymentMethodCode,
    PendingSaleStage stage = PendingSaleStage.carrito,
  }) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final PendingSaleOperation op = PendingSaleOperation(
      code: 'PEND-${DateTime.now().millisecondsSinceEpoch}',
      ownerCode: ownerCode,
      terminalCode: terminalCode,
      branchCode: branchCode,
      lines: lines
          .map((CartLine l) => SaleLine(
                productCode: l.productCode,
                quantity: l.quantity,
                unitPrice: l.frozenUnitPrice,
                unitCost: l.frozenUnitCost,
                discount: l.discount,
                subtotal: l.subtotal,
              ))
          .toList(),
      globalDiscount: globalDiscount,
      total: lines.fold<num>(0, (acc, l) => acc + l.subtotal) - globalDiscount,
      paymentMethodCode: paymentMethodCode,
      stage: stage,
      status: PendingSaleStatus.recuperable,
      lastModifiedAt: DateTime.now().toUtc().toIso8601String(),
    );
    savedPending.add(op);
    return op;
  }

  @override
  Future<PendingSaleOperation> finalizePendingOperation(String code) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    finalizedPending.add(code);
    return pendingOperations.firstWhere(
      (PendingSaleOperation op) => op.code == code,
      orElse: () => PendingSaleOperation(
        code: code,
        ownerCode: '',
        terminalCode: '',
        branchCode: '',
        lines: const [],
        globalDiscount: 0,
        total: 0,
        stage: PendingSaleStage.carrito,
        status: PendingSaleStatus.finalizada,
        lastModifiedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  @override
  Future<PendingSaleOperation> cancelPendingOperation(String code) async {
    if (shouldThrow) {
      throw const SaleException(
        code: SaleErrorCode.server,
        message: 'Error de servidor',
      );
    }
    cancelledPending.add(code);
    return pendingOperations.firstWhere(
      (PendingSaleOperation op) => op.code == code,
      orElse: () => PendingSaleOperation(
        code: code,
        ownerCode: '',
        terminalCode: '',
        branchCode: '',
        lines: const [],
        globalDiscount: 0,
        total: 0,
        stage: PendingSaleStage.carrito,
        status: PendingSaleStatus.cancelada,
        lastModifiedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  @override
  Future<List<ReturnResult>> listReturns({SaleCode? originalSaleCode}) async {
    throw UnimplementedError();
  }

  @override
  Future<ReturnResult> createReturn({
    required SaleCode originalSaleCode,
    required List<CartLine> lines,
    required String refundMethodCode,
    String? createdBy,
  }) async {
    throw UnimplementedError();
  }
}

CartLine _cartLine({
  required String productCode,
  required int quantity,
  required num frozenUnitPrice,
  num? frozenUnitCost,
  num discount = 0,
}) =>
    CartLine(
      productCode: productCode,
      quantity: quantity,
      frozenUnitPrice: frozenUnitPrice,
      frozenUnitCost: frozenUnitCost,
      discount: discount,
    );

Role _cashierRole() => Role(
  code: 'ROL-CAJERO',
  name: 'Cajero',
  kind: RoleKind.predefined,
  description: 'Cajero de punto de venta',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.salesViewOwn,
  ],
  scope: const RoleScope(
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

Role _adminRole() => Role(
  code: 'ROL-ADMIN',
  name: 'Admin',
  kind: RoleKind.owner,
  description: 'Administrador del negocio',
  permissions: <PermissionKey>[
    PermissionKeys.posOperate,
    PermissionKeys.salesViewAll,
    PermissionKeys.salesViewOwn,
  ],
  scope: const RoleScope(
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

Account _activeAccount() => Account(
  code: 'EMP-001',
  status: AccountStatus.active,
  failedAttempts: 0,
  pinFailedAttempts: 0,
);

Session _activeSession(String roleCode, {String? branchCode}) => Session(
  id: 'SES-001',
  accountCode: 'EMP-001',
  roleCode: roleCode,
  activeBranchCode: branchCode ?? 'SUC-001',
  startedAt: '2026-12-08T09:00:00.000Z',
  expiresAt: '2026-12-08T18:00:00.000Z',
  lastActivityAt: '2026-12-08T09:00:00.000Z',
  status: SessionStatus.active,
);

AuthUser _cashierUser() => AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-CAJERO',
  branches: <String>['SUC-001'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

AuthUser _adminUser() => AuthUser(
  code: 'EMP-001',
  name: 'Ana',
  rol: 'ROL-ADMIN',
  branches: <String>['SUC-001', 'SUC-002'],
  cuentaBloqueada: false,
  intentosFallidos: 0,
);

Future<SessionViewModel> _buildSession(Role role, AuthUser user,
    {String? branchCode}) async {
  final svm = SessionViewModel(
    MockAuthRepository(
      user: user,
      session: _activeSession(role.code, branchCode: branchCode),
    ),
  );
  await svm.load();
  svm.setSessionData(role: role, account: _activeAccount());
  return svm;
}

void main() {
  group('PosViewModel — carrito, pago y confirmación', () {
    test('carrito vacío por defecto', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      expect(vm.isEmpty, isTrue);
      expect(vm.lines, isEmpty);
      expect(vm.itemCount, 0);
      expect(vm.subtotal, 0);
      expect(vm.total, 0);
    });

    test('addLine agrega producto al carrito', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));

      expect(vm.lines, hasLength(1));
      expect(vm.lines.first.productCode, 'P-001');
      expect(vm.lines.first.quantity, 2);
      expect(vm.itemCount, 2);
      expect(vm.subtotal, 20);
      expect(vm.total, 20);
      expect(vm.isEmpty, isFalse);
    });

    test('addLine combina cantidades del mismo producto', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.addLine(_cartLine(productCode: 'P-001', quantity: 3, frozenUnitPrice: 10));

      expect(vm.lines, hasLength(1));
      expect(vm.lines.first.quantity, 5);
      expect(vm.subtotal, 50);
    });

    test('removeLine elimina producto del carrito', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.addLine(_cartLine(productCode: 'P-002', quantity: 1, frozenUnitPrice: 15));
      vm.removeLine('P-001');

      expect(vm.lines, hasLength(1));
      expect(vm.lines.first.productCode, 'P-002');
      expect(vm.subtotal, 15);
      expect(vm.total, 15);
    });

    test('updateQuantity cambia cantidad de producto', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.updateQuantity('P-001', 5);

      expect(vm.lines.first.quantity, 5);
      expect(vm.subtotal, 50);
      expect(vm.total, 50);
    });

    test('updateQuantity a cero elimina el producto', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.updateQuantity('P-001', 0);

      expect(vm.lines, isEmpty);
      expect(vm.isEmpty, isTrue);
    });

    test('setGlobalDiscount reduce el total', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.setGlobalDiscount(5);

      expect(vm.subtotal, 20);
      expect(vm.globalDiscount, 5);
      expect(vm.total, 15);
    });

    test('setPaymentMethod con efectivo genera cash', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.setPaymentMethod('efectivo-01', generatesCash: true);

      expect(vm.paymentMethodCode, 'efectivo-01');
      expect(vm.paymentGeneratesCash, isTrue);
    });

    test('setPaymentMethod con tarjeta no genera efectivo', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.setPaymentMethod('tarjeta-01', generatesCash: false);

      expect(vm.paymentMethodCode, 'tarjeta-01');
      expect(vm.paymentGeneratesCash, isFalse);
    });

    test('clear vacía el carrito y cancela timer', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.setGlobalDiscount(5);
      vm.setPaymentMethod('efectivo-01', generatesCash: true);
      vm.startAutoCloseTimer();

      vm.clear();

      expect(vm.isEmpty, isTrue);
      expect(vm.subtotal, 0);
      expect(vm.total, 0);
      expect(vm.globalDiscount, 0);
      expect(vm.paymentMethodCode, isNull);
      expect(vm.paymentGeneratesCash, isTrue);
      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('B3: canViewAllSales falso para cajero (filtro propio)', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      expect(vm.canViewAllSales, isFalse);
      expect(vm.usesOwnFilter, isTrue);
    });

    test('B3: canViewAllSales verdadero para admin', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_adminRole(), _adminUser());
      final vm = PosViewModel(repo, session);

      expect(vm.canViewAllSales, isTrue);
      expect(vm.usesOwnFilter, isFalse);
    });

    test('B2: startAutoCloseTimer activa el temporizador', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.startAutoCloseTimer(duration: const Duration(seconds: 3));

      expect(vm.autoCloseTimerActive, isTrue);
    });

    test('B2: cancelAutoCloseTimer desactiva el temporizador', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.startAutoCloseTimer(duration: const Duration(seconds: 3));
      vm.cancelAutoCloseTimer();

      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('confirmSale delega al repositorio con datos del carrito', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser(), branchCode: 'SUC-001');
      final vm = PosViewModel(repo, session);
      vm.setCashierCode('EMP-001');
      vm.addLine(_cartLine(productCode: 'P-001', quantity: 2, frozenUnitPrice: 10));
      vm.setGlobalDiscount(5);
      vm.setPaymentMethod('efectivo-01', generatesCash: true);

      final Sale sale = await vm.confirmSale(terminalCode: 'T-001');

      expect(repo.createdSales, hasLength(1));
      expect(sale.branchCode, 'SUC-001');
      expect(sale.cashierCode, 'EMP-001');
      expect(sale.paymentMethodCode, 'efectivo-01');
      expect(sale.globalDiscount, 5);
      expect(sale.total, 15);
      expect(sale.lines, hasLength(1));
      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('confirmSale lanza excepción si carrito vacío', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);
      vm.setCashierCode('EMP-001');

      expect(
        () => vm.confirmSale(terminalCode: 'T-001'),
        throwsA(isA<SaleException>()),
      );
    });

    test('confirmSale lanza excepción si no hay código de cajero', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);
      vm.addLine(_cartLine(productCode: 'P-001', quantity: 1, frozenUnitPrice: 10));

      expect(
        () => vm.confirmSale(terminalCode: 'T-001'),
        throwsA(isA<SaleException>()),
      );
    });

  test('confirmSale lanza excepción si no hay sucursal', () async {
    final repo = MockSalesRepository();
    final session = SessionViewModel(
      MockAuthRepository(
        user: _cashierUser(),
        session: null,
      ),
    );
    // No se llama a load(), por lo tanto _session es null y activeBranch es null
    final vm = PosViewModel(repo, session);
    vm.setCashierCode('EMP-001');
    vm.addLine(_cartLine(productCode: 'P-001', quantity: 1, frozenUnitPrice: 10));

    expect(
      () => vm.confirmSale(terminalCode: 'T-001'),
      throwsA(isA<SaleException>()),
    );
  });

    test('savePending delega al repositorio', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser(), branchCode: 'SUC-001');
      final vm = PosViewModel(repo, session);
      vm.addLine(_cartLine(productCode: 'P-001', quantity: 1, frozenUnitPrice: 10));

      final PendingSaleOperation op = await vm.savePending(
        terminalCode: 'T-001',
        ownerCode: 'EMP-001',
        branchCode: 'SUC-001',
      );

      expect(repo.savedPending, hasLength(1));
      expect(op.terminalCode, 'T-001');
      expect(op.ownerCode, 'EMP-001');
      expect(op.branchCode, 'SUC-001');
      expect(op.lines, hasLength(1));
      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('loadPending delega al repositorio', () async {
      final repo = MockSalesRepository(
        pendingOperations: <PendingSaleOperation>[
          PendingSaleOperation(
            code: 'PEND-001',
            ownerCode: 'EMP-001',
            terminalCode: 'T-001',
            branchCode: 'SUC-001',
            lines: const [],
            globalDiscount: 0,
            total: 10,
            stage: PendingSaleStage.carrito,
            status: PendingSaleStatus.recuperable,
            lastModifiedAt: '2026-12-08T09:00:00.000Z',
          ),
        ],
      );
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      final PendingSaleOperation? op = await vm.loadPending('T-001');

      expect(op, isNotNull);
      expect(op?.code, 'PEND-001');
      expect(op?.status, PendingSaleStatus.recuperable);
    });

    test('loadPending devuelve null sin operación pendiente', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      final PendingSaleOperation? op = await vm.loadPending('T-001');

      expect(op, isNull);
    });

    test('finalizePending delega al repositorio y cancela timer', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);
      vm.startAutoCloseTimer(duration: const Duration(seconds: 3));

      await vm.finalizePending('PEND-001');

      expect(repo.finalizedPending, equals(<String>['PEND-001']));
      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('cancelPending delega al repositorio y cancela timer', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);
      vm.startAutoCloseTimer(duration: const Duration(seconds: 3));

      await vm.cancelPending('PEND-001');

      expect(repo.cancelledPending, equals(<String>['PEND-001']));
      expect(vm.autoCloseTimerActive, isFalse);
    });

    test('dispose cancela el temporizador', () async {
      final repo = MockSalesRepository();
      final session = await _buildSession(_cashierRole(), _cashierUser());
      final vm = PosViewModel(repo, session);

      vm.startAutoCloseTimer(duration: const Duration(seconds: 3));
      vm.dispose();

      expect(vm.autoCloseTimerActive, isFalse);
    });
  });
}
