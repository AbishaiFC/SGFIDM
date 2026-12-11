// Ticket FL-F1-20 — ViewModel del POS.
// Refs: Docs/01-Specs/Specs_v2.3.md §8.2; Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md §5

import 'dart:async';

import 'package:sgfidm_mobile/data/repositories/sales_repository.dart';
import 'package:sgfidm_mobile/domain/entities/identity.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart';
import 'package:sgfidm_mobile/domain/usecases/cash_vs_commercial.dart'
    as cash_policy;
import 'package:sgfidm_mobile/domain/usecases/pos_lock_policy.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';

class PosViewModel {
  PosViewModel(this._salesRepository, this._session);

  final SalesRepository _salesRepository;
  final SessionViewModel _session;

  List<CartLine> _lines = const [];
  num _globalDiscount = 0;
  String? _cashierCode;
  String? _paymentMethodCode;
  bool _paymentGeneratesCash = true;
  Timer? _autoCloseTimer;
  DateTime? _lastActivityAt;
  int _failedPinAttempts = 0;
  bool _terminalLocked = false;

  static const PosLockPolicy _lockPolicy = PosLockPolicy();

  List<CartLine> get lines => List.unmodifiable(_lines);

  num get subtotal => _lines.fold<num>(0, (num acc, CartLine l) => acc + l.subtotal);

  num get globalDiscount => _globalDiscount;

  num get total => subtotal - _globalDiscount;

  int get itemCount => _lines.fold<int>(0, (int acc, CartLine l) => acc + l.quantity);

  bool get isEmpty => _lines.isEmpty;

  String? get branchCode => _session.activeBranch;

  String? get cashierCode => _cashierCode;

  String? get paymentMethodCode => _paymentMethodCode;

  bool get paymentGeneratesCash => _paymentGeneratesCash;

  /// B3: el cajero solo ve sus propias ventas; el admin ve todas.
  bool get canViewAllSales => _session.can(PermissionKeys.salesViewAll);

  /// B3: filtro propio cuando no se puede ver todo.
  bool get usesOwnFilter => !canViewAllSales;

  bool get autoCloseTimerActive => _autoCloseTimer?.isActive ?? false;

  /// FL-F5-05: la terminal está bloqueada por inactividad o lockout.
  bool get isTerminalLocked => _terminalLocked;

  /// Intentos de PIN fallidos acumulados en el bloqueo actual.
  int get failedPinAttempts => _failedPinAttempts;

  /// True cuando los intentos fallidos alcanzan el máximo (requiere
  /// reapertura por supervisor, ver [resetTerminalLockout]).
  bool get isPinLockedOut => _lockPolicy.isLockedOut(_failedPinAttempts);

  /// Registra actividad real en la terminal (interacción o reanudación
  /// del ciclo de vida Android). Alimenta el bloqueo por inactividad.
  void registerActivity(DateTime now) => _lastActivityAt = now;

  /// Evalúa el bloqueo por inactividad a [now]; bloquea si la última
  /// actividad supera el timeout de la política. Devuelve el estado.
  bool checkIdleLock(DateTime now) {
    final last = _lastActivityAt;
    if (last != null && _lockPolicy.shouldLockFor(now.difference(last))) {
      _terminalLocked = true;
    }
    return _terminalLocked;
  }

  /// Intenta desbloquear con PIN. El PIN nunca inicia sesión: solo
  /// desbloquea una terminal ya autenticada. Un PIN incorrecto (o con
  /// formato inválido) incrementa los intentos; al quinto hay lockout y
  /// ni el PIN correcto desbloquea hasta [resetTerminalLockout].
  bool unlockTerminal(
    String pin, {
    required bool Function(String pin) verifyPin,
    required DateTime now,
  }) {
    if (!_terminalLocked || isPinLockedOut) return false;
    if (!_lockPolicy.isValidPin(pin) || !verifyPin(pin)) {
      _failedPinAttempts++;
      return false;
    }
    _terminalLocked = false;
    _failedPinAttempts = 0;
    _lastActivityAt = now;
    return true;
  }

  /// Reapertura por supervisor tras un lockout de PIN. Si se indica
  /// [now], la actividad se reinicia en ese instante; sin él, la
  /// inactividad acumulada puede volver a bloquear al evaluar.
  void resetTerminalLockout({DateTime? now}) {
    _failedPinAttempts = 0;
    _terminalLocked = false;
    if (now != null) _lastActivityAt = now;
  }

  void setCashierCode(String code) => _cashierCode = code;

  void addLine(CartLine line) {
    final existing = _lines.indexWhere((CartLine l) => l.productCode == line.productCode);
    if (existing >= 0) {
      _lines = <CartLine>[
        ..._lines.sublist(0, existing),
        CartLine(
          productCode: line.productCode,
          quantity: _lines[existing].quantity + line.quantity,
          frozenUnitPrice: line.frozenUnitPrice,
          frozenUnitCost: line.frozenUnitCost,
          discount: line.discount,
        ),
        ..._lines.sublist(existing + 1),
      ];
    } else {
      _lines = <CartLine>[..._lines, line];
    }
  }

  void removeLine(String productCode) {
    _lines = _lines.where((CartLine l) => l.productCode != productCode).toList();
  }

  void updateQuantity(String productCode, int quantity) {
    if (quantity <= 0) {
      removeLine(productCode);
      return;
    }
    _lines = _lines.map((CartLine l) {
      if (l.productCode == productCode) {
        return CartLine(
          productCode: l.productCode,
          quantity: quantity,
          frozenUnitPrice: l.frozenUnitPrice,
          frozenUnitCost: l.frozenUnitCost,
          discount: l.discount,
        );
      }
      return l;
    }).toList();
  }

  void setGlobalDiscount(num discount) => _globalDiscount = discount;

  void setPaymentMethod(String? code, {bool generatesCash = true}) {
    _paymentMethodCode = code;
    _paymentGeneratesCash = generatesCash;
  }

  /// Fija el método por su clase (FL-F5-06): solo el efectivo genera
  /// flujo de caja; tarjeta/transferencia son ingreso comercial sin
  /// suma al saldo físico.
  void setPaymentMethodKind(cash_policy.PaymentMethod kind, {String? code}) {
    setPaymentMethod(
      code ?? kind.name,
      generatesCash:
          const cash_policy.CashVsCommercial().isCashFlow(kind),
    );
  }

  void clear() {
    _lines = const [];
    _globalDiscount = 0;
    _paymentMethodCode = null;
    _paymentGeneratesCash = true;
    cancelAutoCloseTimer();
  }

  void startAutoCloseTimer({Duration duration = const Duration(seconds: 3)}) {
    cancelAutoCloseTimer();
    _autoCloseTimer = Timer(duration, () {});
  }

  void cancelAutoCloseTimer() {
    _autoCloseTimer?.cancel();
    _autoCloseTimer = null;
  }

  Future<Sale> confirmSale({
    required String terminalCode,
    String? customerName,
  }) async {
    if (_lines.isEmpty) {
      throw const SaleException(
        code: SaleErrorCode.emptyLines,
        message: 'No se puede crear una venta sin líneas.',
      );
    }
    if (_cashierCode == null) {
      throw const SaleException(
        code: SaleErrorCode.notFound,
        message: 'Código de cajero no configurado.',
      );
    }
    if (_session.activeBranch == null) {
      throw const SaleException(
        code: SaleErrorCode.notFound,
        message: 'Sucursal no configurada.',
      );
    }

    cancelAutoCloseTimer();

    return _salesRepository.createSale(
      branchCode: _session.activeBranch!,
      cashierCode: _cashierCode!,
      lines: _lines,
      paymentMethodCode: _paymentMethodCode ?? '',
      globalDiscount: _globalDiscount,
      terminalCode: terminalCode,
      customerName: customerName,
    );
  }

  Future<PendingSaleOperation> savePending({
    required String terminalCode,
    required String ownerCode,
    required String branchCode,
    num globalDiscount = 0,
    PendingSaleStage stage = PendingSaleStage.carrito,
  }) async {
    cancelAutoCloseTimer();
    return _salesRepository.savePendingOperation(
      ownerCode: ownerCode,
      terminalCode: terminalCode,
      branchCode: branchCode,
      lines: _lines,
      globalDiscount: globalDiscount,
      paymentMethodCode: _paymentMethodCode,
      stage: stage,
    );
  }

  Future<PendingSaleOperation?> loadPending(String terminalCode) async {
    return _salesRepository.getPendingOperation(terminalCode);
  }

  Future<PendingSaleOperation> finalizePending(String code) async {
    cancelAutoCloseTimer();
    return _salesRepository.finalizePendingOperation(code);
  }

  Future<PendingSaleOperation> cancelPending(String code) async {
    cancelAutoCloseTimer();
    return _salesRepository.cancelPendingOperation(code);
  }

  void dispose() {
    cancelAutoCloseTimer();
  }
}
