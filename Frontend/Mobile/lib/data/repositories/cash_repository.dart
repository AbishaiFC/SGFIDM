// Ticket FL-F1-11 — Repositorio de caja.
// Refs: Docs/01-Specs/Specs_v2.3.md §2.5, §9.2;
//       Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5.

import 'package:dio/dio.dart';

import '../../domain/entities/operations.dart';
import '../remote/api_client.dart';

// ---------------------------------------------------------------------------
// Errores tipados
// ---------------------------------------------------------------------------

enum CashErrorCode {
  notFound,
  sessionAlreadyOpen,
  sessionAlreadyClosed,
  sessionNotOpen,
  cannotAutoCloseOrphan,
  movementImmutable,
  auditNoteRequired,
  network,
  server,
  unknown,
}

class CashException implements Exception {
  const CashException({
    required this.code,
    required this.message,
    this.statusCode,
    this.cause,
  });

  final CashErrorCode code;
  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() => 'CashException(${code.name}): $message';
}

// ---------------------------------------------------------------------------
// DTO resultado de cierre
// ---------------------------------------------------------------------------

/// Resultado del cierre de una sesión de caja (§9.2).
class CashCloseResult {
  const CashCloseResult({
    required this.session,
    required this.expectedCash,
    required this.countedCash,
    required this.difference,
    this.differenceReason,
  });

  final CashSession session;

  /// Fórmula oficial §9.2:
  /// fondo_inicial + ventas_efectivo + entradas_manuales
  ///   − cancelaciones_efectivo − reembolsos_efectivo − salidas_manuales
  final num expectedCash;

  final num countedCash;

  /// difference = counted − expected  (§9.2)
  final num difference;

  final String? differenceReason;
}

// ---------------------------------------------------------------------------
// Contrato abstracto
// ---------------------------------------------------------------------------

abstract interface class CashRepository {
  // --- Sesiones ---

  /// Lista sesiones; [status] filtra por estado wire (p.ej. 'abierta').
  Future<List<CashSession>> listSessions({String? status});

  Future<CashSession?> getSession(CashSessionCode code);

  /// Devuelve la sesión abierta del empleado, o null si no tiene ninguna.
  Future<CashSession?> getOpenSession(String employeeCode);

  /// Abre una nueva sesión de caja.
  /// Lanza [CashException.sessionAlreadyOpen] si el empleado ya tiene una.
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  });

  /// Cierra la sesión aplicando la fórmula oficial.
  /// Lanza [CashException.sessionAlreadyClosed] si ya está cerrada.
  Future<CashCloseResult> closeSession({
    required CashSessionCode sessionCode,
    required num countedCash,
    String? differenceReason,
  });

  /// Arqueo y cierre por tercero (§9.2). Requiere nota obligatoria.
  /// Lanza [CashException.auditNoteRequired] si [auditNote] está vacía.
  Future<CashCloseResult> closeSessionByThirdParty({
    required CashSessionCode sessionCode,
    required String responsibleCode,
    required num countedCash,
    required String auditNote,
    String? differenceReason,
  });

  /// Marca la sesión como huérfana (sesión de auth expirada/revocada).
  /// No cierra ni altera el saldo. No lanza error si ya es huérfana.
  Future<CashSession> markOrphan(CashSessionCode sessionCode);

  /// Recupera una sesión huérfana al volver a iniciar sesión.
  /// Pasa el estado a 'abierta' conservando todo el historial.
  Future<CashSession> recoverOrphan(CashSessionCode sessionCode);

  /// Pasa la sesión de huérfana a 'requiere-intervencion' cuando expira el
  /// tiempo de recuperación. Nunca cierra la caja automáticamente (§9.2).
  Future<CashSession> escalateOrphan(CashSessionCode sessionCode);

  // --- Movimientos ---

  Future<List<CashMovement>> listMovements(CashSessionCode sessionCode);

  /// Registra un movimiento manual. Los movimientos son inmutables (§9.2).
  Future<CashMovement> addMovement({
    required CashSessionCode sessionCode,
    required CashMovementType type,
    required num amount,
    String? reason,
    String? note,
  });

  /// Corrección de un movimiento erróneo mediante movimiento contrario (§9.2).
  /// Genera un nuevo movimiento de tipo 'contrario' que referencia al original.
  Future<CashMovement> reverseMovement({
    required CashMovementCode originalCode,
    required String note,
  });

  // --- Cálculo de efectivo esperado ---

  /// Fórmula §9.2:
  /// fondo_inicial + ventas_efectivo + entradas_manuales
  ///   − cancelaciones_efectivo − reembolsos_efectivo − salidas_manuales
  Future<num> computeExpectedCash(CashSessionCode sessionCode);
}

// ---------------------------------------------------------------------------
// Implementación HTTP sobre ApiClient (Dio)
// ---------------------------------------------------------------------------

class HttpCashRepository implements CashRepository {
  HttpCashRepository({required ApiClient apiClient}) : _api = apiClient;

  final ApiClient _api;

  // -------------------------------------------------------------------------
  // Sesiones
  // -------------------------------------------------------------------------

  @override
  Future<List<CashSession>> listSessions({String? status}) => _guard(() async {
    final Response<dynamic> response = await _api.get(
      '/${ApiResources.cashSessions}',
    );
    final Iterable<CashSession> sessions = _asMapList(response.data)
        .map(CashSession.fromJson);
    return status == null
        ? sessions.toList()
        : sessions
              .where((CashSession s) => _statusWire(s.status) == status)
              .toList();
  });

  @override
  Future<CashSession?> getSession(CashSessionCode code) => _guard(() async {
    try {
      final Response<dynamic> response = await _api.get(
        '/${ApiResources.cashSessions}/$code',
      );
      if (response.data == null) return null;
      return CashSession.fromJson(_asMap(response.data));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      rethrow;
    }
  });

  @override
  Future<CashSession?> getOpenSession(String employeeCode) => _guard(() async {
    final List<CashSession> sessions = await listSessions();
    for (final CashSession s in sessions) {
      if (s.employeeCode == employeeCode &&
          s.status == CashSessionStatus.abierta) {
        return s;
      }
    }
    return null;
  });

  @override
  Future<CashSession> openSession({
    required String employeeCode,
    required String branchCode,
    num initialFund = 0,
    String? terminalCode,
  }) => _guard(() async {
    // Un solo empleado, una sola sesión abierta (§9.2).
    final CashSession? existing = await getOpenSession(employeeCode);
    if (existing != null) {
      throw CashException(
        code: CashErrorCode.sessionAlreadyOpen,
        message:
            'El empleado $employeeCode ya tiene una sesión de caja abierta '
            '(${existing.code}).',
      );
    }

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> sessionResponse = await _api.post(
      '/${ApiResources.cashSessions}',
      data: <String, dynamic>{
        'employeeCode': employeeCode,
        'branchCode': branchCode,
        'openedAt': now,
        'initialFund': initialFund,
        'status': 'abierta',
        'createdAt': now,
        'terminalCode': terminalCode,
      },
    );
    final CashSession session = CashSession.fromJson(
      _asMap(sessionResponse.data),
    );

    // Registra el fondo inicial como movimiento automático (§9.2).
    if (initialFund > 0) {
      await _api.post(
        '/${ApiResources.cashMovements}',
        data: <String, dynamic>{
          'cashSessionCode': session.code,
          'type': 'fondo-inicial',
          'amount': initialFund,
          'affectsPhysicalCash': true,
          'createdAt': now,
        },
      );
    }

    return session;
  });

  @override
  Future<CashCloseResult> closeSession({
    required CashSessionCode sessionCode,
    required num countedCash,
    String? differenceReason,
  }) => _guard(() async {
    final CashSession session = await _requireSession(sessionCode);
    _assertNotClosed(session);

    final num expected = await computeExpectedCash(sessionCode);
    final num difference = countedCash - expected;

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.cashSessions}/$sessionCode',
      data: <String, dynamic>{
        'status': 'cerrada',
        'closedAt': now,
        'expectedCash': expected,
        'countedCash': countedCash,
        'difference': difference,
        'updatedAt': now,
        'differenceReason': differenceReason,
      },
    );
    final CashSession closed = CashSession.fromJson(_asMap(response.data));

    return CashCloseResult(
      session: closed,
      expectedCash: expected,
      countedCash: countedCash,
      difference: difference,
      differenceReason: differenceReason,
    );
  });

  @override
  Future<CashCloseResult> closeSessionByThirdParty({
    required CashSessionCode sessionCode,
    required String responsibleCode,
    required num countedCash,
    required String auditNote,
    String? differenceReason,
  }) => _guard(() async {
    // Nota obligatoria en cierre por tercero (§9.2).
    if (auditNote.trim().isEmpty) {
      throw const CashException(
        code: CashErrorCode.auditNoteRequired,
        message:
            'El cierre por tercero requiere una nota de auditoría obligatoria.',
      );
    }

    final CashSession session = await _requireSession(sessionCode);
    _assertNotClosed(session);

    final num expected = await computeExpectedCash(sessionCode);
    final num difference = countedCash - expected;
    final String now = DateTime.now().toUtc().toIso8601String();

    final Response<dynamic> response = await _api.patch(
      '/${ApiResources.cashSessions}/$sessionCode',
      data: <String, dynamic>{
        'status': 'cerrada',
        'closedAt': now,
        'expectedCash': expected,
        'countedCash': countedCash,
        'difference': difference,
        'updatedAt': now,
        'differenceReason': differenceReason,
        'closedByThirdParty': true,
        'thirdPartyResponsibleCode': responsibleCode,
        'thirdPartyAuditNote': auditNote.trim(),
      },
    );
    final CashSession closed = CashSession.fromJson(_asMap(response.data));

    return CashCloseResult(
      session: closed,
      expectedCash: expected,
      countedCash: countedCash,
      difference: difference,
      differenceReason: differenceReason,
    );
  });

  @override
  Future<CashSession> markOrphan(CashSessionCode sessionCode) =>
      _guard(() async {
        final CashSession session = await _requireSession(sessionCode);
        // Idempotente: si ya es huérfana no hace nada.
        if (session.status == CashSessionStatus.huerfana) return session;
        _assertNotClosed(session);

        final String now = DateTime.now().toUtc().toIso8601String();
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.cashSessions}/$sessionCode',
          data: <String, dynamic>{
            'status': 'huérfana',
            'orphanedAt': now,
            'updatedAt': now,
          },
        );
        return CashSession.fromJson(_asMap(response.data));
      });

  @override
  Future<CashSession> recoverOrphan(CashSessionCode sessionCode) =>
      _guard(() async {
        final String now = DateTime.now().toUtc().toIso8601String();
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.cashSessions}/$sessionCode',
          data: <String, dynamic>{'status': 'abierta', 'updatedAt': now},
        );
        return CashSession.fromJson(_asMap(response.data));
      });

  @override
  Future<CashSession> escalateOrphan(CashSessionCode sessionCode) =>
      _guard(() async {
        // R7 §9.2: el vencimiento NO cierra la caja; la pasa a requiere-intervencion.
        final String now = DateTime.now().toUtc().toIso8601String();
        final Response<dynamic> response = await _api.patch(
          '/${ApiResources.cashSessions}/$sessionCode',
          data: <String, dynamic>{
            'status': 'requiere-intervencion',
            'interventionRequiredAt': now,
            'updatedAt': now,
          },
        );
        return CashSession.fromJson(_asMap(response.data));
      });

  // -------------------------------------------------------------------------
  // Movimientos
  // -------------------------------------------------------------------------

  @override
  Future<List<CashMovement>> listMovements(CashSessionCode sessionCode) =>
      _guard(() async {
        final Response<dynamic> response = await _api.get(
          '/${ApiResources.cashMovements}',
        );
        return _asMapList(response.data)
            .map(CashMovement.fromJson)
            .where((CashMovement m) => m.cashSessionCode == sessionCode)
            .toList();
      });

  @override
  Future<CashMovement> addMovement({
    required CashSessionCode sessionCode,
    required CashMovementType type,
    required num amount,
    String? reason,
    String? note,
  }) => _guard(() async {
    // Movimientos solo en sesiones abiertas.
    final CashSession session = await _requireSession(sessionCode);
    if (session.status != CashSessionStatus.abierta) {
      throw CashException(
        code: CashErrorCode.sessionNotOpen,
        message:
            'Solo se pueden registrar movimientos en sesiones abiertas. '
            'Estado actual: ${_statusWire(session.status)}.',
      );
    }

    final String now = DateTime.now().toUtc().toIso8601String();
    final Response<dynamic> response = await _api.post(
      '/${ApiResources.cashMovements}',
      data: <String, dynamic>{
        'cashSessionCode': sessionCode,
        'type': _movementTypeWire(type),
        'amount': amount,
        'reason': reason,
        'note': note,
        'affectsPhysicalCash': _affectsPhysicalCash(type),
        'createdAt': now,
      },
    );
    return CashMovement.fromJson(_asMap(response.data));
  });

  @override
  Future<CashMovement> reverseMovement({
    required CashMovementCode originalCode,
    required String note,
  }) => _guard(() async {
    // Localizar el movimiento original para obtener sesión y monto.
    final Response<dynamic> listResponse = await _api.get(
      '/${ApiResources.cashMovements}',
    );
    final List<Map<String, dynamic>> all = _asMapList(listResponse.data);
    Map<String, dynamic>? originalRaw;
    for (final Map<String, dynamic> m in all) {
      if (m['code'] == originalCode) {
        originalRaw = m;
        break;
      }
    }
    if (originalRaw == null) {
      throw CashException(
        code: CashErrorCode.notFound,
        message: 'Movimiento $originalCode no encontrado.',
      );
    }

    final CashMovement original = CashMovement.fromJson(originalRaw);
    final String now = DateTime.now().toUtc().toIso8601String();

    final Response<dynamic> response = await _api.post(
      '/${ApiResources.cashMovements}',
      data: <String, dynamic>{
        'cashSessionCode': original.cashSessionCode,
        'type': 'contrario',
        'amount': original.amount,
        'note': note.trim(),
        'reversesCode': originalCode,
        'affectsPhysicalCash': original.affectsPhysicalCash,
        'createdAt': now,
      },
    );
    return CashMovement.fromJson(_asMap(response.data));
  });

  // -------------------------------------------------------------------------
  // Cálculo de efectivo esperado (fórmula §9.2)
  // -------------------------------------------------------------------------

  @override
  Future<num> computeExpectedCash(CashSessionCode sessionCode) =>
      _guard(() async {
        final CashSession session = await _requireSession(sessionCode);
        final List<CashMovement> movements = await listMovements(sessionCode);

        // Fórmula §9.2:
        // fondo_inicial
        // + ventas_efectivo
        // + entradas_manuales
        // − cancelaciones_efectivo
        // − reembolsos_efectivo
        // − salidas_manuales
        //
        // Los movimientos de tipo 'contrario' invierten el signo de su par.
        // Los movimientos que no afectan caja física no se computan.

        num expected = session.initialFund;

        for (final CashMovement m in movements) {
          if (!m.affectsPhysicalCash) continue;

          switch (m.type) {
            case CashMovementType.fondoInicial:
              // Ya está en initialFund; evitar doble suma.
              break;
            case CashMovementType.ventaEfectivo:
            case CashMovementType.entradaManual:
              expected += m.amount;
            case CashMovementType.cancelacionEfectivo:
            case CashMovementType.reembolsoEfectivo:
            case CashMovementType.salidaManual:
              expected -= m.amount;
            case CashMovementType.contrario:
              // Un movimiento contrario invierte el efecto del original.
              // Buscamos el movimiento que revierte para aplicar signo opuesto.
              if (m.reversesCode != null) {
                final CashMovement? original = movements
                    .where((CashMovement o) => o.code == m.reversesCode)
                    .firstOrNull;
                if (original != null && original.affectsPhysicalCash) {
                  switch (original.type) {
                    case CashMovementType.ventaEfectivo:
                    case CashMovementType.entradaManual:
                      expected -= m.amount; // deshace la entrada
                    case CashMovementType.cancelacionEfectivo:
                    case CashMovementType.reembolsoEfectivo:
                    case CashMovementType.salidaManual:
                      expected += m.amount; // deshace la salida
                    default:
                      break;
                  }
                }
              }
          }
        }

        return expected;
      });

  // -------------------------------------------------------------------------
  // Helpers privados
  // -------------------------------------------------------------------------

  Future<CashSession> _requireSession(CashSessionCode code) async {
    final CashSession? session = await getSession(code);
    if (session == null) {
      throw CashException(
        code: CashErrorCode.notFound,
        message: 'Sesión de caja $code no encontrada.',
      );
    }
    return session;
  }

  void _assertNotClosed(CashSession session) {
    if (session.status == CashSessionStatus.cerrada) {
      throw CashException(
        code: CashErrorCode.sessionAlreadyClosed,
        message: 'La sesión ${session.code} ya está cerrada y es inmutable.',
      );
    }
  }

  static String _statusWire(CashSessionStatus status) {
    switch (status) {
      case CashSessionStatus.abierta:
        return 'abierta';
      case CashSessionStatus.huerfana:
        return 'huérfana';
      case CashSessionStatus.requiereIntervencion:
        return 'requiere-intervencion';
      case CashSessionStatus.pendienteArqueo:
        return 'pendiente-arqueo';
      case CashSessionStatus.cerrada:
        return 'cerrada';
    }
  }

  static String _movementTypeWire(CashMovementType type) {
    switch (type) {
      case CashMovementType.fondoInicial:
        return 'fondo-inicial';
      case CashMovementType.ventaEfectivo:
        return 'venta-efectivo';
      case CashMovementType.cancelacionEfectivo:
        return 'cancelacion-efectivo';
      case CashMovementType.reembolsoEfectivo:
        return 'reembolso-efectivo';
      case CashMovementType.entradaManual:
        return 'entrada-manual';
      case CashMovementType.salidaManual:
        return 'salida-manual';
      case CashMovementType.contrario:
        return 'contrario';
    }
  }

  /// Solo los tipos que afectan el saldo físico de caja (§9.2).
  static bool _affectsPhysicalCash(CashMovementType type) {
    switch (type) {
      case CashMovementType.fondoInicial:
      case CashMovementType.ventaEfectivo:
      case CashMovementType.cancelacionEfectivo:
      case CashMovementType.reembolsoEfectivo:
      case CashMovementType.entradaManual:
      case CashMovementType.salidaManual:
      case CashMovementType.contrario:
        return true;
    }
  }

  Map<String, dynamic> _asMap(Object? data) {
    if (data is Map) return data.cast<String, dynamic>();
    throw const CashException(
      code: CashErrorCode.server,
      message: 'Respuesta de caja inválida.',
    );
  }

  List<Map<String, dynamic>> _asMapList(Object? data) {
    if (data is List) {
      return data
          .map((dynamic item) => (item as Map).cast<String, dynamic>())
          .toList();
    }
    throw const CashException(
      code: CashErrorCode.server,
      message: 'Lista de caja inválida.',
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on CashException {
      rethrow;
    } on DioException catch (error) {
      throw _mapDioError(error);
    } catch (error) {
      throw CashException(
        code: CashErrorCode.unknown,
        message: error.toString(),
        cause: error,
      );
    }
  }

  CashException _mapDioError(DioException error) {
    final int? status = error.response?.statusCode;
    final Object? data = error.response?.data;
    final String message = (data is Map && data['message'] is String)
        ? data['message'] as String
        : (error.message ?? 'Error en repositorio de caja');

    if (status == 404) {
      return CashException(
        code: CashErrorCode.notFound,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (status != null && status >= 500) {
      return CashException(
        code: CashErrorCode.server,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return CashException(
        code: CashErrorCode.network,
        message: message,
        statusCode: status,
        cause: error,
      );
    }
    return CashException(
      code: CashErrorCode.unknown,
      message: message,
      statusCode: status,
      cause: error,
    );
  }
}
