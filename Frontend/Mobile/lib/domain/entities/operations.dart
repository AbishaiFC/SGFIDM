// Ticket FL-F1-04 — Modelos de operaciones.
// Specs v2.3 §7.2/§8.2/§9.2/§10.2 · semilla mock FL-F1-01.

typedef MovementCode = String;
typedef TransferCode = String;
typedef SaleCode = String;
typedef CashSessionCode = String;
typedef CashMovementCode = String;
typedef IncomeCode = String;
typedef ExpenseCode = String;

Map<String, dynamic> _map(Object? value) =>
    (value as Map).cast<String, dynamic>();

String _str(Map<String, dynamic> json, String key) => json[key] as String;

String? _optStr(Map<String, dynamic> json, String key) => json[key] as String?;

bool _bool(Map<String, dynamic> json, String key) => json[key] as bool;

int _int(Map<String, dynamic> json, String key) => (json[key] as num).toInt();

num _num(Map<String, dynamic> json, String key) => json[key] as num;

num? _optNum(Map<String, dynamic> json, String key) => json[key] as num?;

T _enumFromJson<T extends Enum>(
  Map<String, dynamic> json,
  String key,
  Map<String, T> values,
) {
  final Object? wireValue = json[key];
  if (wireValue is! String || !values.containsKey(wireValue)) {
    throw FormatException('Invalid "$key" enum value: $wireValue');
  }
  return values[wireValue]!;
}

String _enumToJson<T extends Enum>(T value, Map<String, T> values) => values
    .entries
    .firstWhere((MapEntry<String, T> entry) => entry.value == value)
    .key;

Map<String, dynamic> _auditableJson({
  required String createdAt,
  String? createdBy,
  String? updatedAt,
  String? updatedBy,
}) => <String, dynamic>{
  'createdAt': createdAt,
  'createdBy': createdBy,
  'updatedAt': updatedAt,
  'updatedBy': updatedBy,
};

enum InventoryMovementType {
  entrada,
  salida,
  ajuste,
  venta,
  transferencia,
  conteoFisico,
}

const Map<String, InventoryMovementType> _inventoryMovementTypes =
    <String, InventoryMovementType>{
      'entrada': InventoryMovementType.entrada,
      'salida': InventoryMovementType.salida,
      'ajuste': InventoryMovementType.ajuste,
      'venta': InventoryMovementType.venta,
      'transferencia': InventoryMovementType.transferencia,
      'conteo-fisico': InventoryMovementType.conteoFisico,
    };

enum TransferStatus { pendiente, enTransito, recibida, cancelada, rechazada }

const Map<String, TransferStatus> _transferStatuses = <String, TransferStatus>{
  'pendiente': TransferStatus.pendiente,
  'en-transito': TransferStatus.enTransito,
  'recibida': TransferStatus.recibida,
  'cancelada': TransferStatus.cancelada,
  'rechazada': TransferStatus.rechazada,
};

enum SaleStatus {
  borrador,
  pendiente,
  confirmada,
  pendienteConciliacion,
  cancelada,
  devuelta,
}

const Map<String, SaleStatus> _saleStatuses = <String, SaleStatus>{
  'borrador': SaleStatus.borrador,
  'pendiente': SaleStatus.pendiente,
  'confirmada': SaleStatus.confirmada,
  'pendiente-conciliacion': SaleStatus.pendienteConciliacion,
  'cancelada': SaleStatus.cancelada,
  'devuelta': SaleStatus.devuelta,
};

enum PendingSaleStage { carrito, preparandoPago, pagoEnProcesamiento }

const Map<String, PendingSaleStage> _pendingSaleStages =
    <String, PendingSaleStage>{
      'carrito': PendingSaleStage.carrito,
      'preparando-pago': PendingSaleStage.preparandoPago,
      'pago-en-procesamiento': PendingSaleStage.pagoEnProcesamiento,
    };

enum PendingSaleStatus { recuperable, conciliacion, finalizada, cancelada }

const Map<String, PendingSaleStatus> _pendingSaleStatuses =
    <String, PendingSaleStatus>{
      'recuperable': PendingSaleStatus.recuperable,
      'conciliacion': PendingSaleStatus.conciliacion,
      'finalizada': PendingSaleStatus.finalizada,
      'cancelada': PendingSaleStatus.cancelada,
    };

enum CashSessionStatus {
  abierta,
  huerfana,
  requiereIntervencion,
  pendienteArqueo,
  cerrada,
}

const Map<String, CashSessionStatus> _cashSessionStatuses =
    <String, CashSessionStatus>{
      'abierta': CashSessionStatus.abierta,
      'huérfana': CashSessionStatus.huerfana,
      'requiere-intervencion': CashSessionStatus.requiereIntervencion,
      'pendiente-arqueo': CashSessionStatus.pendienteArqueo,
      'cerrada': CashSessionStatus.cerrada,
    };

enum CashMovementType {
  fondoInicial,
  ventaEfectivo,
  cancelacionEfectivo,
  reembolsoEfectivo,
  entradaManual,
  salidaManual,
  contrario,
}

const Map<String, CashMovementType> _cashMovementTypes =
    <String, CashMovementType>{
      'fondo-inicial': CashMovementType.fondoInicial,
      'venta-efectivo': CashMovementType.ventaEfectivo,
      'cancelacion-efectivo': CashMovementType.cancelacionEfectivo,
      'reembolso-efectivo': CashMovementType.reembolsoEfectivo,
      'entrada-manual': CashMovementType.entradaManual,
      'salida-manual': CashMovementType.salidaManual,
      'contrario': CashMovementType.contrario,
    };

class InventoryMovement {
  const InventoryMovement({
    required this.code,
    required this.productCode,
    required this.branchCode,
    required this.type,
    required this.quantity,
    required this.balanceAfter,
    required this.reason,
    this.note,
    required this.automatic,
    this.referenceCode,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final MovementCode code;
  final String productCode;
  final String branchCode;
  final InventoryMovementType type;
  final int quantity;
  final int balanceAfter;
  final String reason;
  final String? note;
  final bool automatic;
  final String? referenceCode;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory InventoryMovement.fromJson(Map<String, dynamic> json) =>
      InventoryMovement(
        code: _str(json, 'code'),
        productCode: _str(json, 'productCode'),
        branchCode: _str(json, 'branchCode'),
        type: _enumFromJson<InventoryMovementType>(
          json,
          'type',
          _inventoryMovementTypes,
        ),
        quantity: _int(json, 'quantity'),
        balanceAfter: _int(json, 'balanceAfter'),
        reason: _str(json, 'reason'),
        note: _optStr(json, 'note'),
        automatic: _bool(json, 'automatic'),
        referenceCode: _optStr(json, 'referenceCode'),
        createdAt: _str(json, 'createdAt'),
        createdBy: _optStr(json, 'createdBy'),
        updatedAt: _optStr(json, 'updatedAt'),
        updatedBy: _optStr(json, 'updatedBy'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'productCode': productCode,
    'branchCode': branchCode,
    'type': _enumToJson<InventoryMovementType>(type, _inventoryMovementTypes),
    'quantity': quantity,
    'balanceAfter': balanceAfter,
    'reason': reason,
    'note': note,
    'automatic': automatic,
    'referenceCode': referenceCode,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class Transfer {
  const Transfer({
    required this.code,
    required this.productCode,
    required this.originBranchCode,
    required this.destinationBranchCode,
    required this.quantity,
    required this.status,
    this.sentAt,
    this.receivedAt,
    this.receivedQuantity,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final TransferCode code;
  final String productCode;
  final String originBranchCode;
  final String destinationBranchCode;
  final int quantity;
  final TransferStatus status;
  final String? sentAt;
  final String? receivedAt;
  final int? receivedQuantity;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory Transfer.fromJson(Map<String, dynamic> json) => Transfer(
    code: _str(json, 'code'),
    productCode: _str(json, 'productCode'),
    originBranchCode: _str(json, 'originBranchCode'),
    destinationBranchCode: _str(json, 'destinationBranchCode'),
    quantity: _int(json, 'quantity'),
    status: _enumFromJson<TransferStatus>(json, 'status', _transferStatuses),
    sentAt: _optStr(json, 'sentAt'),
    receivedAt: _optStr(json, 'receivedAt'),
    receivedQuantity: json['receivedQuantity'] == null
        ? null
        : _int(json, 'receivedQuantity'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'productCode': productCode,
    'originBranchCode': originBranchCode,
    'destinationBranchCode': destinationBranchCode,
    'quantity': quantity,
    'status': _enumToJson<TransferStatus>(status, _transferStatuses),
    'sentAt': sentAt,
    'receivedAt': receivedAt,
    'receivedQuantity': receivedQuantity,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class SaleLine {
  const SaleLine({
    required this.productCode,
    required this.quantity,
    required this.unitPrice,
    this.unitCost,
    required this.discount,
    required this.subtotal,
    this.reintegrateOnReturn,
  });

  final String productCode;
  final int quantity;
  final num unitPrice;
  final num? unitCost;
  final num discount;
  final num subtotal;
  final bool? reintegrateOnReturn;

  factory SaleLine.fromJson(Map<String, dynamic> json) => SaleLine(
    productCode: _str(json, 'productCode'),
    quantity: _int(json, 'quantity'),
    unitPrice: _num(json, 'unitPrice'),
    unitCost: _optNum(json, 'unitCost'),
    discount: _num(json, 'discount'),
    subtotal: _num(json, 'subtotal'),
    reintegrateOnReturn: json['reintegrateOnReturn'] as bool?,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'productCode': productCode,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'unitCost': unitCost,
    'discount': discount,
    'subtotal': subtotal,
    'reintegrateOnReturn': reintegrateOnReturn,
  };
}

class Sale {
  const Sale({
    required this.code,
    required this.branchCode,
    required this.cashierCode,
    this.terminalCode,
    required this.lines,
    required this.globalDiscount,
    required this.paymentMethodCode,
    this.paymentTransactionId,
    this.customerName,
    required this.total,
    required this.status,
    this.confirmedAt,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final SaleCode code;
  final String branchCode;
  final String cashierCode;
  final String? terminalCode;
  final List<SaleLine> lines;
  final num globalDiscount;
  final String paymentMethodCode;
  final String? paymentTransactionId;
  final String? customerName;
  final num total;
  final SaleStatus status;
  final String? confirmedAt;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    code: _str(json, 'code'),
    branchCode: _str(json, 'branchCode'),
    cashierCode: _str(json, 'cashierCode'),
    terminalCode: _optStr(json, 'terminalCode'),
    lines: (json['lines'] as List<dynamic>)
        .map((dynamic line) => SaleLine.fromJson(_map(line)))
        .toList(),
    globalDiscount: _num(json, 'globalDiscount'),
    paymentMethodCode: _str(json, 'paymentMethodCode'),
    paymentTransactionId: _optStr(json, 'paymentTransactionId'),
    customerName: _optStr(json, 'customerName'),
    total: _num(json, 'total'),
    status: _enumFromJson<SaleStatus>(json, 'status', _saleStatuses),
    confirmedAt: _optStr(json, 'confirmedAt'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'branchCode': branchCode,
    'cashierCode': cashierCode,
    'terminalCode': terminalCode,
    'lines': lines.map((SaleLine line) => line.toJson()).toList(),
    'globalDiscount': globalDiscount,
    'paymentMethodCode': paymentMethodCode,
    'paymentTransactionId': paymentTransactionId,
    'customerName': customerName,
    'total': total,
    'status': _enumToJson<SaleStatus>(status, _saleStatuses),
    'confirmedAt': confirmedAt,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class PendingSaleOperation {
  const PendingSaleOperation({
    required this.code,
    required this.ownerCode,
    required this.terminalCode,
    required this.branchCode,
    required this.lines,
    required this.globalDiscount,
    required this.total,
    this.paymentMethodCode,
    this.paymentTransactionId,
    required this.stage,
    required this.status,
    required this.lastModifiedAt,
  });

  final String code;
  final String ownerCode;
  final String terminalCode;
  final String branchCode;
  final List<SaleLine> lines;
  final num globalDiscount;
  final num total;
  final String? paymentMethodCode;
  final String? paymentTransactionId;
  final PendingSaleStage stage;
  final PendingSaleStatus status;
  final String lastModifiedAt;

  factory PendingSaleOperation.fromJson(Map<String, dynamic> json) =>
      PendingSaleOperation(
        code: _str(json, 'code'),
        ownerCode: _str(json, 'ownerCode'),
        terminalCode: _str(json, 'terminalCode'),
        branchCode: _str(json, 'branchCode'),
        lines: (json['lines'] as List<dynamic>)
            .map((dynamic line) => SaleLine.fromJson(_map(line)))
            .toList(),
        globalDiscount: _num(json, 'globalDiscount'),
        total: _num(json, 'total'),
        paymentMethodCode: _optStr(json, 'paymentMethodCode'),
        paymentTransactionId: _optStr(json, 'paymentTransactionId'),
        stage: _enumFromJson<PendingSaleStage>(
          json,
          'stage',
          _pendingSaleStages,
        ),
        status: _enumFromJson<PendingSaleStatus>(
          json,
          'status',
          _pendingSaleStatuses,
        ),
        lastModifiedAt: _str(json, 'lastModifiedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'ownerCode': ownerCode,
    'terminalCode': terminalCode,
    'branchCode': branchCode,
    'lines': lines.map((SaleLine line) => line.toJson()).toList(),
    'globalDiscount': globalDiscount,
    'total': total,
    'paymentMethodCode': paymentMethodCode,
    'paymentTransactionId': paymentTransactionId,
    'stage': _enumToJson<PendingSaleStage>(stage, _pendingSaleStages),
    'status': _enumToJson<PendingSaleStatus>(status, _pendingSaleStatuses),
    'lastModifiedAt': lastModifiedAt,
  };
}

class CashSession {
  const CashSession({
    required this.code,
    required this.employeeCode,
    required this.branchCode,
    required this.openedAt,
    required this.initialFund,
    required this.status,
    this.orphanedAt,
    this.interventionRequiredAt,
    this.closedAt,
    this.expectedCash,
    this.countedCash,
    this.difference,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final CashSessionCode code;
  final String employeeCode;
  final String branchCode;
  final String openedAt;
  final num initialFund;
  final CashSessionStatus status;
  final String? orphanedAt;
  final String? interventionRequiredAt;
  final String? closedAt;
  final num? expectedCash;
  final num? countedCash;
  final num? difference;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory CashSession.fromJson(Map<String, dynamic> json) => CashSession(
    code: _str(json, 'code'),
    employeeCode: _str(json, 'employeeCode'),
    branchCode: _str(json, 'branchCode'),
    openedAt: _str(json, 'openedAt'),
    initialFund: _num(json, 'initialFund'),
    status: _enumFromJson<CashSessionStatus>(
      json,
      'status',
      _cashSessionStatuses,
    ),
    orphanedAt: _optStr(json, 'orphanedAt'),
    interventionRequiredAt: _optStr(json, 'interventionRequiredAt'),
    closedAt: _optStr(json, 'closedAt'),
    expectedCash: _optNum(json, 'expectedCash'),
    countedCash: _optNum(json, 'countedCash'),
    difference: _optNum(json, 'difference'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'employeeCode': employeeCode,
    'branchCode': branchCode,
    'openedAt': openedAt,
    'initialFund': initialFund,
    'status': _enumToJson<CashSessionStatus>(status, _cashSessionStatuses),
    'orphanedAt': orphanedAt,
    'interventionRequiredAt': interventionRequiredAt,
    'closedAt': closedAt,
    'expectedCash': expectedCash,
    'countedCash': countedCash,
    'difference': difference,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class CashMovement {
  const CashMovement({
    required this.code,
    required this.cashSessionCode,
    required this.type,
    required this.amount,
    this.reason,
    this.note,
    this.reversesCode,
    required this.affectsPhysicalCash,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final CashMovementCode code;
  final CashSessionCode cashSessionCode;
  final CashMovementType type;
  final num amount;
  final String? reason;
  final String? note;
  final CashMovementCode? reversesCode;
  final bool affectsPhysicalCash;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory CashMovement.fromJson(Map<String, dynamic> json) => CashMovement(
    code: _str(json, 'code'),
    cashSessionCode: _str(json, 'cashSessionCode'),
    type: _enumFromJson<CashMovementType>(json, 'type', _cashMovementTypes),
    amount: _num(json, 'amount'),
    reason: _optStr(json, 'reason'),
    note: _optStr(json, 'note'),
    reversesCode: _optStr(json, 'reversesCode'),
    affectsPhysicalCash: _bool(json, 'affectsPhysicalCash'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'cashSessionCode': cashSessionCode,
    'type': _enumToJson<CashMovementType>(type, _cashMovementTypes),
    'amount': amount,
    'reason': reason,
    'note': note,
    'reversesCode': reversesCode,
    'affectsPhysicalCash': affectsPhysicalCash,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class CashAudit {
  const CashAudit({
    required this.cashSessionCode,
    required this.responsibleCode,
    required this.ownerEmployeeCode,
    required this.reason,
    required this.expectedCash,
    required this.countedCash,
    required this.difference,
    required this.auditedAt,
  });

  final CashSessionCode cashSessionCode;
  final String responsibleCode;
  final String ownerEmployeeCode;
  final String reason;
  final num expectedCash;
  final num countedCash;
  final num difference;
  final String auditedAt;

  factory CashAudit.fromJson(Map<String, dynamic> json) => CashAudit(
    cashSessionCode: _str(json, 'cashSessionCode'),
    responsibleCode: _str(json, 'responsibleCode'),
    ownerEmployeeCode: _str(json, 'ownerEmployeeCode'),
    reason: _str(json, 'reason'),
    expectedCash: _num(json, 'expectedCash'),
    countedCash: _num(json, 'countedCash'),
    difference: _num(json, 'difference'),
    auditedAt: _str(json, 'auditedAt'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'cashSessionCode': cashSessionCode,
    'responsibleCode': responsibleCode,
    'ownerEmployeeCode': ownerEmployeeCode,
    'reason': reason,
    'expectedCash': expectedCash,
    'countedCash': countedCash,
    'difference': difference,
    'auditedAt': auditedAt,
  };
}

class Income {
  const Income({
    required this.code,
    required this.branchCode,
    required this.concept,
    required this.amount,
    required this.paymentMethodCode,
    this.categoryCode,
    required this.exceptional,
    this.annulledAt,
    this.annulmentReason,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final IncomeCode code;
  final String branchCode;
  final String concept;
  final num amount;
  final String paymentMethodCode;
  final String? categoryCode;
  final bool exceptional;
  final String? annulledAt;
  final String? annulmentReason;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory Income.fromJson(Map<String, dynamic> json) => Income(
    code: _str(json, 'code'),
    branchCode: _str(json, 'branchCode'),
    concept: _str(json, 'concept'),
    amount: _num(json, 'amount'),
    paymentMethodCode: _str(json, 'paymentMethodCode'),
    categoryCode: _optStr(json, 'categoryCode'),
    exceptional: _bool(json, 'exceptional'),
    annulledAt: _optStr(json, 'annulledAt'),
    annulmentReason: _optStr(json, 'annulmentReason'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'branchCode': branchCode,
    'concept': concept,
    'amount': amount,
    'paymentMethodCode': paymentMethodCode,
    'categoryCode': categoryCode,
    'exceptional': exceptional,
    'annulledAt': annulledAt,
    'annulmentReason': annulmentReason,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class Expense {
  const Expense({
    required this.code,
    required this.branchCode,
    required this.concept,
    required this.amount,
    required this.paymentMethodCode,
    this.categoryCode,
    this.cashSessionCode,
    required this.linkedToCash,
    this.annulledAt,
    this.annulmentReason,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  final ExpenseCode code;
  final String branchCode;
  final String concept;
  final num amount;
  final String paymentMethodCode;
  final String? categoryCode;
  final CashSessionCode? cashSessionCode;
  final bool linkedToCash;
  final String? annulledAt;
  final String? annulmentReason;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    code: _str(json, 'code'),
    branchCode: _str(json, 'branchCode'),
    concept: _str(json, 'concept'),
    amount: _num(json, 'amount'),
    paymentMethodCode: _str(json, 'paymentMethodCode'),
    categoryCode: _optStr(json, 'categoryCode'),
    cashSessionCode: _optStr(json, 'cashSessionCode'),
    linkedToCash: _bool(json, 'linkedToCash'),
    annulledAt: _optStr(json, 'annulledAt'),
    annulmentReason: _optStr(json, 'annulmentReason'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'branchCode': branchCode,
    'concept': concept,
    'amount': amount,
    'paymentMethodCode': paymentMethodCode,
    'categoryCode': categoryCode,
    'cashSessionCode': cashSessionCode,
    'linkedToCash': linkedToCash,
    'annulledAt': annulledAt,
    'annulmentReason': annulmentReason,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

class FinanceSummary {
  const FinanceSummary({
    required this.commercialIncome,
    required this.cogs,
    required this.grossProfit,
    required this.grossProfitEstimated,
    required this.netProfit,
    required this.cashFlow,
  });

  final num commercialIncome;
  final num cogs;
  final num grossProfit;
  final bool grossProfitEstimated;
  final num netProfit;
  final num cashFlow;

  factory FinanceSummary.fromJson(Map<String, dynamic> json) => FinanceSummary(
    commercialIncome: _num(json, 'commercialIncome'),
    cogs: _num(json, 'cogs'),
    grossProfit: _num(json, 'grossProfit'),
    grossProfitEstimated: _bool(json, 'grossProfitEstimated'),
    netProfit: _num(json, 'netProfit'),
    cashFlow: _num(json, 'cashFlow'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'commercialIncome': commercialIncome,
    'cogs': cogs,
    'grossProfit': grossProfit,
    'grossProfitEstimated': grossProfitEstimated,
    'netProfit': netProfit,
    'cashFlow': cashFlow,
  };
}
