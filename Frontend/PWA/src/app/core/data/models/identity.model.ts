/**
 * Módulo 00 / 03 — Empleado, Cuenta, Sesión, Terminal, Roles y Permisos.
 *
 * Separación crítica (Specs v2.3 §2.8): Empleado (persona) ≠ Cuenta (identidad)
 * ≠ Sesión (autorización temporal) ≠ Terminal (dispositivo). Un empleado puede
 * existir sin cuenta; reactivar el empleado NO reactiva la cuenta.
 *
 * Fuente Figma · PWA/Sketches:
 *  - EMP-06 «Notas»: Propietario no editable/eliminable; predefinidos editables
 *    en permisos pero no eliminables; personalizados eliminables solo sin
 *    cuentas; roles se asignan a cuentas, no a empleados; cambios de permisos
 *    afectan de inmediato a todas las cuentas del rol.
 *  - Flujos C/D/E «Permisos y límites»: Cajero, Almacenista y Supervisor.
 */

import type { Archivable, Auditable, BranchCode, EmployeeCode, IsoDateString, RoleCode, SessionCode, TerminalCode } from './common.model';

// ---------------------------------------------------------------------------
// Permisos
// ---------------------------------------------------------------------------

/**
 * Claves canónicas de permisos. Las tres explícitas en la spec son
 * `report.export`, `audit.view` y `config.manage`; el resto formaliza reglas
 * que hoy están only-in-view (B3/B4, G10, G11, T35, etc.).
 */
export type PermissionKey =
  | 'pos.operate'
  | 'pos.sale.cancel'
  | 'pos.refund.method.change'
  | 'pos.pending.resolve'
  | 'cash.open'
  | 'cash.movements'
  | 'cash.close.own'
  | 'cash.close.third-party'
  | 'cash.orphan.recover'
  | 'inventory.view'
  | 'inventory.manage'
  | 'inventory.delete'
  | 'inventory.transfers'
  | 'products.view'
  | 'products.create'
  | 'products.edit'
  | 'products.price.update'
  | 'products.delete'
  | 'categories.manage'
  | 'employees.view'
  | 'employees.manage'
  | 'roles.manage'
  | 'account.unlock'
  | 'session.revoke'
  | 'reports.view'
  | 'report.export'
  | 'audit.view'
  | 'config.manage'
  | 'branches.manage'
  | 'notifications.configure'
  | 'branch.supervise'
  | 'destructive.override'
  | 'sales.view.all'
  | 'sales.view.own'
  | 'widgets.customize'
  | 'costs.view';

export type ModuleKey = '00' | '01' | '02' | '03' | '04' | '05' | '06' | '07' | '08' | '09' | '10' | '11';

export interface Permission {
  key: PermissionKey;
  label: string;
  module: ModuleKey;
  description: string;
  /** Cambiar este permiso dispara auditoría con Valor Anterior/Nuevo (B13). */
  sensitive: boolean;
}

/** Tipo de rol. §1.2: Propietario no editable, predefinidos no eliminables. */
export type RoleKind = 'owner' | 'predefined' | 'custom';

/**
 * Reglas de alcance que hoy están dispersas en las vistas:
 *  - Cajero: filtro FIJO por su EMP-XXX en sucursal activa (B3).
 *  - Supervisor/Admin: consolidado + selector por empleado (B4).
 *  - Almacenista: sucursales asignadas; sin costos (G10).
 */
export interface RoleScope {
  /** Sucursales sobre las que opera. */
  branches: 'all' | 'active' | 'assigned';
  /** Filtro de ventas/reportes. */
  sales: 'own' | 'selectable' | 'consolidated';
  /** Ver datos sensibles de rentabilidad. G10: oculto para operadores. */
  showCosts: boolean;
  /** Puede modificar disposición de widgets. W6/T35: solo Administrador. */
  customizeWidgets: boolean;
  /** Puede ver acciones destructivas sin autorización adicional. */
  showDestructive: boolean;
  /** Configura notificaciones (NOT-03: solo Propietario). */
  configureNotifications: boolean;
}

export interface Role extends Auditable {
  code: RoleCode;
  name: string;
  kind: RoleKind;
  description: string;
  permissions: PermissionKey[];
  scope: RoleScope;
  /** §1.2: false solo para el rol Propietario. */
  editable: boolean;
  /** false para Propietario y predefinidos; custom solo sin cuentas asignadas. */
  deletable: boolean;
  accountsCount: number;
}

// ---------------------------------------------------------------------------
// Empleado y Cuenta (entidades separadas)
// ---------------------------------------------------------------------------

export type EmployeeStatus = 'active' | 'archived';

export interface Employee extends Archivable, Auditable {
  code: EmployeeCode;
  fullName: string;
  phone: string;
  email?: string;
  position?: string;
  branchCodes: BranchCode[];
  defaultBranchCode?: BranchCode;
  status: EmployeeStatus;
  /** null = empleado sin cuenta: no tiene rol asignado (Figma EMP-06). */
  accountCode: EmployeeCode | null;
  roleCode?: RoleCode;
}

export type AccountStatus = 'active' | 'blocked' | 'disabled';

export interface Account {
  code: EmployeeCode;
  status: AccountStatus;
  failedAttempts: number;
  lastSuccessfulAccess?: IsoDateString;
  /** PIN de 6 dígitos almacenado como hash; nunca texto plano (§2.7). */
  pinHash?: string;
  pinFailedAttempts: number;
  pinBlockedUntil?: IsoDateString;
  linkedPhone?: string;
  passwordUpdatedAt?: IsoDateString;
  temporaryPasswordExpiresAt?: IsoDateString;
  /** Cuenta = única sesión activa (S1). */
  activeSessionCode?: SessionCode;
}

export type TokenPurpose = 'email-verification' | 'password-recovery' | 'employee-invitation' | 'otp' | 'temporary-password';

/** T12: tokens independientes, un solo uso, vigencias distintas. */
export interface AccessToken {
  token: string;
  purpose: TokenPurpose;
  expiresAt: IsoDateString;
  usedAt?: IsoDateString;
}

export interface Terminal {
  code: TerminalCode;
  label: string;
  branchCode: BranchCode;
  registered: boolean;
  /** B10: registrar terminal no permite «recordar dispositivo». */
  rememberDevice: boolean;
}

// ---------------------------------------------------------------------------
// Sesión
// ---------------------------------------------------------------------------

export type SessionStatus = 'active' | 'revoked' | 'expired' | 'closed';

/**
 * T5/T26: revocar la sesión no cierra la caja ni cancela la venta.
 * La sesión representa «quién puede operar ahora».
 */
export interface Session {
  id: SessionCode;
  accountCode: EmployeeCode;
  roleCode: RoleCode;
  activeBranchCode: BranchCode;
  terminalCode?: TerminalCode;
  startedAt: IsoDateString;
  expiresAt: IsoDateString;
  lastActivityAt: IsoDateString;
  status: SessionStatus;
  revokedAt?: IsoDateString;
  revocationReason?: string;
}

export interface LoginRequest {
  /** Correo para Propietario; código EMP-XXX para empleado. */
  identifier: string;
  password?: string;
  otp?: string;
  terminalCode?: TerminalCode;
}

export interface LoginResult {
  session: Session;
  account: Account;
  employee: Employee;
  role: Role;
  /** AUTH-13: obligatorio con 2+ sucursales asignadas. */
  requiresBranchSelection: boolean;
  /** AUTH-14: caja abierta sin sesión activa. */
  pendingCashCode?: string;
  /** §3.1: pending_config | pending_first_sale | operational. */
  businessState: 'pending_config' | 'pending_first_sale' | 'operational';
}
