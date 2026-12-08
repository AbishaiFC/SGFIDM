/**
 * Módulo 02 / 11 — Negocio, Sucursales y Métodos de pago.
 *
 * Casos límite centralizados aquí (Specs v2.3 §1.6):
 *  - Todo negocio nace con SUC-001 implícita, también en modo Independiente.
 *  - `sucursalesMultiples` no se revierte al archivar (E20).
 *  - En «Con empleados» sin múltiples sucursales, SUC-001 implícita y
 *    selectores ocultos (E10).
 *  - B14/E9: la sucursal única se edita en CONF-02, no en SUC-04.
 */

import type { Archivable, Auditable, BranchCode, IsoDateString, PaymentMethodCode } from './common.model';

/** T13: el modo del negocio son DOS flags persistentes, no un enum. */
export interface BusinessModeFlags {
  sucursalesMultiples: boolean;
  empleadosRegistrados: boolean;
}

export type BusinessModeLabel = 'Independiente' | 'Con sucursales' | 'Con empleados' | 'Con sucursales y empleados';

export interface Business extends Auditable {
  code: string;
  name: string;
  currency: string;
  flags: BusinessModeFlags;
  /** Figma: la moneda se fija una vez existen movimientos (§13.2). */
  currencyLocked: boolean;
  state: 'pending_config' | 'pending_first_sale' | 'operational';
  implicitBranchCode: BranchCode;
}

export interface Branch extends Archivable, Auditable {
  code: BranchCode;
  /** Nombre opcional; único entre sucursales activas cuando se define. */
  name?: string;
  address?: string;
  phone?: string;
  /** CONF-02 absorbe dirección/teléfono cuando solo hay una sucursal. */
  isImplicit: boolean;
  /** SUC-05: métodos globales desactivables por sucursal. */
  disabledPaymentMethods: PaymentMethodCode[];
  /** C8 pendiente: precios por sucursal. Estructura preparada, regla pendiente. */
  priceOverrides: Record<string, number>;
}

export interface PaymentMethod extends Archivable, Auditable {
  code: PaymentMethodCode;
  name: string;
  /** Efectivo no se archiva (§13.2). */
  isCash: boolean;
  affectsCash: boolean;
  globalEnabled: boolean;
}

/** B1/T40: comprobante térmico por defecto, A4 solo exportaciones/historial. */
export interface ReceiptConfig {
  format: 'thermal-80' | 'thermal-58' | 'a4';
  printerName?: string;
  issuerName: string;
  issuerAddress?: string;
  issuerPhone?: string;
  /** T17: leyenda no desactivable. */
  nonFiscalLegend: string;
  legendEnabled: true;
}

/** Parámetros de seguridad. T25: los cambios no son retroactivos. */
export interface SecurityConfig {
  passwordMinLength: number;
  passwordRequiresUppercase: boolean;
  passwordRequiresDigit: boolean;
  posInactivityMinutes: number;
  pinLength: number;
  maxFailedAttempts: number;
  orphanCashNotifyAfterHours: number;
  orphanCashInterventionAfterHours: number;
  orphanCashEscalateAfterHours: number;
  auditRetentionMonths: number;
  /** R7: prohibición de cierre automático NO configurable. */
  autoCloseOrphanCash: false;
}

export interface BusinessSettings {
  business: Business;
  branches: Branch[];
  paymentMethods: PaymentMethod[];
  receipt: ReceiptConfig;
  security: SecurityConfig;
  updatedAt: IsoDateString;
}
