// Ticket FL-F1-02 — Modelos de identidad, roles y permisos.
// Specs v2.3 §1.2/§1.8/§2.8 · Figma EMP-06 (190:10649) · base Android 360 × 800 dp.
//
// Empleado (persona) ≠ Cuenta (identidad) ≠ Sesión (autorización) ≠ Terminal.
// Un empleado sin cuenta NO tiene rol asignado.

typedef EntityCode = String;
typedef EmployeeCode = String;
typedef RoleCode = String;
typedef SessionCode = String;
typedef TerminalCode = String;
typedef PermissionKey = String;

/// Claves canónicas. Las tres explícitas en la spec son report.export,
/// audit.view y config.manage; el resto formaliza reglas que antes vivían
/// como texto en las vistas (B3/B4, G10/G11, T35, NOT-03…).
abstract final class PermissionKeys {
  static const String posOperate = 'pos.operate';
  static const String posSaleCancel = 'pos.sale.cancel';
  static const String posRefundMethodChange = 'pos.refund.method.change';
  static const String posPendingResolve = 'pos.pending.resolve';
  static const String cashOpen = 'cash.open';
  static const String cashMovements = 'cash.movements';
  static const String cashCloseOwn = 'cash.close.own';
  static const String cashCloseThirdParty = 'cash.close.third-party';
  static const String cashOrphanRecover = 'cash.orphan.recover';
  static const String inventoryView = 'inventory.view';
  static const String inventoryManage = 'inventory.manage';
  static const String inventoryDelete = 'inventory.delete';
  static const String inventoryTransfers = 'inventory.transfers';
  static const String productsView = 'products.view';
  static const String productsCreate = 'products.create';
  static const String productsEdit = 'products.edit';
  static const String productsPriceUpdate = 'products.price.update';
  static const String productsDelete = 'products.delete';
  static const String categoriesManage = 'categories.manage';
  static const String employeesView = 'employees.view';
  static const String employeesManage = 'employees.manage';
  static const String rolesManage = 'roles.manage';
  static const String accountUnlock = 'account.unlock';
  static const String sessionRevoke = 'session.revoke';
  static const String reportsView = 'reports.view';
  static const String reportExport = 'report.export';
  static const String auditView = 'audit.view';
  static const String configManage = 'config.manage';
  static const String branchesManage = 'branches.manage';
  static const String notificationsConfigure = 'notifications.configure';
  static const String branchSupervise = 'branch.supervise';
  static const String destructiveOverride = 'destructive.override';
  static const String salesViewAll = 'sales.view.all';
  static const String salesViewOwn = 'sales.view.own';
  static const String widgetsCustomize = 'widgets.customize';
  static const String costsView = 'costs.view';

  static const List<String> all = <String>[
    posOperate,
    posSaleCancel,
    posRefundMethodChange,
    posPendingResolve,
    cashOpen,
    cashMovements,
    cashCloseOwn,
    cashCloseThirdParty,
    cashOrphanRecover,
    inventoryView,
    inventoryManage,
    inventoryDelete,
    inventoryTransfers,
    productsView,
    productsCreate,
    productsEdit,
    productsPriceUpdate,
    productsDelete,
    categoriesManage,
    employeesView,
    employeesManage,
    rolesManage,
    accountUnlock,
    sessionRevoke,
    reportsView,
    reportExport,
    auditView,
    configManage,
    branchesManage,
    notificationsConfigure,
    branchSupervise,
    destructiveOverride,
    salesViewAll,
    salesViewOwn,
    widgetsCustomize,
    costsView,
  ];
}

// ---------------------------------------------------------------------------
// Helpers de serialización
// ---------------------------------------------------------------------------

Map<String, dynamic> _asMap(Object? value) => (value as Map).cast<String, dynamic>();

String _str(Map<String, dynamic> json, String key) => json[key] as String;

String? _optStr(Map<String, dynamic> json, String key) => json[key] as String?;

bool _bool(Map<String, dynamic> json, String key) => json[key] as bool;

int _int(Map<String, dynamic> json, String key) => (json[key] as num).toInt();

List<String> _strList(Map<String, dynamic> json, String key) =>
    (json[key] as List<dynamic>? ?? <dynamic>[]).cast<String>();

T _enum<T extends Enum>(Map<String, dynamic> json, String key, List<T> values) =>
    values.firstWhere((T v) => v.name == json[key], orElse: () => values.first);

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum RoleKind { owner, predefined, custom }

enum EmployeeStatus { active, archived }

enum AccountStatus { active, blocked, disabled }

enum SessionStatus { active, revoked, expired, closed }

enum ScopeBranches { all, active, assigned }

enum SalesScope { own, selectable, consolidated }

enum TokenPurpose {
  emailVerification,
  passwordRecovery,
  employeeInvitation,
  otp,
  temporaryPassword,
}

// ---------------------------------------------------------------------------
// Permiso y rol
// ---------------------------------------------------------------------------

class Permission {
  const Permission({
    required this.key,
    required this.label,
    required this.module,
    required this.description,
    required this.sensitive,
  });

  final PermissionKey key;
  final String label;
  final String module;
  final String description;
  final bool sensitive;

  factory Permission.fromJson(Map<String, dynamic> json) => Permission(
        key: _str(json, 'key'),
        label: _str(json, 'label'),
        module: _str(json, 'module'),
        description: _str(json, 'description'),
        sensitive: _bool(json, 'sensitive'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'key': key,
        'label': label,
        'module': module,
        'description': description,
        'sensitive': sensitive,
      };
}

/// Alcance operativo del rol. Centraliza B3/B4, G10/G11 y T35.
class RoleScope {
  const RoleScope({
    required this.branches,
    required this.sales,
    required this.showCosts,
    required this.customizeWidgets,
    required this.showDestructive,
    required this.configureNotifications,
  });

  final ScopeBranches branches;
  final SalesScope sales;
  final bool showCosts;
  final bool customizeWidgets;
  final bool showDestructive;
  final bool configureNotifications;

  factory RoleScope.fromJson(Map<String, dynamic> json) => RoleScope(
        branches: _enum<ScopeBranches>(json, 'branches', ScopeBranches.values),
        sales: _enum<SalesScope>(json, 'sales', SalesScope.values),
        showCosts: _bool(json, 'showCosts'),
        customizeWidgets: _bool(json, 'customizeWidgets'),
        showDestructive: _bool(json, 'showDestructive'),
        configureNotifications: _bool(json, 'configureNotifications'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'branches': branches.name,
        'sales': sales.name,
        'showCosts': showCosts,
        'customizeWidgets': customizeWidgets,
        'showDestructive': showDestructive,
        'configureNotifications': configureNotifications,
      };
}

class Role {
  const Role({
    required this.code,
    required this.name,
    required this.kind,
    required this.description,
    required this.permissions,
    required this.scope,
    required this.editable,
    required this.deletable,
    required this.accountsCount,
    required this.createdAt,
  });

  final RoleCode code;
  final String name;
  final RoleKind kind;
  final String description;
  final List<PermissionKey> permissions;
  final RoleScope scope;
  final bool editable;
  final bool deletable;
  final int accountsCount;
  final String createdAt;

  factory Role.fromJson(Map<String, dynamic> json) => Role(
        code: _str(json, 'code'),
        name: _str(json, 'name'),
        kind: _enum<RoleKind>(json, 'kind', RoleKind.values),
        description: _str(json, 'description'),
        permissions: _strList(json, 'permissions'),
        scope: RoleScope.fromJson(_asMap(json['scope'])),
        editable: _bool(json, 'editable'),
        deletable: _bool(json, 'deletable'),
        accountsCount: _int(json, 'accountsCount'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'name': name,
        'kind': kind.name,
        'description': description,
        'permissions': permissions,
        'scope': scope.toJson(),
        'editable': editable,
        'deletable': deletable,
        'accountsCount': accountsCount,
        'createdAt': createdAt,
      };
}

// ---------------------------------------------------------------------------
// Empleado, cuenta, sesión, terminal y token
// ---------------------------------------------------------------------------

class Employee {
  const Employee({
    required this.code,
    required this.fullName,
    required this.phone,
    this.email,
    this.position,
    required this.branchCodes,
    this.defaultBranchCode,
    required this.status,
    required this.accountCode,
    this.roleCode,
    required this.activo,
    required this.createdAt,
  });

  final EmployeeCode code;
  final String fullName;
  final String phone;
  final String? email;
  final String? position;
  final List<String> branchCodes;
  final String? defaultBranchCode;
  final EmployeeStatus status;
  final EmployeeCode? accountCode;
  final RoleCode? roleCode;
  final bool activo;
  final String createdAt;

  /// Figma EMP-06: los roles se asignan a cuentas, nunca a empleados.
  bool get hasAccount => accountCode != null;

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        code: _str(json, 'code'),
        fullName: _str(json, 'fullName'),
        phone: _str(json, 'phone'),
        email: _optStr(json, 'email'),
        position: _optStr(json, 'position'),
        branchCodes: _strList(json, 'branchCodes'),
        defaultBranchCode: _optStr(json, 'defaultBranchCode'),
        status: _enum<EmployeeStatus>(json, 'status', EmployeeStatus.values),
        accountCode: _optStr(json, 'accountCode'),
        roleCode: _optStr(json, 'roleCode'),
        activo: _bool(json, 'activo'),
        createdAt: _str(json, 'createdAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'position': position,
        'branchCodes': branchCodes,
        'defaultBranchCode': defaultBranchCode,
        'status': status.name,
        'accountCode': accountCode,
        'roleCode': roleCode,
        'activo': activo,
        'createdAt': createdAt,
      };
}

class Account {
  const Account({
    required this.code,
    required this.status,
    required this.failedAttempts,
    this.lastSuccessfulAccess,
    this.pinHash,
    required this.pinFailedAttempts,
    this.pinBlockedUntil,
    this.linkedPhone,
    this.passwordUpdatedAt,
    this.temporaryPasswordExpiresAt,
    this.activeSessionCode,
  });

  final EmployeeCode code;
  final AccountStatus status;
  final int failedAttempts;
  final String? lastSuccessfulAccess;
  final String? pinHash;
  final int pinFailedAttempts;
  final String? pinBlockedUntil;
  final String? linkedPhone;
  final String? passwordUpdatedAt;
  final String? temporaryPasswordExpiresAt;
  final SessionCode? activeSessionCode;

  /// C4: 5 intentos → bloqueo administrativo, sin desbloqueo automático.
  bool get isBlocked => status == AccountStatus.blocked;

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        code: _str(json, 'code'),
        status: _enum<AccountStatus>(json, 'status', AccountStatus.values),
        failedAttempts: _int(json, 'failedAttempts'),
        lastSuccessfulAccess: _optStr(json, 'lastSuccessfulAccess'),
        pinHash: _optStr(json, 'pinHash'),
        pinFailedAttempts: _int(json, 'pinFailedAttempts'),
        pinBlockedUntil: _optStr(json, 'pinBlockedUntil'),
        linkedPhone: _optStr(json, 'linkedPhone'),
        passwordUpdatedAt: _optStr(json, 'passwordUpdatedAt'),
        temporaryPasswordExpiresAt: _optStr(json, 'temporaryPasswordExpiresAt'),
        activeSessionCode: _optStr(json, 'activeSessionCode'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'status': status.name,
        'failedAttempts': failedAttempts,
        'lastSuccessfulAccess': lastSuccessfulAccess,
        'pinHash': pinHash,
        'pinFailedAttempts': pinFailedAttempts,
        'pinBlockedUntil': pinBlockedUntil,
        'linkedPhone': linkedPhone,
        'passwordUpdatedAt': passwordUpdatedAt,
        'temporaryPasswordExpiresAt': temporaryPasswordExpiresAt,
        'activeSessionCode': activeSessionCode,
      };
}

class Session {
  const Session({
    required this.id,
    required this.accountCode,
    required this.roleCode,
    required this.activeBranchCode,
    this.terminalCode,
    required this.startedAt,
    required this.expiresAt,
    required this.lastActivityAt,
    required this.status,
    this.revokedAt,
    this.revocationReason,
  });

  final SessionCode id;
  final EmployeeCode accountCode;
  final RoleCode roleCode;
  final String activeBranchCode;
  final TerminalCode? terminalCode;
  final String startedAt;
  final String expiresAt;
  final String lastActivityAt;
  final SessionStatus status;
  final String? revokedAt;
  final String? revocationReason;

  /// T5/T26: revocar no cierra la caja ni cancela la operación.
  bool get isActive => status == SessionStatus.active;

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: _str(json, 'id'),
        accountCode: _str(json, 'accountCode'),
        roleCode: _str(json, 'roleCode'),
        activeBranchCode: _str(json, 'activeBranchCode'),
        terminalCode: _optStr(json, 'terminalCode'),
        startedAt: _str(json, 'startedAt'),
        expiresAt: _str(json, 'expiresAt'),
        lastActivityAt: _optStr(json, 'lastActivityAt') ?? _str(json, 'startedAt'),
        status: _enum<SessionStatus>(json, 'status', SessionStatus.values),
        revokedAt: _optStr(json, 'revokedAt'),
        revocationReason: _optStr(json, 'revocationReason'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'accountCode': accountCode,
        'roleCode': roleCode,
        'activeBranchCode': activeBranchCode,
        'terminalCode': terminalCode,
        'startedAt': startedAt,
        'expiresAt': expiresAt,
        'lastActivityAt': lastActivityAt,
        'status': status.name,
        'revokedAt': revokedAt,
        'revocationReason': revocationReason,
      };
}

class Terminal {
  const Terminal({
    required this.code,
    required this.label,
    required this.branchCode,
    required this.registered,
    required this.rememberDevice,
  });

  final TerminalCode code;
  final String label;
  final String branchCode;
  final bool registered;
  final bool rememberDevice;

  factory Terminal.fromJson(Map<String, dynamic> json) => Terminal(
        code: _str(json, 'code'),
        label: _str(json, 'label'),
        branchCode: _str(json, 'branchCode'),
        registered: _bool(json, 'registered'),
        rememberDevice: _bool(json, 'rememberDevice'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'code': code,
        'label': label,
        'branchCode': branchCode,
        'registered': registered,
        'rememberDevice': rememberDevice,
      };
}

class AccessToken {
  const AccessToken({
    required this.token,
    required this.purpose,
    required this.expiresAt,
    this.usedAt,
  });

  final String token;
  final TokenPurpose purpose;
  final String expiresAt;
  final String? usedAt;

  factory AccessToken.fromJson(Map<String, dynamic> json) => AccessToken(
        token: _str(json, 'token'),
        purpose: _enum<TokenPurpose>(json, 'purpose', TokenPurpose.values),
        expiresAt: _str(json, 'expiresAt'),
        usedAt: _optStr(json, 'usedAt'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'token': token,
        'purpose': purpose.name,
        'expiresAt': expiresAt,
        'usedAt': usedAt,
      };
}

class LoginResult {
  const LoginResult({
    required this.session,
    required this.account,
    required this.employee,
    required this.role,
    required this.requiresBranchSelection,
    this.pendingCashCode,
    required this.businessState,
  });

  final Session session;
  final Account account;
  final Employee employee;
  final Role role;
  final bool requiresBranchSelection;
  final String? pendingCashCode;
  final String businessState;

  factory LoginResult.fromJson(Map<String, dynamic> json) => LoginResult(
        session: Session.fromJson(_asMap(json['session'])),
        account: Account.fromJson(_asMap(json['account'])),
        employee: Employee.fromJson(_asMap(json['employee'])),
        role: Role.fromJson(_asMap(json['role'])),
        requiresBranchSelection: _bool(json, 'requiresBranchSelection'),
        pendingCashCode: _optStr(json, 'pendingCashCode'),
        businessState: _str(json, 'businessState'),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'session': session.toJson(),
        'account': account.toJson(),
        'employee': employee.toJson(),
        'role': role.toJson(),
        'requiresBranchSelection': requiresBranchSelection,
        'pendingCashCode': pendingCashCode,
        'businessState': businessState,
      };
}
