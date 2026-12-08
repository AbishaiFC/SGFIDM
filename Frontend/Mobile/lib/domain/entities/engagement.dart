// Ticket FL-F1-05 — Modelos de dashboard, notificaciones y reportes.
// Specs v2.3 §3.5/§11.2/§12.2/§13.3 · Figma 190:3067 · semilla mock FL-F1-01.

typedef NotificationCode = String;
typedef ExportCode = String;
typedef AuditCode = String;

// ---------------------------------------------------------------------------
// Helpers de serialización
// ---------------------------------------------------------------------------

Map<String, dynamic> _map(Object? value) =>
    (value as Map).cast<String, dynamic>();

String _str(Map<String, dynamic> json, String key) => json[key] as String;

String? _optStr(Map<String, dynamic> json, String key) => json[key] as String?;

bool _bool(Map<String, dynamic> json, String key) => json[key] as bool;

bool? _optBool(Map<String, dynamic> json, String key) => json[key] as bool?;

int _int(Map<String, dynamic> json, String key) => (json[key] as num).toInt();

num _num(Map<String, dynamic> json, String key) => json[key] as num;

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

T _enumFromWire<T extends Enum>(
  Object? wireValue,
  String field,
  Map<String, T> values,
) {
  if (wireValue is! String || !values.containsKey(wireValue)) {
    throw FormatException('Invalid "$field" enum value: $wireValue');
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

// ---------------------------------------------------------------------------
// Enums y mapas de serialización wire
// ---------------------------------------------------------------------------

/// W4: críticos solo se ocultan; opcionales se ocultan y eliminan.
enum WidgetKind { critical, optional }

const Map<String, WidgetKind> _widgetKinds = <String, WidgetKind>{
  'critical': WidgetKind.critical,
  'optional': WidgetKind.optional,
};

enum WidgetKey {
  cashStatus,
  requiresAttention,
  salesToday,
  branchComparison,
  topProducts,
  quickActions,
  lowStock,
  outOfStock,
  pendingTransfers,
  employeeActivity,
  shiftSales,
}

const Map<String, WidgetKey> _widgetKeys = <String, WidgetKey>{
  'cash-status': WidgetKey.cashStatus,
  'requires-attention': WidgetKey.requiresAttention,
  'sales-today': WidgetKey.salesToday,
  'branch-comparison': WidgetKey.branchComparison,
  'top-products': WidgetKey.topProducts,
  'quick-actions': WidgetKey.quickActions,
  'low-stock': WidgetKey.lowStock,
  'out-of-stock': WidgetKey.outOfStock,
  'pending-transfers': WidgetKey.pendingTransfers,
  'employee-activity': WidgetKey.employeeActivity,
  'shift-sales': WidgetKey.shiftSales,
};

enum BusinessPreset { independiente, conSucursales, conEmpleados }

const Map<String, BusinessPreset> _businessPresets = <String, BusinessPreset>{
  'independiente': BusinessPreset.independiente,
  'con-sucursales': BusinessPreset.conSucursales,
  'con-empleados': BusinessPreset.conEmpleados,
};

enum DateRangeKey { hoy, semana, mes }

const Map<String, DateRangeKey> _dateRangeKeys = <String, DateRangeKey>{
  'hoy': DateRangeKey.hoy,
  'semana': DateRangeKey.semana,
  'mes': DateRangeKey.mes,
};

enum NotificationPriority { alta, media, baja }

const Map<String, NotificationPriority> _notificationPriorities =
    <String, NotificationPriority>{
      'alta': NotificationPriority.alta,
      'media': NotificationPriority.media,
      'baja': NotificationPriority.baja,
    };

enum NotificationState { generada, leida, descartada, resuelta }

const Map<String, NotificationState> _notificationStates =
    <String, NotificationState>{
      'generada': NotificationState.generada,
      'leida': NotificationState.leida,
      'descartada': NotificationState.descartada,
      'resuelta': NotificationState.resuelta,
    };

enum NotificationChannel { inApp, email, push }

const Map<String, NotificationChannel> _notificationChannels =
    <String, NotificationChannel>{
      'in-app': NotificationChannel.inApp,
      'email': NotificationChannel.email,
      'push': NotificationChannel.push,
    };

enum ReportKey { rep02, rep03, rep04, rep05 }

const Map<String, ReportKey> _reportKeys = <String, ReportKey>{
  'rep-02': ReportKey.rep02,
  'rep-03': ReportKey.rep03,
  'rep-04': ReportKey.rep04,
  'rep-05': ReportKey.rep05,
};

enum ExportFormat { csv, xlsx }

const Map<String, ExportFormat> _exportFormats = <String, ExportFormat>{
  'csv': ExportFormat.csv,
  'xlsx': ExportFormat.xlsx,
};

enum ExportStatus { generada, retenida, descartada }

const Map<String, ExportStatus> _exportStatuses = <String, ExportStatus>{
  'generada': ExportStatus.generada,
  'retenida': ExportStatus.retenida,
  'descartada': ExportStatus.descartada,
};

enum AuditResult { ok, error }

const Map<String, AuditResult> _auditResults = <String, AuditResult>{
  'ok': AuditResult.ok,
  'error': AuditResult.error,
};

/// §13.3: catálogo cerrado de operaciones auditables. Ventas normales NO se auditan.
abstract final class AuditedActions {
  static const String authLogin = 'auth.login';
  static const String authLoginFailed = 'auth.login-failed';
  static const String authBlock = 'auth.block';
  static const String authUnlock = 'auth.unlock';
  static const String authPasswordReset = 'auth.password-reset';
  static const String authPhoneLink = 'auth.phone-link';
  static const String authSessionRevoke = 'auth.session-revoke';
  static const String authPinChange = 'auth.pin-change';
  static const String authCashRecovery = 'auth.cash-recovery';
  static const String sucCreate = 'suc.create';
  static const String sucUpdate = 'suc.update';
  static const String sucArchive = 'suc.archive';
  static const String sucReactivate = 'suc.reactivate';
  static const String empCreate = 'emp.create';
  static const String empUpdate = 'emp.update';
  static const String empRoleChange = 'emp.role-change';
  static const String empAccountToggle = 'emp.account-toggle';
  static const String rolesCreate = 'roles.create';
  static const String rolesPermissionsChange = 'roles.permissions-change';
  static const String rolesDelete = 'roles.delete';
  static const String prodCreate = 'prod.create';
  static const String prodUpdate = 'prod.update';
  static const String prodPriceChange = 'prod.price-change';
  static const String prodCostChange = 'prod.cost-change';
  static const String invMovement = 'inv.movement';
  static const String invAdjustment = 'inv.adjustment';
  static const String invTransfer = 'inv.transfer';
  static const String posCancel = 'pos.cancel';
  static const String posReturn = 'pos.return';
  static const String posRefundMethodChange = 'pos.refund-method-change';
  static const String cajOpen = 'caj.open';
  static const String cajClose = 'caj.close';
  static const String cajThirdPartyClose = 'caj.third-party-close';
  static const String cajDifference = 'caj.difference';
  static const String finCreate = 'fin.create';
  static const String finAnnul = 'fin.annul';
  static const String repExport = 'rep.export';
  static const String notPreferences = 'not.preferences';
  static const String confChange = 'conf.change';

  static const List<String> all = <String>[
    authLogin,
    authLoginFailed,
    authBlock,
    authUnlock,
    authPasswordReset,
    authPhoneLink,
    authSessionRevoke,
    authPinChange,
    authCashRecovery,
    sucCreate,
    sucUpdate,
    sucArchive,
    sucReactivate,
    empCreate,
    empUpdate,
    empRoleChange,
    empAccountToggle,
    rolesCreate,
    rolesPermissionsChange,
    rolesDelete,
    prodCreate,
    prodUpdate,
    prodPriceChange,
    prodCostChange,
    invMovement,
    invAdjustment,
    invTransfer,
    posCancel,
    posReturn,
    posRefundMethodChange,
    cajOpen,
    cajClose,
    cajThirdPartyClose,
    cajDifference,
    finCreate,
    finAnnul,
    repExport,
    notPreferences,
    confChange,
  ];
}

// ---------------------------------------------------------------------------
// Dashboard (módulo 01)
// ---------------------------------------------------------------------------

class WidgetDefinition {
  const WidgetDefinition({
    required this.key,
    required this.label,
    required this.kind,
    this.requiredPermission,
    required this.presets,
    this.route,
  });

  final WidgetKey key;
  final String label;
  final WidgetKind kind;

  /// UC6: roles personalizados solo ven widgets con permiso de lectura.
  final String? requiredPermission;

  /// W9: preset según modo de negocio.
  final List<BusinessPreset> presets;
  final String? route;

  /// W4: los widgets críticos solo se ocultan; los opcionales también pueden eliminarse.
  bool get canBeDeleted => kind == WidgetKind.optional;

  factory WidgetDefinition.fromJson(Map<String, dynamic> json) =>
      WidgetDefinition(
        key: _enumFromJson<WidgetKey>(json, 'key', _widgetKeys),
        label: _str(json, 'label'),
        kind: _enumFromJson<WidgetKind>(json, 'kind', _widgetKinds),
        requiredPermission: _optStr(json, 'requiredPermission'),
        presets: (json['presets'] as List<dynamic>)
            .map(
              (dynamic p) =>
                  _enumFromWire<BusinessPreset>(p, 'presets', _businessPresets),
            )
            .toList(),
        route: _optStr(json, 'route'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'key': _enumToJson<WidgetKey>(key, _widgetKeys),
    'label': label,
    'kind': _enumToJson<WidgetKind>(kind, _widgetKinds),
    'requiredPermission': requiredPermission,
    'presets': presets
        .map(
          (BusinessPreset p) =>
              _enumToJson<BusinessPreset>(p, _businessPresets),
        )
        .toList(),
    'route': route,
  };
}

/// G5: persiste en la base de datos asociada a la cuenta, no al dispositivo.
class WidgetPreference {
  const WidgetPreference({
    required this.accountCode,
    required this.order,
    required this.hidden,
    required this.deleted,
    required this.updatedAt,
  });

  final String accountCode;
  final List<WidgetKey> order;
  final List<WidgetKey> hidden;
  final List<WidgetKey> deleted;
  final String updatedAt;

  static List<WidgetKey> _widgetKeyList(
    Map<String, dynamic> json,
    String field,
  ) => (json[field] as List<dynamic>? ?? <dynamic>[])
      .map((dynamic k) => _enumFromWire<WidgetKey>(k, field, _widgetKeys))
      .toList();

  factory WidgetPreference.fromJson(Map<String, dynamic> json) =>
      WidgetPreference(
        accountCode: _str(json, 'accountCode'),
        order: _widgetKeyList(json, 'order'),
        hidden: _widgetKeyList(json, 'hidden'),
        deleted: _widgetKeyList(json, 'deleted'),
        updatedAt: _str(json, 'updatedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountCode': accountCode,
    'order': order
        .map((WidgetKey k) => _enumToJson<WidgetKey>(k, _widgetKeys))
        .toList(),
    'hidden': hidden
        .map((WidgetKey k) => _enumToJson<WidgetKey>(k, _widgetKeys))
        .toList(),
    'deleted': deleted
        .map((WidgetKey k) => _enumToJson<WidgetKey>(k, _widgetKeys))
        .toList(),
    'updatedAt': updatedAt,
  };
}

class TourProgress {
  const TourProgress({
    required this.accountCode,
    required this.roleCode,
    required this.completed,
    required this.skipped,
    required this.step,
    this.restartedAt,
  });

  final String accountCode;
  final String roleCode;
  final bool completed;
  final bool skipped;
  final int step;
  final String? restartedAt;

  factory TourProgress.fromJson(Map<String, dynamic> json) => TourProgress(
    accountCode: _str(json, 'accountCode'),
    roleCode: _str(json, 'roleCode'),
    completed: _bool(json, 'completed'),
    skipped: _bool(json, 'skipped'),
    step: _int(json, 'step'),
    restartedAt: _optStr(json, 'restartedAt'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountCode': accountCode,
    'roleCode': roleCode,
    'completed': completed,
    'skipped': skipped,
    'step': step,
    'restartedAt': restartedAt,
  };
}

/// CE1/CE7: primera venta por usuario, 5 s, variante reduced-motion.
class CelebrationState {
  const CelebrationState({
    required this.accountCode,
    required this.consumed,
    this.durationMs = defaultDurationMs,
  });

  static const int defaultDurationMs = 5000;

  final String accountCode;
  final bool consumed;
  final int durationMs;

  factory CelebrationState.fromJson(Map<String, dynamic> json) =>
      CelebrationState(
        accountCode: _str(json, 'accountCode'),
        consumed: _bool(json, 'consumed'),
        durationMs: (json['durationMs'] as num?)?.toInt() ?? defaultDurationMs,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'accountCode': accountCode,
    'consumed': consumed,
    'durationMs': durationMs,
  };
}

class DashboardIndicator {
  const DashboardIndicator({
    required this.eyebrow,
    required this.value,
    required this.delta,
    required this.range,
  });

  final String eyebrow;
  final String value;
  final String delta;
  final DateRangeKey range;

  factory DashboardIndicator.fromJson(Map<String, dynamic> json) =>
      DashboardIndicator(
        eyebrow: _str(json, 'eyebrow'),
        value: _str(json, 'value'),
        delta: _str(json, 'delta'),
        range: _enumFromJson<DateRangeKey>(json, 'range', _dateRangeKeys),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'eyebrow': eyebrow,
    'value': value,
    'delta': delta,
    'range': _enumToJson<DateRangeKey>(range, _dateRangeKeys),
  };
}

class DashboardAlert {
  const DashboardAlert({
    required this.title,
    required this.detail,
    required this.route,
    required this.action,
    required this.priority,
  });

  final String title;
  final String detail;
  final String route;
  final String action;
  final NotificationPriority priority;

  factory DashboardAlert.fromJson(Map<String, dynamic> json) => DashboardAlert(
    title: _str(json, 'title'),
    detail: _str(json, 'detail'),
    route: _str(json, 'route'),
    action: _str(json, 'action'),
    priority: _enumFromJson<NotificationPriority>(
      json,
      'priority',
      _notificationPriorities,
    ),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'title': title,
    'detail': detail,
    'route': route,
    'action': action,
    'priority': _enumToJson<NotificationPriority>(
      priority,
      _notificationPriorities,
    ),
  };
}

class TopProduct {
  const TopProduct({
    required this.productCode,
    required this.label,
    required this.units,
    required this.amount,
  });

  final String productCode;
  final String label;
  final int units;
  final num amount;

  factory TopProduct.fromJson(Map<String, dynamic> json) => TopProduct(
    productCode: _str(json, 'productCode'),
    label: _str(json, 'label'),
    units: _int(json, 'units'),
    amount: _num(json, 'amount'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'productCode': productCode,
    'label': label,
    'units': units,
    'amount': amount,
  };
}

// ---------------------------------------------------------------------------
// Notificaciones (módulo 09)
// ---------------------------------------------------------------------------

class NotificationSourceEntity {
  const NotificationSourceEntity({required this.module, required this.code});

  final String module;
  final String code;

  factory NotificationSourceEntity.fromJson(Map<String, dynamic> json) =>
      NotificationSourceEntity(
        module: _str(json, 'module'),
        code: _str(json, 'code'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'module': module,
    'code': code,
  };
}

/// Alias para evitar colisiones en archivos UI que importan `material.dart`.
typedef AppNotification = Notification;

class Notification {
  const Notification({
    required this.code,
    required this.type,
    required this.priority,
    required this.branchCode,
    required this.title,
    required this.message,
    required this.state,
    required this.createdAt,
    this.readAt,
    this.discardedAt,
    this.sourceEntity,
    this.aggregateKey,
  });

  static const int retentionDays = 90;

  final NotificationCode code;
  final String type;
  final NotificationPriority priority;
  final String branchCode;
  final String title;
  final String message;
  final NotificationState state;
  final String createdAt;
  final String? readAt;
  final String? discardedAt;

  /// T15: puntero a la entidad de origen; NO es la fuente de verdad.
  final NotificationSourceEntity? sourceEntity;

  /// Alta sobre entidad única no se agrega.
  final String? aggregateKey;

  /// §11.2: descartar solo en Media/Baja y no resuelta; Alta nunca se descarta.
  bool get canDiscard =>
      priority != NotificationPriority.alta &&
      state != NotificationState.resuelta;

  factory Notification.fromJson(Map<String, dynamic> json) => Notification(
    code: _str(json, 'code'),
    type: _str(json, 'type'),
    priority: _enumFromJson<NotificationPriority>(
      json,
      'priority',
      _notificationPriorities,
    ),
    branchCode: _str(json, 'branchCode'),
    title: _str(json, 'title'),
    message: _str(json, 'message'),
    state: _enumFromJson<NotificationState>(json, 'state', _notificationStates),
    createdAt: _str(json, 'createdAt'),
    readAt: _optStr(json, 'readAt'),
    discardedAt: _optStr(json, 'discardedAt'),
    sourceEntity: json['sourceEntity'] == null
        ? null
        : NotificationSourceEntity.fromJson(_map(json['sourceEntity'])),
    aggregateKey: _optStr(json, 'aggregateKey'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'type': type,
    'priority': _enumToJson<NotificationPriority>(
      priority,
      _notificationPriorities,
    ),
    'branchCode': branchCode,
    'title': title,
    'message': message,
    'state': _enumToJson<NotificationState>(state, _notificationStates),
    'createdAt': createdAt,
    'readAt': readAt,
    'discardedAt': discardedAt,
    'sourceEntity': sourceEntity?.toJson(),
    'aggregateKey': aggregateKey,
  };
}

class NotificationChannelPreference {
  const NotificationChannelPreference({
    required this.channel,
    required this.enabled,
    this.comingSoon,
  });

  final NotificationChannel channel;
  final bool enabled;
  final bool? comingSoon;

  factory NotificationChannelPreference.fromJson(Map<String, dynamic> json) =>
      NotificationChannelPreference(
        channel: _enumFromJson<NotificationChannel>(
          json,
          'channel',
          _notificationChannels,
        ),
        enabled: _bool(json, 'enabled'),
        comingSoon: _optBool(json, 'comingSoon'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'channel': _enumToJson<NotificationChannel>(channel, _notificationChannels),
    'enabled': enabled,
    'comingSoon': comingSoon,
  };
}

class NotificationPreference {
  const NotificationPreference({
    required this.type,
    required this.enabled,
    required this.locked,
  });

  final String type;
  final bool enabled;

  /// Alta: bloqueado, no desactivable (global y por sucursal).
  final bool locked;

  factory NotificationPreference.fromJson(Map<String, dynamic> json) =>
      NotificationPreference(
        type: _str(json, 'type'),
        enabled: _bool(json, 'enabled'),
        locked: _bool(json, 'locked'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    'enabled': enabled,
    'locked': locked,
  };
}

class NotificationThresholds {
  const NotificationThresholds({
    required this.aggregationHours,
    required this.discardRegenerationDays,
    this.retentionDays = defaultRetentionDays,
  });

  static const int minAggregationHours = 4;
  static const int maxAggregationHours = 48;
  static const int minDiscardRegenerationDays = 1;
  static const int maxDiscardRegenerationDays = 15;
  static const int defaultRetentionDays = 90;

  final int aggregationHours;
  final int discardRegenerationDays;
  final int retentionDays;

  bool get isValid =>
      aggregationHours >= minAggregationHours &&
      aggregationHours <= maxAggregationHours &&
      discardRegenerationDays >= minDiscardRegenerationDays &&
      discardRegenerationDays <= maxDiscardRegenerationDays &&
      retentionDays == defaultRetentionDays;

  factory NotificationThresholds.fromJson(Map<String, dynamic> json) =>
      NotificationThresholds(
        aggregationHours: _int(json, 'aggregationHours'),
        discardRegenerationDays: _int(json, 'discardRegenerationDays'),
        retentionDays:
            (json['retentionDays'] as num?)?.toInt() ?? defaultRetentionDays,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'aggregationHours': aggregationHours,
    'discardRegenerationDays': discardRegenerationDays,
    'retentionDays': retentionDays,
  };
}

/// NOT-03: solo el Propietario configura; resto solo lee/descarta.
class NotificationPreferences {
  const NotificationPreferences({
    this.ownerOnly = true,
    required this.channels,
    required this.types,
    required this.thresholds,
  });

  final bool ownerOnly;
  final List<NotificationChannelPreference> channels;
  final List<NotificationPreference> types;
  final NotificationThresholds thresholds;

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) =>
      NotificationPreferences(
        ownerOnly: json['ownerOnly'] as bool? ?? true,
        channels: (json['channels'] as List<dynamic>)
            .map((dynamic c) => NotificationChannelPreference.fromJson(_map(c)))
            .toList(),
        types: (json['types'] as List<dynamic>)
            .map((dynamic t) => NotificationPreference.fromJson(_map(t)))
            .toList(),
        thresholds: NotificationThresholds.fromJson(_map(json['thresholds'])),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'ownerOnly': ownerOnly,
    'channels': channels
        .map((NotificationChannelPreference c) => c.toJson())
        .toList(),
    'types': types.map((NotificationPreference t) => t.toJson()).toList(),
    'thresholds': thresholds.toJson(),
  };
}

// ---------------------------------------------------------------------------
// Reportes y exportaciones (módulo 10)
// ---------------------------------------------------------------------------

class ReportFilterEntry {
  const ReportFilterEntry({
    required this.key,
    required this.label,
    required this.value,
  });

  final String key;
  final String label;
  final String value;

  factory ReportFilterEntry.fromJson(Map<String, dynamic> json) =>
      ReportFilterEntry(
        key: _str(json, 'key'),
        label: _str(json, 'label'),
        value: _str(json, 'value'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'key': key,
    'label': label,
    'value': value,
  };
}

/// T20: encabezado contextual obligatorio, viaja en exportaciones.
class ReportContextHeader {
  const ReportContextHeader({
    required this.period,
    required this.branches,
    required this.filters,
    required this.generatedAt,
    required this.userCode,
    required this.currency,
  });

  final String period;
  final List<String> branches;
  final List<ReportFilterEntry> filters;
  final String generatedAt;
  final String userCode;
  final String currency;

  factory ReportContextHeader.fromJson(Map<String, dynamic> json) =>
      ReportContextHeader(
        period: _str(json, 'period'),
        branches: (json['branches'] as List<dynamic>).cast<String>(),
        filters: (json['filters'] as List<dynamic>? ?? <dynamic>[])
            .map((dynamic f) => ReportFilterEntry.fromJson(_map(f)))
            .toList(),
        generatedAt: _str(json, 'generatedAt'),
        userCode: _str(json, 'userCode'),
        currency: _str(json, 'currency'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'period': period,
    'branches': branches,
    'filters': filters.map((ReportFilterEntry f) => f.toJson()).toList(),
    'generatedAt': generatedAt,
    'userCode': userCode,
    'currency': currency,
  };
}

class ReportDefinition {
  const ReportDefinition({
    required this.code,
    required this.title,
    required this.description,
    required this.route,
    required this.requiresPermission,
  });

  final ReportKey code;
  final String title;
  final String description;
  final String route;
  final String requiresPermission;

  factory ReportDefinition.fromJson(Map<String, dynamic> json) =>
      ReportDefinition(
        code: _enumFromJson<ReportKey>(json, 'code', _reportKeys),
        title: _str(json, 'title'),
        description: _str(json, 'description'),
        route: _str(json, 'route'),
        requiresPermission: _str(json, 'requiresPermission'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': _enumToJson<ReportKey>(code, _reportKeys),
    'title': title,
    'description': description,
    'route': route,
    'requiresPermission': requiresPermission,
  };
}

class ExportRequest {
  const ExportRequest({
    required this.reportCode,
    required this.format,
    required this.separator,
    required this.includeTotals,
    required this.header,
    required this.rowCount,
    this.maxRows = defaultMaxRows,
  });

  static const int defaultMaxRows = 50000;

  final ReportKey reportCode;
  final ExportFormat format;
  final String separator;
  final bool includeTotals;
  final ReportContextHeader header;
  final int rowCount;
  final int maxRows;

  bool get exceedsMaxRows => rowCount > maxRows;

  factory ExportRequest.fromJson(Map<String, dynamic> json) {
    final String separator = _str(json, 'separator');
    if (separator != ',' && separator != ';') {
      throw FormatException('Invalid "separator" value: $separator');
    }
    return ExportRequest(
      reportCode: _enumFromJson<ReportKey>(json, 'reportCode', _reportKeys),
      format: _enumFromJson<ExportFormat>(json, 'format', _exportFormats),
      separator: separator,
      includeTotals: _bool(json, 'includeTotals'),
      header: ReportContextHeader.fromJson(_map(json['header'])),
      rowCount: _int(json, 'rowCount'),
      maxRows: (json['maxRows'] as num?)?.toInt() ?? defaultMaxRows,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'reportCode': _enumToJson<ReportKey>(reportCode, _reportKeys),
    'format': _enumToJson<ExportFormat>(format, _exportFormats),
    'separator': separator,
    'includeTotals': includeTotals,
    'header': header.toJson(),
    'rowCount': rowCount,
    'maxRows': maxRows,
  };
}

/// EXP-XXX: solo metadatos, archivos NO almacenados, retención 90 días.
class ExportRecord {
  const ExportRecord({
    required this.code,
    required this.reportCode,
    required this.format,
    required this.description,
    required this.rowCount,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  static const int retentionDays = 90;

  final ExportCode code;
  final ReportKey reportCode;
  final ExportFormat format;
  final String description;
  final int rowCount;
  final ExportStatus status;
  final String expiresAt;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  factory ExportRecord.fromJson(Map<String, dynamic> json) => ExportRecord(
    code: _str(json, 'code'),
    reportCode: _enumFromJson<ReportKey>(json, 'reportCode', _reportKeys),
    format: _enumFromJson<ExportFormat>(json, 'format', _exportFormats),
    description: _str(json, 'description'),
    rowCount: _int(json, 'rowCount'),
    status: _enumFromJson<ExportStatus>(json, 'status', _exportStatuses),
    expiresAt: _str(json, 'expiresAt'),
    createdAt: _str(json, 'createdAt'),
    createdBy: _optStr(json, 'createdBy'),
    updatedAt: _optStr(json, 'updatedAt'),
    updatedBy: _optStr(json, 'updatedBy'),
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'reportCode': _enumToJson<ReportKey>(reportCode, _reportKeys),
    'format': _enumToJson<ExportFormat>(format, _exportFormats),
    'description': description,
    'rowCount': rowCount,
    'status': _enumToJson<ExportStatus>(status, _exportStatuses),
    'expiresAt': expiresAt,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}

// ---------------------------------------------------------------------------
// Auditoría (módulo 11)
// ---------------------------------------------------------------------------

class AuditSubject {
  const AuditSubject({required this.type, required this.code});

  final String type;
  final String code;

  factory AuditSubject.fromJson(Map<String, dynamic> json) =>
      AuditSubject(type: _str(json, 'type'), code: _str(json, 'code'));

  Map<String, dynamic> toJson() => <String, dynamic>{
    'type': type,
    'code': code,
  };
}

/// B13: solo eventos sensibles incluyen previousValue/nextValue.
class AuditEvent {
  const AuditEvent({
    required this.code,
    required this.module,
    required this.action,
    required this.actorCode,
    this.subject,
    required this.result,
    required this.sensitive,
    this.previousValue,
    this.nextValue,
    this.reason,
    this.responsibleCode,
    required this.createdAt,
    this.createdBy,
    this.updatedAt,
    this.updatedBy,
  });

  static const int retentionMonths = 12;

  final AuditCode code;
  final String module;
  final String action;
  final String actorCode;
  final AuditSubject? subject;
  final AuditResult result;
  final bool sensitive;
  final Object? previousValue;
  final Object? nextValue;
  final String? reason;

  /// Importante para caja huérfana / revocación (S6, R6).
  final String? responsibleCode;
  final String createdAt;
  final String? createdBy;
  final String? updatedAt;
  final String? updatedBy;

  /// B13: solo eventos sensibles exponen Valor Anterior y Valor Nuevo.
  bool get includesValueDiff => sensitive;

  factory AuditEvent.fromJson(Map<String, dynamic> json) {
    final bool isSensitive = _bool(json, 'sensitive');
    return AuditEvent(
      code: _str(json, 'code'),
      module: _str(json, 'module'),
      action: _str(json, 'action'),
      actorCode: _str(json, 'actorCode'),
      subject: json['subject'] == null
          ? null
          : AuditSubject.fromJson(_map(json['subject'])),
      result: _enumFromJson<AuditResult>(json, 'result', _auditResults),
      sensitive: isSensitive,
      previousValue: isSensitive ? json['previousValue'] : null,
      nextValue: isSensitive ? json['nextValue'] : null,
      reason: _optStr(json, 'reason'),
      responsibleCode: _optStr(json, 'responsibleCode'),
      createdAt: _str(json, 'createdAt'),
      createdBy: _optStr(json, 'createdBy'),
      updatedAt: _optStr(json, 'updatedAt'),
      updatedBy: _optStr(json, 'updatedBy'),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'module': module,
    'action': action,
    'actorCode': actorCode,
    'subject': subject?.toJson(),
    'result': _enumToJson<AuditResult>(result, _auditResults),
    'sensitive': sensitive,
    if (sensitive) 'previousValue': previousValue,
    if (sensitive) 'nextValue': nextValue,
    'reason': reason,
    'responsibleCode': responsibleCode,
    ..._auditableJson(
      createdAt: createdAt,
      createdBy: createdBy,
      updatedAt: updatedAt,
      updatedBy: updatedBy,
    ),
  };
}
