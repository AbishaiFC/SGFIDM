// Ticket FL-F1-21 — ViewModel de caja.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.5, §9.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/domain/usecases/orphan_cash_policy.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class CashViewModel {
  CashViewModel(this._cashRepository, this._session);

  final CashRepository _cashRepository;
  final SessionViewModel _session;

  CashSession? _sesionAbierta;
  List<CashMovement> _movements = const [];
  CashCloseResult? _lastCloseResult;

  CashSession? get sesionAbierta => _sesionAbierta;

  List<CashMovement> get movements => List.unmodifiable(_movements);

  CashCloseResult? get lastCloseResult => _lastCloseResult;

  bool get hasOpenSession => _sesionAbierta != null;

  static const OrphanCashPolicy _orphanPolicy = OrphanCashPolicy();

  /// Nivel de caja huérfana de la sesión abierta (FL-F5-04, R1-R7):
  /// nunca provoca cierre automático, solo aviso.
  OrphanCashLevel get orphanLevel =>
      _orphanPolicy.levelForSession(_sesionAbierta, DateTime.now());

  /// Texto de aviso de caja huérfana, o null si no aplica.
  String? get orphanWarning =>
      _orphanPolicy.messageForLevel(orphanLevel);

  bool get canCloseVoluntarily =>
      _sesionAbierta != null &&
      _sesionAbierta!.status == CashSessionStatus.abierta;

  /// B3: el cajero solo ve sus propias sesiones; el admin ve todas.
  bool get canViewAllSessions => _session.can(PermissionKeys.branchesManage);

  String? get employeeCode => _sesionAbierta?.employeeCode;

  String? get branchCode => _sesionAbierta?.branchCode;

  /// Abre una sesión de caja para el empleado indicado.
  /// Lanza [CashException] si ya existe una abierta.
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  }) async {
    if (_sesionAbierta != null) {
      throw const CashException(
        code: CashErrorCode.sessionAlreadyOpen,
        message: 'Ya existe una sesión de caja abierta.',
      );
    }

    final session = await _cashRepository.openSession(
      employeeCode: employeeCode,
      branchCode: branchCode,
      initialFund: initialFund,
      terminalCode: terminalCode,
    );

    _sesionAbierta = session;
    _movements = const [];
    return session;
  }

  /// Devuelve la sesión abierta del empleado, o null.
  Future<CashSession?> getOpenSession(String employeeCode) async {
    final session = await _cashRepository.getOpenSession(employeeCode);
    _sesionAbierta = session;
    if (session != null) {
      await _loadMovements(session.code);
    }
    return session;
  }

  /// Lista movimientos de la sesión abierta actual.
  Future<List<CashMovement>> loadMovements() async {
    if (_sesionAbierta == null) {
      return const [];
    }
    return _loadMovements(_sesionAbierta!.code);
  }

  Future<List<CashMovement>> _loadMovements(CashSessionCode sessionCode) async {
    _movements = await _cashRepository.listMovements(sessionCode);
    return List.unmodifiable(_movements);
  }

  /// Registra un movimiento manual (entrada o salida de efectivo).
  /// Requiere sesión abierta.
  Future<CashMovement> addMovement({
    required CashMovementType type,
    required num amount,
    String? reason,
    String? note,
  }) async {
    if (_sesionAbierta == null) {
      throw const CashException(
        code: CashErrorCode.sessionNotOpen,
        message: 'No hay una sesión de caja abierta.',
      );
    }

    final movement = await _cashRepository.addMovement(
      sessionCode: _sesionAbierta!.code,
      type: type,
      amount: amount,
      reason: reason,
      note: note,
    );

    _movements = <CashMovement>[..._movements, movement];
    return movement;
  }

  /// Revierte un movimiento erróneo mediante un movimiento contrario.
  /// Requiere código del movimiento original y nota obligatoria.
  Future<CashMovement> reverseMovement({
    required CashMovementCode originalCode,
    required String note,
  }) async {
    if (note.trim().isEmpty) {
      throw const CashException(
        code: CashErrorCode.auditNoteRequired,
        message: 'La reversión requiere una nota.',
      );
    }

    final movement = await _cashRepository.reverseMovement(
      originalCode: originalCode,
      note: note,
    );

    _movements = <CashMovement>[..._movements, movement];
    return movement;
  }

  /// Cierra voluntariamente la sesión abierta aplicando la fórmula §9.2.
  /// Bloqueado si no hay sesión abierta (cierre voluntario con caja abierta).
  Future<CashCloseResult> closeSession({
    required num countedCash,
    String? differenceReason,
  }) async {
    if (_sesionAbierta == null) {
      throw const CashException(
        code: CashErrorCode.sessionNotOpen,
        message: 'No hay una sesión de caja abierta para cerrar.',
      );
    }

    final result = await _cashRepository.closeSession(
      sessionCode: _sesionAbierta!.code,
      countedCash: countedCash,
      differenceReason: differenceReason,
    );

    _lastCloseResult = result;
    _sesionAbierta = null;
    _movements = const [];
    return result;
  }

  /// Cierre por tercero (CAJ-10): requiere responsable y nota de auditoría.
  /// Nunca se cierra automáticamente (R7).
  Future<CashCloseResult> closeSessionByThirdParty({
    required String responsibleCode,
    required num countedCash,
    required String auditNote,
    String? differenceReason,
  }) async {
    if (_sesionAbierta == null) {
      throw const CashException(
        code: CashErrorCode.sessionNotOpen,
        message: 'No hay una sesión de caja abierta para cerrar.',
      );
    }

    if (responsibleCode.trim().isEmpty) {
      throw const CashException(
        code: CashErrorCode.auditNoteRequired,
        message: 'El cierre por tercero requiere un responsable.',
      );
    }

    if (auditNote.trim().isEmpty) {
      throw const CashException(
        code: CashErrorCode.auditNoteRequired,
        message: 'El cierre por tercero requiere una nota de auditoría.',
      );
    }

    final result = await _cashRepository.closeSessionByThirdParty(
      sessionCode: _sesionAbierta!.code,
      responsibleCode: responsibleCode,
      countedCash: countedCash,
      auditNote: auditNote,
      differenceReason: differenceReason,
    );

    _lastCloseResult = result;
    _sesionAbierta = null;
    _movements = const [];
    return result;
  }

  /// Marca la sesión como huérfana (R1-R7). No cierra ni altera el saldo.
  Future<CashSession> markOrphan(CashSessionCode sessionCode) async {
    return _cashRepository.markOrphan(sessionCode);
  }

  /// Recupera una sesión huérfana al volver a iniciar sesión (R2-R3).
  Future<CashSession> recoverOrphan(CashSessionCode sessionCode) async {
    final session = await _cashRepository.recoverOrphan(sessionCode);
    _sesionAbierta = session;
    await _loadMovements(session.code);
    return session;
  }

  /// Escala una huérfana a requiere-intervención sin cerrarla (R7).
  Future<CashSession> escalateOrphan(CashSessionCode sessionCode) async {
    return _cashRepository.escalateOrphan(sessionCode);
  }

  /// Calcula el efectivo esperado según la fórmula §9.2.
  Future<num> computeExpectedCash(CashSessionCode sessionCode) async {
    return _cashRepository.computeExpectedCash(sessionCode);
  }

  /// Indica si la sesión dada está abierta.
  bool isSessionOpen(CashSession? session) =>
      session != null && session.status == CashSessionStatus.abierta;

  void dispose() {
    _sesionAbierta = null;
    _movements = const [];
    _lastCloseResult = null;
  }
}
