/**
 * Módulos 05–08 — Inventario, POS, Caja y Finanzas.
 *
 * Invariantes centralizadas (Specs v2.3):
 *  - Existencias NUNCA se editan directamente: solo movimientos inmutables (T4).
 *  - Transferencia: stock sale al ENVIAR, entra al RECIBIR; cancelar no afecta.
 *  - Venta: precio/costo/descuento congelados en la línea;efeitos colaterales:
 *    salida de inventario + ingreso de caja SOLO si efectivo + ingreso comercial.
 *  - T9: ingreso comercial ≠ flujo de efectivo; nunca se suman.
 *  - R7: expirar una caja huérfana NUNCA la cierra ni altera su saldo.
 */

import type {
  Auditable, BranchCode, CashMovementCode, CashSessionCode, EmployeeCode, ExpenseCode,
  FinanceCategoryCode, IncomeCode, IsoDateString, Money, MovementCode, PaymentMethodCode,
  ProductCode, ReturnCode, SaleCode, TerminalCode, TransferCode,
} from './common.model';

// ---------------------------------------------------------------------------
// Inventario
// ---------------------------------------------------------------------------

export type InventoryMovementType = 'entrada' | 'salida' | 'ajuste' | 'venta' | 'transferencia' | 'conteo-fisico';

/** MOV-XXX inmutable. Los ajustes registran la DIFERENCIA, no el valor absoluto. */
export interface InventoryMovement extends Auditable {
  code: MovementCode;
  productCode: ProductCode;
  branchCode: BranchCode;
  type: InventoryMovementType;
  quantity: number;
  balanceAfter: number;
  reason: string;
  note?: string;
  automatic: boolean;
  referenceCode?: string;
}

export type TransferStatus = 'pendiente' | 'en-transito' | 'recibida' | 'cancelada' | 'rechazada';

export interface Transfer extends Auditable {
  code: TransferCode;
  productCode: ProductCode;
  originBranchCode: BranchCode;
  destinationBranchCode: BranchCode;
  quantity: number;
  status: TransferStatus;
  sentAt?: IsoDateString;
  receivedAt?: IsoDateString;
  /** Diferencias de recepción → ajuste automático «Conteo físico». */
  receivedQuantity?: number;
}

export type StockAlertType = 'bajo-stock' | 'agotado' | 'transferencia-pendiente' | 'transferencia-transito';

export interface StockAlert {
  type: StockAlertType;
  productCode: ProductCode;
  branchCode: BranchCode;
  message: string;
}

// ---------------------------------------------------------------------------
// POS y ventas
// ---------------------------------------------------------------------------

export interface SaleLine {
  productCode: ProductCode;
  quantity: number;
  /** Precio congelado al confirmar la venta; no se recalcula. */
  unitPrice: Money;
  /** Costo congelado para CMV. Ausencia → utilidad «Estimada». */
  unitCost?: Money;
  discount: Money;
  subtotal: Money;
  reintegrateOnReturn?: boolean;
}

export type SaleStatus = 'borrador' | 'pendiente' | 'confirmada' | 'pendiente-conciliacion' | 'cancelada' | 'devuelta';

export interface Sale extends Auditable {
  code: SaleCode;
  branchCode: BranchCode;
  cashierCode: EmployeeCode;
  terminalCode?: TerminalCode;
  lines: SaleLine[];
  globalDiscount: Money;
  paymentMethodCode: PaymentMethodCode;
  /** Idempotencia: evita cobrar dos veces un reintento (§2.6). */
  paymentTransactionId?: string;
  customerName?: string;
  total: Money;
  status: SaleStatus;
  confirmedAt?: IsoDateString;
}

/**
 * O2/O8: la operación interrumpida se persiste sola, con estado propio,
 * independiente de la sesión. Nunca se registra como venta completada.
 */
export interface PendingSaleOperation {
  code: string;
  ownerCode: EmployeeCode;
  terminalCode: TerminalCode;
  branchCode: BranchCode;
  lines: SaleLine[];
  globalDiscount: Money;
  total: Money;
  paymentMethodCode?: PaymentMethodCode;
  paymentTransactionId?: string;
  stage: 'carrito' | 'preparando-pago' | 'pago-en-procesamiento';
  status: 'recuperable' | 'conciliacion' | 'finalizada' | 'cancelada';
  lastModifiedAt: IsoDateString;
}

export interface Return extends Auditable {
  code: ReturnCode;
  saleCode: SaleCode;
  lines: SaleLine[];
  refundMethodCode: PaymentMethodCode;
  /** E1: cliente es texto libre opcional; entidad pospuesta. */
  customerName?: string;
  total: Money;
}

// ---------------------------------------------------------------------------
// Caja
// ---------------------------------------------------------------------------

export type CashSessionStatus = 'abierta' | 'huérfana' | 'requiere-intervencion' | 'pendiente-arqueo' | 'cerrada';

/** CAJ-XXX pertenece al EMPLEADO, no a la sesión (T6/T26). */
export interface CashSession extends Auditable {
  code: CashSessionCode;
  employeeCode: EmployeeCode;
  branchCode: BranchCode;
  openedAt: IsoDateString;
  initialFund: Money;
  status: CashSessionStatus;
  /** R2/R4: fecha de desconexión y escalamiento; nunca cierra automáticamente. */
  orphanedAt?: IsoDateString;
  interventionRequiredAt?: IsoDateString;
  closedAt?: IsoDateString;
  expectedCash?: Money;
  countedCash?: Money;
  difference?: Money;
}

export type CashMovementType = 'fondo-inicial' | 'venta-efectivo' | 'cancelacion-efectivo' | 'reembolso-efectivo' | 'entrada-manual' | 'salida-manual' | 'contrario';

export interface CashMovement extends Auditable {
  code: CashMovementCode;
  cashSessionCode: CashSessionCode;
  type: CashMovementType;
  amount: Money;
  reason?: string;
  /** «Otro» exige nota (§9.2). */
  note?: string;
  /** Corrección mediante movimiento contrario con referencia; nunca edición. */
  reversesCode?: CashMovementCode;
  /** Efectivo de tarjeta/transferencia NO genera movimiento de caja. */
  affectsPhysicalCash: boolean;
}

/** CAJ-10: cierre por tercero con responsable, motivo y arqueo obligatorios. */
export interface CashAudit {
  cashSessionCode: CashSessionCode;
  responsibleCode: EmployeeCode;
  ownerEmployeeCode: EmployeeCode;
  reason: string;
  expectedCash: Money;
  countedCash: Money;
  difference: Money;
  auditedAt: IsoDateString;
}

/** Fórmula oficial §9.2. Diferencia = contado − esperado. */
export interface CashClosureSummary {
  initialFund: Money;
  cashSales: Money;
  manualIncome: Money;
  cashCancellations: Money;
  cashRefunds: Money;
  manualExpenses: Money;
  expectedCash: Money;
  countedCash: Money;
  difference: Money;
}

// ---------------------------------------------------------------------------
// Finanzas
// ---------------------------------------------------------------------------

export type FinanceMovementKind = 'venta' | 'gasto' | 'ingreso';

/** E19: la categoría implícita «Ventas» no tiene CATF-XXX. */
export interface FinanceCategory {
  code: FinanceCategoryCode | 'VENTAS';
  name: string;
  kind: 'ingreso' | 'gasto' | 'ambas';
  implicit: boolean;
  active: boolean;
}

export interface Income extends Auditable {
  code: IncomeCode;
  branchCode: BranchCode;
  concept: string;
  amount: Money;
  paymentMethodCode: PaymentMethodCode;
  categoryCode?: FinanceCategoryCode;
  /** Ingresos manuales son extraordinarios: las ventas NUNCA se registran aquí. */
  exceptional: true;
  annulledAt?: IsoDateString;
  annulmentReason?: string;
}

export interface Expense extends Auditable {
  code: ExpenseCode;
  branchCode: BranchCode;
  /** E2: «Proveedor / Concepto» = texto libre opcional; entidad pospuesta. */
  concept: string;
  amount: Money;
  paymentMethodCode: PaymentMethodCode;
  categoryCode?: FinanceCategoryCode;
  cashSessionCode?: CashSessionCode;
  /** Sin caja abierta se registra con badge «No vinculado», sin bloquear. */
  linkedToCash: boolean;
  annulledAt?: IsoDateString;
  annulmentReason?: string;
}

/** FIN-01/T9: resultado comercial y flujo de efectivo se exponen por separado. */
export interface FinanceSummary {
  commercialIncome: Money;
  cogs: Money;
  grossProfit: Money;
  grossProfitEstimated: boolean;
  netProfit: Money;
  cashFlow: Money;
}
