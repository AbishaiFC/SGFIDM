// Ticket FL-F1-21 — ViewModel de caja.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.5, §9.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/cash_viewmodel.dart';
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

class MockCashRepository implements CashRepository {
  MockCashRepository({
    this.openSessions = const [],
    this.sessions = const [],
    this.movements = const [],
    this.shouldThrow = false,
  });

  final List<CashSession> openSessions;
  final List<CashSession> sessions;
  final List<CashMovement> movements;
  final bool shouldThrow;

  final List<CashSession> openedSessions = <CashSession>[];
  final List<CashSessionCode> closedSessions = <CashSessionCode>[];
  final List<CashSessionCode> thirdPartyClosedSessions = <CashSessionCode>[];
  final List<CashSessionCode> orphanedSessions = <CashSessionCode>[];
  final List<CashSessionCode> recoveredSessions = <CashSessionCode>[];
  final List<CashSessionCode> escalatedSessions = <CashSessionCode>[];
  final List<CashMovement> addedMovements = <CashMovement>[];
  final List<CashMovement> reversedMovements = <CashMovement>[];

  @override
  Future<List<CashSession>> listSessions({String? status}) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return status == null ? sessions : sessions.where((s) => s.status == CashSessionStatus.abierta).toList();
  }

  @override
  Future<CashSession?> getSession(CashSessionCode code) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final s in sessions) {
      if (s.code == code) return s;
    }
    return null;
  }

  @override
  Future<CashSession?> getOpenSession(String employeeCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    for (final s in openSessions) {
      if (s.employeeCode == employeeCode) return s;
    }
    return null;
  }

  @override
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  }) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final session = CashSession(
      code: 'CS-${DateTime.now().millisecondsSinceEpoch}',
      employeeCode: employeeCode,
      branchCode: branchCode,
      openedAt: DateTime.now().toUtc().toIso8601String(),
      initialFund: initialFund,
      status: CashSessionStatus.abierta,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    openedSessions.add(session);
    return session;
  }

  @override
  Future<CashCloseResult> closeSession({
    required CashSessionCode sessionCode,
    required num countedCash,
    String? differenceReason,
  }) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    closedSessions.add(sessionCode);
    final session = sessions.firstWhere(
      (s) => s.code == sessionCode,
      orElse: () => openedSessions.firstWhere((s) => s.code == sessionCode),
    );
    return CashCloseResult(
      session: session,
      expectedCash: 100,
      countedCash: countedCash,
      difference: countedCash - 100,
      differenceReason: differenceReason,
    );
  }

  @override
  Future<CashCloseResult> closeSessionByThirdParty({
    required CashSessionCode sessionCode,
    required String responsibleCode,
    required num countedCash,
    required String auditNote,
    String? differenceReason,
  }) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    thirdPartyClosedSessions.add(sessionCode);
    final session = sessions.firstWhere(
      (s) => s.code == sessionCode,
      orElse: () => openedSessions.firstWhere((s) => s.code == sessionCode),
    );
    return CashCloseResult(
      session: session,
      expectedCash: 100,
      countedCash: countedCash,
      difference: countedCash - 100,
      differenceReason: differenceReason,
    );
  }

  @override
  Future<CashSession> markOrphan(CashSessionCode sessionCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    orphanedSessions.add(sessionCode);
    return sessions.firstWhere((s) => s.code == sessionCode);
  }

  @override
  Future<CashSession> recoverOrphan(CashSessionCode sessionCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    recoveredSessions.add(sessionCode);
    return sessions.firstWhere((s) => s.code == sessionCode);
  }

  @override
  Future<CashSession> escalateOrphan(CashSessionCode sessionCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    escalatedSessions.add(sessionCode);
    return sessions.firstWhere((s) => s.code == sessionCode);
  }

  @override
  Future<List<CashMovement>> listMovements(CashSessionCode sessionCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return movements;
  }

  @override
  Future<CashMovement> addMovement({
    required CashSessionCode sessionCode,
    required CashMovementType type,
    required num amount,
    String? reason,
    String? note,
  }) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final movement = CashMovement(
      code: 'CM-${DateTime.now().millisecondsSinceEpoch}',
      cashSessionCode: sessionCode,
      type: type,
      amount: amount,
      reason: reason,
      note: note,
      affectsPhysicalCash: true,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    addedMovements.add(movement);
    return movement;
  }

  @override
  Future<CashMovement> reverseMovement({
    required CashMovementCode originalCode,
    required String note,
  }) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    final movement = CashMovement(
      code: 'CMR-${DateTime.now().millisecondsSinceEpoch}',
      cashSessionCode: 'CS-001',
      type: CashMovementType.contrario,
      amount: 10,
      reason: note,
      reversesCode: originalCode,
      affectsPhysicalCash: true,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    reversedMovements.add(movement);
    return movement;
  }

  @override
  Future<num> computeExpectedCash(CashSessionCode sessionCode) async {
    if (shouldThrow) {
      throw const CashException(
        code: CashErrorCode.server,
        message: 'Error de servidor',
      );
    }
    return 100;
  }
}

CashSession _openSession({
  required String code,
  required String employeeCode,
  required String branchCode,
  CashSessionStatus status = CashSessionStatus.abierta,
  num initialFund = 100,
}) =>
    CashSession(
      code: code,
      employeeCode: employeeCode,
      branchCode: branchCode,
      openedAt: '2026-12-09T09:00:00.000Z',
      initialFund: initialFund,
      status: status,
      createdAt: '2026-12-09T09:00:00.000Z',
    );

Future<SessionViewModel> _buildSession() async {
  final svm = SessionViewModel(
    MockAuthRepository(
      user: const AuthUser(
        code: 'EMP-001',
        name: 'Ana',
        rol: 'ROL-CAJERO',
        branches: <String>['SUC-001'],
        cuentaBloqueada: false,
        intentosFallidos: 0,
      ),
      session: null,
    ),
  );
  await svm.load();
  svm.setSessionData(
    role: const Role(
      code: 'ROL-CAJERO',
      name: 'Cajero',
      kind: RoleKind.predefined,
      description: 'Cajero',
      permissions: <PermissionKey>[],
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
      createdAt: '2026-12-09T09:00:00.000Z',
    ),
    account: const Account(
      code: 'EMP-001',
      status: AccountStatus.active,
      failedAttempts: 0,
      pinFailedAttempts: 0,
    ),
  );
  return svm;
}

void main() {
  group('CashViewModel — apertura, movimientos, cierre y huérfana', () {
    test('no hay sesión abierta al inicio', () {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, _buildSessionSync());
      expect(svm.hasOpenSession, isFalse);
      expect(svm.sesionAbierta, isNull);
    });

    test('openSession abre y guarda la sesión', () async {
      final repo = MockCashRepository(
        openSessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());

      final session = await svm.openSession(
        employeeCode: 'EMP-001',
        branchCode: 'SUC-001',
        initialFund: 100,
      );

      expect(repo.openedSessions, hasLength(1));
      expect(session.code, repo.openedSessions.first.code);
      expect(session.initialFund, 100);
      expect(svm.hasOpenSession, isTrue);
      expect(svm.sesionAbierta?.code, repo.openedSessions.first.code);
      expect(svm.sesionAbierta?.branchCode, 'SUC-001');
      expect(svm.sesionAbierta?.employeeCode, 'EMP-001');
    });

    test('openSession lanza excepción si ya hay sesión abierta', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');

      expect(
        () => svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001'),
        throwsA(isA<CashException>()),
      );
    });

    test('getOpenSession devuelve sesión abierta del empleado', () async {
      final repo = MockCashRepository(
        openSessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());

      final session = await svm.getOpenSession('EMP-001');

      expect(session, isNotNull);
      expect(session?.code, 'CS-001');
      expect(svm.hasOpenSession, isTrue);
    });

    test('addMovement registra movimiento en sesión abierta', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');

      final movement = await svm.addMovement(
        type: CashMovementType.entradaManual,
        amount: 50,
        reason: 'Depósito inicial',
      );

      expect(repo.addedMovements, hasLength(1));
      expect(movement.type, CashMovementType.entradaManual);
      expect(movement.amount, 50);
      expect(movement.reason, 'Depósito inicial');
      expect(svm.movements, hasLength(1));
      expect(svm.movements.first.amount, 50);
    });

    test('addMovement lanza excepción si no hay sesión abierta', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      expect(
        () => svm.addMovement(type: CashMovementType.entradaManual, amount: 50),
        throwsA(isA<CashException>()),
      );
    });

    test('reverseMovement registra movimiento contrario', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');

      final movement = await svm.reverseMovement(
        originalCode: 'CM-001',
        note: 'Corrección de error',
      );

      expect(repo.reversedMovements, hasLength(1));
      expect(movement.type, CashMovementType.contrario);
      expect(movement.reversesCode, 'CM-001');
    });

    test('reverseMovement lanza excepción si nota vacía', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      expect(
        () => svm.reverseMovement(originalCode: 'CM-001', note: ''),
        throwsA(isA<CashException>()),
      );
    });

    test('closeSession cierra sesión y aplica fórmula', () async {
      final repo = MockCashRepository(
        sessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');

      final result = await svm.closeSession(countedCash: 120, differenceReason: 'Sobrante');

      expect(repo.closedSessions, equals(<CashSessionCode>[repo.openedSessions.first.code]));
      expect(result.countedCash, 120);
      expect(result.differenceReason, 'Sobrante');
      expect(svm.hasOpenSession, isFalse);
      expect(svm.sesionAbierta, isNull);
    });

    test('closeSession lanza excepción si no hay sesión abierta', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      expect(
        () => svm.closeSession(countedCash: 120),
        throwsA(isA<CashException>()),
      );
    });

    test('closeSessionByThirdParty cierra con responsable y nota (CAJ-10)', () async {
      final repo = MockCashRepository(
        sessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');

      final result = await svm.closeSessionByThirdParty(
        responsibleCode: 'EMP-002',
        countedCash: 90,
        auditNote: 'Cierre por ausencia del cajero',
      );

      expect(repo.thirdPartyClosedSessions, equals(<CashSessionCode>[repo.openedSessions.first.code]));
      expect(result.countedCash, 90);
      expect(svm.hasOpenSession, isFalse);
    });

    test('closeSessionByThirdParty lanza excepción sin responsable', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      expect(
        () => svm.closeSessionByThirdParty(
          responsibleCode: '',
          countedCash: 90,
          auditNote: 'Nota',
        ),
        throwsA(isA<CashException>()),
      );
    });

    test('closeSessionByThirdParty lanza excepción sin nota de auditoría', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      expect(
        () => svm.closeSessionByThirdParty(
          responsibleCode: 'EMP-002',
          countedCash: 90,
          auditNote: '',
        ),
        throwsA(isA<CashException>()),
      );
    });

    test('markOrphan marca sesión como huérfana (R1-R7)', () async {
      final repo = MockCashRepository(
        sessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());

      final session = await svm.markOrphan('CS-001');

      expect(repo.orphanedSessions, equals(<CashSessionCode>['CS-001']));
      expect(session.code, 'CS-001');
    });

    test('recoverOrphan recupera sesión huérfana (R2-R3)', () async {
      final repo = MockCashRepository(
        sessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());

      final session = await svm.recoverOrphan('CS-001');

      expect(session.code, 'CS-001');
      expect(repo.recoveredSessions, equals(<CashSessionCode>['CS-001']));
      expect(svm.hasOpenSession, isTrue);
    });

    test('escalateOrphan pasa a requiere-intervención sin cerrar (R7)', () async {
      final repo = MockCashRepository(
        sessions: <CashSession>[_openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001')],
      );
      final svm = CashViewModel(repo, await _buildSession());

      await svm.escalateOrphan('CS-001');

      expect(repo.escalatedSessions, equals(<CashSessionCode>['CS-001']));
    });

    test('computeExpectedCash delega al repositorio (fórmula §9.2)', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());

      final expected = await svm.computeExpectedCash('CS-001');

      expect(expected, 100);
    });

    test('isSessionOpen true cuando sesión abierta', () {
      final svm = CashViewModel(MockCashRepository(), _buildSessionSync());
      final session = _openSession(code: 'CS-001', employeeCode: 'EMP-001', branchCode: 'SUC-001');

      expect(svm.isSessionOpen(session), isTrue);
    });

    test('isSessionOpen false cuando sesión cerrada o null', () {
      final svm = CashViewModel(MockCashRepository(), _buildSessionSync());

      expect(svm.isSessionOpen(null), isFalse);
      expect(
        svm.isSessionOpen(const CashSession(
          code: 'CS-002',
          employeeCode: 'EMP-001',
          branchCode: 'SUC-001',
          openedAt: '2026-12-09T09:00:00.000Z',
          initialFund: 100,
          status: CashSessionStatus.cerrada,
          createdAt: '2026-12-09T09:00:00.000Z',
        )),
        isFalse,
      );
    });

    test('dispose limpia el estado', () async {
      final repo = MockCashRepository();
      final svm = CashViewModel(repo, await _buildSession());
      await svm.openSession(employeeCode: 'EMP-001', branchCode: 'SUC-001');
      await svm.addMovement(
        type: CashMovementType.entradaManual,
        amount: 50,
        reason: 'Depósito',
      );

      svm.dispose();

      expect(svm.hasOpenSession, isFalse);
      expect(svm.sesionAbierta, isNull);
      expect(svm.movements, isEmpty);
      expect(svm.lastCloseResult, isNull);
    });
  });
}

SessionViewModel _buildSessionSync() => SessionViewModel(
  MockAuthRepository(
    user: const AuthUser(
      code: 'EMP-001',
      name: 'Ana',
      rol: 'ROL-CAJERO',
      branches: <String>['SUC-001'],
      cuentaBloqueada: false,
      intentosFallidos: 0,
    ),
    session: null,
  ),
);
