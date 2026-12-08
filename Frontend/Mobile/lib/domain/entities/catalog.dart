// Ticket FL-F1-03 — Modelos de organización y catálogo.
// Specs v2.3 §1.6/§4.2/§6.2/§13.2 · auditoría §4 · base Android 360 × 800 dp.

typedef BranchCode = String;
typedef ProductCode = String;
typedef CategoryCode = String;

// ---------------------------------------------------------------------------
// Helpers de serialización
// ---------------------------------------------------------------------------

Map<String, dynamic> _map(Object? value) => (value as Map).cast<String, dynamic>();

String _str(Map<String, dynamic> json, String key) => json[key] as String;

String? _optStr(Map<String, dynamic> json, String key) => json[key] as String?;

bool _bool(Map<String, dynamic> json, String key) => json[key] as bool;

int _int(Map<String, dynamic> json, String key) => (json[key] as num).toInt();

num _num(Map<String, dynamic> json, String key) => json[key] as num;

num? _optNum(Map<String, dynamic> json, String key) => json[key] as num?;

List<String> _strList(Map<String, dynamic> json, String key) =>
    (json[key] as List<dynamic>? ?? <dynamic>[]).cast<String>();

Map<String, num> _numMap(Map<String, dynamic> json, String key) =>
    (_map(json[key] ?? <String, dynamic>{})).map<String, num>(
      (String k, dynamic v) => MapEntry<String, num>(k, v as num),
    );

T _enum<T extends Enum>(Map<String, dynamic> json, String key, List<T> values) =>
    values.firstWhere((T v) => v.name == json[key], orElse: () => values.first);

// ---------------------------------------------------------------------------
// Valores constantes cuyo wire format no es un identificador Dart válido
// ---------------------------------------------------------------------------

abstract final class ReceiptFormats {
  static const String thermal80 = 'thermal-80';
  static const String thermal58 = 'thermal-58';
  static const String a4 = 'a4';
}

abstract final class StockStates {
  static const String conStock = 'Con stock';
  static const String bajoStock = 'Bajo stock';
  static const String agotado = 'Agotado';
  static const String sinAlerta = 'Sin alerta';
}

enum BusinessState { pendingConfig, pendingFirstSale, operational }

enum PriceHistoryField { salePrice, acquisitionCost }

// ---------------------------------------------------------------------------
// Organización (módulos 02 y 11)
// ---------------------------------------------------------------------------

/// T13: el modo del negocio son DOS flags persistentes, no un enum.
class BusinessModeFlags {
  const BusinessModeFlags({
    required this.sucursalesMultiples,
    required this.empleadosRegistrados,
  });

  final bool sucursalesMultiples;
  final bool empleadosRegistrados;

  /// Etiqueta visible según §1.6.
  String get label {
    if (sucursalesMultiples && empleadosRegistrados) return 'Con sucursales y empleados';
    if (sucursalesMultiples) return 'Con sucursales';
    if (empleadosRegistrados) return 'Con empleados';
    return 'Independiente';
  }

  factory BusinessModeFlags.fromJson(Map<String, dynamic> json) => BusinessModeFlags(
        sucursalesMultiples: _bool(json, 'sucursalesMultiples'),
        empleadosRegistrados: _bool(json, 'empleadosRegistrados'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sucursalesMultiples': sucursalesMultiples,
        'empleadosRegistrados': empleadosRegistrados,
      };
}

class Business {
  const Business({
    required this.code,
    required this.name,
    required this.currency,
    required this.currencyLocked,
    required this.flags,
    required this.state,
    required this.implicitBranchCode,
    required this.createdAt,
  });

  final String code;
  final String name;
  final String currency;
  final bool currencyLocked;
  final BusinessModeFlags flags;
  final BusinessState state;
  final String implicitBranchCode;
  final String createdAt;

  factory Business.fromJson(Map<String, dynamic> json) => Business(
        code: _str(json, 'code'),
        name: _str(json, 'name'),
        currency: _str(json, 'currency'),
        currencyLocked: _bool(json, 'currencyLocked'),
        flags: BusinessModeFlags.fromJson(_map(json['flags'])),
        state: _enum<BusinessState>(json, 'state', BusinessState.values),
        implicitBranchCode: _str(json, 'implicitBranchCode'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'currency': currency,
        'currencyLocked': currencyLocked,
        'flags': flags.toJson(),
        'state': state.name,
        'implicitBranchCode': implicitBranchCode,
        'createdAt': createdAt,
      };
}

class Branch {
  const Branch({
    required this.code,
    this.name,
    this.address,
    this.phone,
    required this.isImplicit,
    required this.disabledPaymentMethods,
    required this.priceOverrides,
    required this.activo,
    required this.createdAt,
  });

  final BranchCode code;
  final String? name;
  final String? address;
  final String? phone;
  final bool isImplicit;
  final List<String> disabledPaymentMethods;
  final Map<String, num> priceOverrides;
  final bool activo;
  final String createdAt;

  factory Branch.fromJson(Map<String, dynamic> json) => Branch(
        code: _str(json, 'code'),
        name: _optStr(json, 'name'),
        address: _optStr(json, 'address'),
        phone: _optStr(json, 'phone'),
        isImplicit: _bool(json, 'isImplicit'),
        disabledPaymentMethods: _strList(json, 'disabledPaymentMethods'),
        priceOverrides: _numMap(json, 'priceOverrides'),
        activo: _bool(json, 'activo'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'address': address,
        'phone': phone,
        'isImplicit': isImplicit,
        'disabledPaymentMethods': disabledPaymentMethods,
        'priceOverrides': priceOverrides,
        'activo': activo,
        'createdAt': createdAt,
      };
}

class PaymentMethod {
  const PaymentMethod({
    required this.code,
    required this.name,
    required this.isCash,
    required this.affectsCash,
    required this.globalEnabled,
    required this.activo,
    required this.createdAt,
  });

  final String code;
  final String name;
  final bool isCash;
  final bool affectsCash;
  final bool globalEnabled;
  final bool activo;
  final String createdAt;

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        code: _str(json, 'code'),
        name: _str(json, 'name'),
        isCash: _bool(json, 'isCash'),
        affectsCash: _bool(json, 'affectsCash'),
        globalEnabled: _bool(json, 'globalEnabled'),
        activo: _bool(json, 'activo'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'isCash': isCash,
        'affectsCash': affectsCash,
        'globalEnabled': globalEnabled,
        'activo': activo,
        'createdAt': createdAt,
      };
}

/// B1/T40: 80 mm por defecto, A4 solo para exportaciones/historial.
class ReceiptConfig {
  const ReceiptConfig({
    required this.format,
    this.printerName,
    required this.issuerName,
    this.issuerAddress,
    this.issuerPhone,
    required this.nonFiscalLegend,
    required this.legendEnabled,
  });

  final String format;
  final String? printerName;
  final String issuerName;
  final String? issuerAddress;
  final String? issuerPhone;
  final String nonFiscalLegend;
  final bool legendEnabled;

  factory ReceiptConfig.fromJson(Map<String, dynamic> json) => ReceiptConfig(
        format: _str(json, 'format'),
        printerName: _optStr(json, 'printerName'),
        issuerName: _str(json, 'issuerName'),
        issuerAddress: _optStr(json, 'issuerAddress'),
        issuerPhone: _optStr(json, 'issuerPhone'),
        nonFiscalLegend: _str(json, 'nonFiscalLegend'),
        legendEnabled: _bool(json, 'legendEnabled'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'format': format,
        'printerName': printerName,
        'issuerName': issuerName,
        'issuerAddress': issuerAddress,
        'issuerPhone': issuerPhone,
        'nonFiscalLegend': nonFiscalLegend,
        'legendEnabled': legendEnabled,
      };
}

/// T25: los cambios de seguridad no son retroactivos.
class SecurityConfig {
  const SecurityConfig({
    required this.passwordMinLength,
    required this.passwordRequiresUppercase,
    required this.passwordRequiresDigit,
    required this.posInactivityMinutes,
    required this.pinLength,
    required this.maxFailedAttempts,
    required this.orphanCashNotifyAfterHours,
    required this.orphanCashInterventionAfterHours,
    required this.orphanCashEscalateAfterHours,
    required this.auditRetentionMonths,
    required this.autoCloseOrphanCash,
  });

  final int passwordMinLength;
  final bool passwordRequiresUppercase;
  final bool passwordRequiresDigit;
  final int posInactivityMinutes;
  final int pinLength;
  final int maxFailedAttempts;
  final int orphanCashNotifyAfterHours;
  final int orphanCashInterventionAfterHours;
  final int orphanCashEscalateAfterHours;
  final int auditRetentionMonths;

  /// R7: prohibición de cierre automático NO configurable.
  final bool autoCloseOrphanCash;

  factory SecurityConfig.fromJson(Map<String, dynamic> json) => SecurityConfig(
        passwordMinLength: _int(json, 'passwordMinLength'),
        passwordRequiresUppercase: _bool(json, 'passwordRequiresUppercase'),
        passwordRequiresDigit: _bool(json, 'passwordRequiresDigit'),
        posInactivityMinutes: _int(json, 'posInactivityMinutes'),
        pinLength: _int(json, 'pinLength'),
        maxFailedAttempts: _int(json, 'maxFailedAttempts'),
        orphanCashNotifyAfterHours: _int(json, 'orphanCashNotifyAfterHours'),
        orphanCashInterventionAfterHours: _int(json, 'orphanCashInterventionAfterHours'),
        orphanCashEscalateAfterHours: _int(json, 'orphanCashEscalateAfterHours'),
        auditRetentionMonths: _int(json, 'auditRetentionMonths'),
        autoCloseOrphanCash: _bool(json, 'autoCloseOrphanCash'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'passwordMinLength': passwordMinLength,
        'passwordRequiresUppercase': passwordRequiresUppercase,
        'passwordRequiresDigit': passwordRequiresDigit,
        'posInactivityMinutes': posInactivityMinutes,
        'pinLength': pinLength,
        'maxFailedAttempts': maxFailedAttempts,
        'orphanCashNotifyAfterHours': orphanCashNotifyAfterHours,
        'orphanCashInterventionAfterHours': orphanCashInterventionAfterHours,
        'orphanCashEscalateAfterHours': orphanCashEscalateAfterHours,
        'auditRetentionMonths': auditRetentionMonths,
        'autoCloseOrphanCash': autoCloseOrphanCash,
      };
}

class BusinessSettings {
  const BusinessSettings({
    required this.business,
    required this.branches,
    required this.paymentMethods,
    required this.receipt,
    required this.security,
    required this.updatedAt,
  });

  final Business business;
  final List<Branch> branches;
  final List<PaymentMethod> paymentMethods;
  final ReceiptConfig receipt;
  final SecurityConfig security;
  final String updatedAt;

  factory BusinessSettings.fromJson(Map<String, dynamic> json) => BusinessSettings(
        business: Business.fromJson(_map(json['business'])),
        branches: (json['branches'] as List<dynamic>)
            .map((dynamic b) => Branch.fromJson(_map(b)))
            .toList(),
        paymentMethods: (json['paymentMethods'] as List<dynamic>)
            .map((dynamic p) => PaymentMethod.fromJson(_map(p)))
            .toList(),
        receipt: ReceiptConfig.fromJson(_map(json['receipt'])),
        security: SecurityConfig.fromJson(_map(json['security'])),
        updatedAt: _str(json, 'updatedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'business': business.toJson(),
        'branches': branches.map((Branch b) => b.toJson()).toList(),
        'paymentMethods': paymentMethods.map((PaymentMethod p) => p.toJson()).toList(),
        'receipt': receipt.toJson(),
        'security': security.toJson(),
        'updatedAt': updatedAt,
      };
}

// ---------------------------------------------------------------------------
// Catálogo (módulo 04)
// ---------------------------------------------------------------------------

class Product {
  const Product({
    required this.code,
    required this.name,
    this.description,
    this.barcode,
    this.categoryCode,
    this.unitOfMeasure,
    this.imageUrl,
    required this.salePrice,
    this.acquisitionCost,
    this.minimumStock,
    required this.stock,
    required this.stockState,
    required this.activo,
    required this.createdAt,
    this.updatedAt,
  });

  final ProductCode code;
  final String name;
  final String? description;
  final String? barcode;
  final CategoryCode? categoryCode;
  final String? unitOfMeasure;
  final String? imageUrl;
  final num salePrice;
  final num? acquisitionCost;
  final int? minimumStock;
  final int stock;
  final String stockState;
  final bool activo;
  final String createdAt;
  final String? updatedAt;

  /// Sin costo → «Sin costo registrado» y utilidad «Estimada».
  bool get hasCost => acquisitionCost != null;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        code: _str(json, 'code'),
        name: _str(json, 'name'),
        description: _optStr(json, 'description'),
        barcode: _optStr(json, 'barcode'),
        categoryCode: _optStr(json, 'categoryCode'),
        unitOfMeasure: _optStr(json, 'unitOfMeasure'),
        imageUrl: _optStr(json, 'imageUrl'),
        salePrice: _num(json, 'salePrice'),
        acquisitionCost: _optNum(json, 'acquisitionCost'),
        minimumStock: json['minimumStock'] == null ? null : _int(json, 'minimumStock'),
        stock: _int(json, 'stock'),
        stockState: _str(json, 'stockState'),
        activo: _bool(json, 'activo'),
        createdAt: _str(json, 'createdAt'),
        updatedAt: _optStr(json, 'updatedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'description': description,
        'barcode': barcode,
        'categoryCode': categoryCode,
        'unitOfMeasure': unitOfMeasure,
        'imageUrl': imageUrl,
        'salePrice': salePrice,
        'acquisitionCost': acquisitionCost,
        'minimumStock': minimumStock,
        'stock': stock,
        'stockState': stockState,
        'activo': activo,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}

class ProductCategory {
  const ProductCategory({
    required this.code,
    required this.name,
    this.description,
    required this.activeProductsCount,
    required this.activo,
    required this.createdAt,
  });

  final CategoryCode code;
  final String name;
  final String? description;
  final int activeProductsCount;
  final bool activo;
  final String createdAt;

  factory ProductCategory.fromJson(Map<String, dynamic> json) => ProductCategory(
        code: _str(json, 'code'),
        name: _str(json, 'name'),
        description: _optStr(json, 'description'),
        activeProductsCount: _int(json, 'activeProductsCount'),
        activo: _bool(json, 'activo'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'description': description,
        'activeProductsCount': activeProductsCount,
        'activo': activo,
        'createdAt': createdAt,
      };
}

/// T4: historial inmutable con Valor Anterior/Nuevo (B13).
class PriceHistoryEntry {
  const PriceHistoryEntry({
    required this.code,
    required this.productCode,
    required this.field,
    required this.previousValue,
    required this.newValue,
    required this.changedAt,
    required this.changedBy,
  });

  final String code;
  final ProductCode productCode;
  final PriceHistoryField field;
  final num previousValue;
  final num newValue;
  final String changedAt;
  final String changedBy;

  factory PriceHistoryEntry.fromJson(Map<String, dynamic> json) => PriceHistoryEntry(
        code: _str(json, 'code'),
        productCode: _str(json, 'productCode'),
        field: _enum<PriceHistoryField>(json, 'field', PriceHistoryField.values),
        previousValue: _num(json, 'previousValue'),
        newValue: _num(json, 'newValue'),
        changedAt: _str(json, 'changedAt'),
        changedBy: _str(json, 'changedBy'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'productCode': productCode,
        'field': field.name,
        'previousValue': previousValue,
        'newValue': newValue,
        'changedAt': changedAt,
        'changedBy': changedBy,
      };
}

/// T10: catálogo global, existencias por sucursal. Nunca se edita directamente.
class Stock {
  const Stock({
    required this.productCode,
    required this.branchCode,
    required this.quantity,
    this.minimumStock,
    required this.updatedAt,
  });

  final ProductCode productCode;
  final BranchCode branchCode;
  final int quantity;
  final int? minimumStock;
  final String updatedAt;

  factory Stock.fromJson(Map<String, dynamic> json) => Stock(
        productCode: _str(json, 'productCode'),
        branchCode: _str(json, 'branchCode'),
        quantity: _int(json, 'quantity'),
        minimumStock: json['minimumStock'] == null ? null : _int(json, 'minimumStock'),
        updatedAt: _str(json, 'updatedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'productCode': productCode,
        'branchCode': branchCode,
        'quantity': quantity,
        'minimumStock': minimumStock,
        'updatedAt': updatedAt,
      };
}
