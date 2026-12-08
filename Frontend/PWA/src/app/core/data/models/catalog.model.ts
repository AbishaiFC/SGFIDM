/**
 * Módulo 04 — Productos y Categorías.
 *
 * Figma «Notas de consolidación v2.3 · MÓDULO 04»:
 *  - Producto nuevo = stock 0 en TODAS las sucursales (T10).
 *  - Precios por sucursal viven en SUC-05, no en el detalle del producto.
 *  - PROD-XXX inmutable, nunca reutilizado; archivado reversible.
 *  - Categorías opcionales, se archivan (no eliminan), no se archivan con
 *    productos activos asignados; sin categorías predefinidas.
 *  - Sin costo → «Sin costo registrado»; utilidad «Estimada».
 *  - Historial de precio/costo inmutable con Valor Anterior/Nuevo (B13/T4).
 */

import type { Archivable, Auditable, BranchCode, CategoryCode, EmployeeCode, IsoDateString, Money, ProductCode } from './common.model';

export type StockState = 'Con stock' | 'Bajo stock' | 'Agotado' | 'Sin alerta';

export interface Product extends Archivable, Auditable {
  code: ProductCode;
  name: string;
  description?: string;
  barcode?: string;
  categoryCode?: CategoryCode;
  unitOfMeasure?: string;
  imageUrl?: string;
  salePrice: Money;
  /** Opcional. Ausencia → «Sin costo registrado» (§6.2). */
  acquisitionCost?: Money;
  /** Umbral GLOBAL por producto; el umbral por sucursal está fuera de alcance. */
  minimumStock?: number;
  /** Existencia consolidada. El detalle por sucursal vive en `Stock`. */
  stock: number;
  stockState: StockState;
}

export interface ProductCategory extends Archivable, Auditable {
  code: CategoryCode;
  name: string;
  description?: string;
  activeProductsCount: number;
}

/** Historial inmutable: nunca se edita, solo se consulta (T4). */
export interface PriceHistoryEntry {
  code: string;
  productCode: ProductCode;
  field: 'salePrice' | 'acquisitionCost';
  previousValue: Money | null;
  newValue: Money | null;
  changedAt: IsoDateString;
  changedBy: EmployeeCode;
}

/** T10: catálogo global, existencias por sucursal. */
export interface Stock {
  productCode: ProductCode;
  branchCode: BranchCode;
  quantity: number;
  minimumStock?: number;
  updatedAt: IsoDateString;
}
