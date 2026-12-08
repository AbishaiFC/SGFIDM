/**
 * Tipos compartidos por todos los modelos del dominio SGFIDM.
 *
 * Regla transversal (Specs v2.3 §1.3 / T1 / T2): el código es el identificador
 * real y el nombre es dato de presentación. Todo modelo persistible expone
 * `code`; las referencias entre entidades usan siempre el código.
 */

export type BranchCode = `SUC-${string}`;
export type EmployeeCode = `EMP-${string}`;
export type ProductCode = `PROD-${string}`;
export type CategoryCode = `CAT-${string}`;
export type MovementCode = `MOV-${string}`;
export type TransferCode = `TRF-${string}`;
export type SaleCode = `VTA-${string}`;
export type ReturnCode = `DEV-${string}`;
export type CashSessionCode = `CAJ-${string}`;
export type CashMovementCode = `MOVC-${string}`;
export type IncomeCode = `ING-${string}`;
export type ExpenseCode = `GAS-${string}`;
export type FinanceCategoryCode = `CATF-${string}`;
export type PaymentMethodCode = `MP-${string}`;
export type AuditCode = `AUD-${string}`;
export type NotificationCode = `NOT-${string}`;
export type ExportCode = `EXP-${string}`;
export type RoleCode = `ROL-${string}` | 'ROL-ADMIN' | 'ROL-CAJERO' | 'ROL-ALMACENISTA' | 'ROL-SUPERVISOR';
export type TerminalCode = `TER-${string}`;
export type SessionCode = `SES-${string}`;

/** Fecha serializada por la API (ISO 8601). Los repositorios la convierten a Date. */
export type IsoDateString = string;

/** Estado de archivado. T3: nunca se elimina, solo se archiva o se anula. */
export interface Archivable {
  activo: boolean;
  archivedAt?: IsoDateString;
}

/** Trazabilidad mínima exigida por auditoría (§13.3). */
export interface Auditable {
  createdAt: IsoDateString;
  createdBy?: EmployeeCode;
  updatedAt?: IsoDateString;
  updatedBy?: EmployeeCode;
}

/** Respuesta genérica de la API mock (y del backend futuro). */
export interface ApiCollectionResponse<T> {
  items: T[];
  total: number;
  page: number;
  pageSize: number;
}

export interface ApiErrorBody {
  status: number;
  message: string;
  code?: string;
  details?: Record<string, unknown>;
}

/** Estado de carga compartido por los ViewModels. */
export type LoadStatus = 'idle' | 'loading' | 'ready' | 'error';

/** Unidad monetaria: siempre número, formateo en la vista. */
export type Money = number;

/** Alcance de consulta. T37 / G11: por defecto acotado a la sucursal activa. */
export type DataScope = 'all' | 'business' | 'active-branch' | 'assigned-branches' | 'own';

export type DateRangeKey = 'hoy' | 'semana' | 'mes';

export interface DateRange {
  key: DateRangeKey;
  from: IsoDateString;
  to: IsoDateString;
}
