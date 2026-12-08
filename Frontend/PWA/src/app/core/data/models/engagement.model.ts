/**
 * Módulos 01 / 09 / 10 / 11 — Dashboard, Notificaciones, Reportes,
 * Exportaciones, Auditoría.
 *
 * Figma «Notas de consolidación v2.3 · MÓDULO 09» y «REGLAS DE INTERFAZ
 * CONFIRMADAS»:
 *  - Abrir NOT-01 NO marca leído; abrir NOT-02 SÍ marca leída.
 *  - Descartar solo en Media/Baja y no resuelta; Alta nunca se descarta ni
 *    se agrega cuando es entidad única.
 *  - Resolver navega a la entidad, NO cambia el estado (salvo excepción C6).
 *  - NOT-03: solo Propietario; canales Correo/Push «Próximamente».
 *  - Umbrales con rango validado: 4–48 h · 1–15 d · 1–7 d. Retención 90 días.
 */

import type {
  AuditCode, Auditable, BranchCode, DateRangeKey, EmployeeCode, ExportCode,
  IsoDateString, NotificationCode, ProductCode, RoleCode,
} from './common.model';
import type { ModuleKey, PermissionKey } from './identity.model';

// ---------------------------------------------------------------------------
// Dashboard (módulo 01)
// ---------------------------------------------------------------------------

/** W4: críticos solo se ocultan; opcionales se ocultan y eliminan. */
export type WidgetKind = 'critical' | 'optional';

export type WidgetKey =
  | 'cash-status'
  | 'requires-attention'
  | 'sales-today'
  | 'branch-comparison'
  | 'top-products'
  | 'quick-actions'
  | 'low-stock'
  | 'out-of-stock'
  | 'pending-transfers'
  | 'employee-activity'
  | 'shift-sales';

export interface WidgetDefinition {
  key: WidgetKey;
  label: string;
  kind: WidgetKind;
  /** UC6: roles personalizados solo ven widgets con permiso de lectura. */
  requiredPermission?: PermissionKey;
  /** W9: preset según modo de negocio. */
  presets: Array<'independiente' | 'con-sucursales' | 'con-empleados'>;
  route?: string;
}

/** G5: persiste en la BASE DE DATOS asociada a la cuenta, no al dispositivo. */
export interface WidgetPreference {
  accountCode: EmployeeCode;
  order: WidgetKey[];
  hidden: WidgetKey[];
  deleted: WidgetKey[];
  updatedAt: IsoDateString;
}

export interface TourProgress {
  accountCode: EmployeeCode;
  roleCode: RoleCode;
  completed: boolean;
  skipped: boolean;
  step: number;
  restartedAt?: IsoDateString;
}

/** CE1/CE7: primera venta por usuario, 5 s, variante reduced-motion. */
export interface CelebrationState {
  accountCode: EmployeeCode;
  consumed: boolean;
  durationMs: 5000;
}

export interface DashboardIndicator {
  eyebrow: string;
  value: string;
  delta: string;
  range: DateRangeKey;
}

export interface DashboardAlert {
  title: string;
  detail: string;
  route: string;
  action: string;
  priority: 'alta' | 'media' | 'baja';
}

// ---------------------------------------------------------------------------
// Notificaciones (módulo 09)
// ---------------------------------------------------------------------------

export type NotificationPriority = 'alta' | 'media' | 'baja';
export type NotificationState = 'generada' | 'leida' | 'descartada' | 'resuelta';

export interface Notification {
  code: NotificationCode;
  type: string;
  priority: NotificationPriority;
  branchCode: BranchCode;
  title: string;
  message: string;
  state: NotificationState;
  createdAt: IsoDateString;
  readAt?: IsoDateString;
  discardedAt?: IsoDateString;
  /** T15: puntero a la entidad de origen; NO es la fuente de verdad. */
  sourceEntity?: { module: ModuleKey; code: string };
  /** Alta sobre entidad única no se agrega. */
  aggregateKey?: string;
}

export interface NotificationChannelPreference {
  channel: 'in-app' | 'email' | 'push';
  enabled: boolean;
  comingSoon?: boolean;
}

export interface NotificationPreference {
  type: string;
  enabled: boolean;
  /** Alta: bloqueado, no desactivable (global y por sucursal). */
  locked: boolean;
}

/** NOT-03: solo el Propietario configura; resto solo lee/descarta. */
export interface NotificationPreferences {
  ownerOnly: true;
  channels: NotificationChannelPreference[];
  types: NotificationPreference[];
  /** Umbrales validados: 4–48 h · 1–15 d · 1–7 d. */
  thresholds: { aggregationHours: number; discardRegenerationDays: number; retentionDays: number };
}

// ---------------------------------------------------------------------------
// Reportes y exportaciones (módulo 10)
// ---------------------------------------------------------------------------

/** T20: encabezado contextual obligatorio, viaja en exportaciones. */
export interface ReportContextHeader {
  period: string;
  branches: BranchCode[];
  filters: Array<{ key: string; label: string; value: string }>;
  generatedAt: IsoDateString;
  userCode: EmployeeCode;
  currency: string;
}

export type ReportKey = 'rep-02' | 'rep-03' | 'rep-04' | 'rep-05';

export interface ReportDefinition {
  code: ReportKey;
  title: string;
  description: string;
  route: string;
  requiresPermission: PermissionKey;
}

export type ExportFormat = 'csv' | 'xlsx';

export interface ExportRequest {
  reportCode: ReportKey;
  format: ExportFormat;
  separator: ',' | ';';
  includeTotals: boolean;
  header: ReportContextHeader;
  rowCount: number;
  maxRows: 50000;
}

/** EXP-XXX: solo metadatos, archivos NO almacenados, retención 90 días. */
export interface ExportRecord extends Auditable {
  code: ExportCode;
  reportCode: ReportKey;
  format: ExportFormat;
  description: string;
  rowCount: number;
  status: 'generada' | 'retenida' | 'descartada';
  expiresAt: IsoDateString;
}

// ---------------------------------------------------------------------------
// Auditoría (módulo 11)
// ---------------------------------------------------------------------------

/** B13: solo eventos sensibles incluyen previousValue/nextValue. */
export interface AuditEvent extends Auditable {
  code: AuditCode;
  module: ModuleKey;
  action: string;
  actorCode: EmployeeCode;
  subject?: { type: string; code: string };
  result: 'ok' | 'error';
  sensitive: boolean;
  previousValue?: unknown;
  nextValue?: unknown;
  reason?: string;
  /** Importante para caja huérfana / revocación (S6, R6). */
  responsibleCode?: EmployeeCode;
}

/** §13.3: catálogo cerrado de operaciones auditables. Normal sales NO se auditan. */
export type AuditedAction =
  | 'auth.login' | 'auth.login-failed' | 'auth.block' | 'auth.unlock'
  | 'auth.password-reset' | 'auth.phone-link' | 'auth.session-revoke'
  | 'auth.pin-change' | 'auth.cash-recovery'
  | 'suc.create' | 'suc.update' | 'suc.archive' | 'suc.reactivate'
  | 'emp.create' | 'emp.update' | 'emp.role-change' | 'emp.account-toggle'
  | 'roles.create' | 'roles.permissions-change' | 'roles.delete'
  | 'prod.create' | 'prod.update' | 'prod.price-change' | 'prod.cost-change'
  | 'inv.movement' | 'inv.adjustment' | 'inv.transfer'
  | 'pos.cancel' | 'pos.return' | 'pos.refund-method-change'
  | 'caj.open' | 'caj.close' | 'caj.third-party-close' | 'caj.difference'
  | 'fin.create' | 'fin.annul' | 'rep.export' | 'not.preferences' | 'conf.change';

/** Referencia al producto para el widget «Top productos más vendidos». */
export interface TopProduct {
  productCode: ProductCode;
  label: string;
  units: number;
  amount: number;
}
