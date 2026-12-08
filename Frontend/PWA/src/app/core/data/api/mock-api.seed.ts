/**
 * ÚNICA fuente de verdad de los datos mock.
 *
 * Las vistas ya no definen arreglos: todos los datos (incluidos Roles,
 * Permisos, límites y casos límite) se sirven desde aquí a través de
 * `MockApiInterceptor`. `catalogo.fixture.ts` se conserva como semilla
 * canónica de productos por compatibilidad con sus tests.
 */

import { CATALOGO_MOCK } from '../../services/data/mock/catalogo.fixture';
import type { ApiResource } from './api-routes';
import type { CategoryCode, ProductCode } from '../models/common.model';
import type {
  Account, AuditEvent, Branch, Business, BusinessSettings, CashMovement, CashSession,
  DashboardAlert, DashboardIndicator, Employee, Expense, ExportRecord, FinanceCategory,
  Income, InventoryMovement, Notification, NotificationPreferences, PaymentMethod,
  PendingSaleOperation, Permission, PriceHistoryEntry, Product, ProductCategory,
  ReportDefinition, Role, Sale, Session, Stock, StockAlert, Terminal, Transfer, WidgetDefinition,
  WidgetPreference,
} from '../models';

const NOW = '2026-12-07T09:00:00.000Z';

// ---------------------------------------------------------------------------
// Permisos y roles — Figma PWA/Sketches + Specs v2.3 §1.2, §1.8, G10/G11
// ---------------------------------------------------------------------------

export const PERMISSIONS: Permission[] = [
  { key: 'pos.operate', label: 'Operar POS', module: '06', description: 'Requiere sesión, sucursal activa y caja abierta.', sensitive: false },
  { key: 'pos.sale.cancel', label: 'Cancelar venta', module: '06', description: 'Con caja cerrada exige Propietario y ajuste explícito (E5).', sensitive: true },
  { key: 'pos.refund.method.change', label: 'Cambiar método de reembolso', module: '06', description: 'Solo Propietario/Supervisor, con auditoría.', sensitive: true },
  { key: 'pos.pending.resolve', label: 'Resolver operación pendiente', module: '06', description: 'POS-11: resolver/cancelar con motivo y auditoría.', sensitive: true },
  { key: 'cash.open', label: 'Abrir caja', module: '07', description: 'Una sola caja abierta por empleado.', sensitive: false },
  { key: 'cash.movements', label: 'Registrar movimientos de caja', module: '07', description: '«Otro» exige nota; corrección con movimiento contrario.', sensitive: false },
  { key: 'cash.close.own', label: 'Cerrar caja propia', module: '07', description: 'Arqueo propio con diferencia = contado − esperado.', sensitive: true },
  { key: 'cash.close.third-party', label: 'Arquear/cerrar caja de tercero', module: '07', description: 'CAJ-10: responsable, motivo, conteo y diferencias.', sensitive: true },
  { key: 'cash.orphan.recover', label: 'Recuperar caja huérfana', module: '00', description: 'AUTH-14: solo el empleado propietario.', sensitive: false },
  { key: 'inventory.view', label: 'Consultar inventario', module: '05', description: 'Existencias por sucursal activa.', sensitive: false },
  { key: 'inventory.manage', label: 'Movimientos y transferencias', module: '05', description: 'Existencias nunca editables directamente.', sensitive: true },
  { key: 'inventory.delete', label: 'Eliminar movimientos / cancelar transferencias', module: '05', description: 'G10: oculto salvo autorización o supervisión.', sensitive: true },
  { key: 'inventory.transfers', label: 'Gestionar transferencias', module: '05', description: 'Stock sale al enviar, entra al recibir.', sensitive: false },
  { key: 'products.view', label: 'Consultar catálogo', module: '04', description: 'Catálogo global; existencias por sucursal.', sensitive: false },
  { key: 'products.create', label: 'Registrar producto', module: '04', description: 'G10: formulario simplificado sin costos para operadores.', sensitive: false },
  { key: 'products.edit', label: 'Editar producto', module: '04', description: 'PROD-XXX inmutable; archivado reversible.', sensitive: false },
  { key: 'products.price.update', label: 'Cambiar precio', module: '04', description: 'Genera historial inmutable con Valor Anterior/Nuevo.', sensitive: true },
  { key: 'products.delete', label: 'Archivar/eliminar producto o categoría', module: '04', description: 'G10: requiere autorización o rol de supervisión.', sensitive: true },
  { key: 'categories.manage', label: 'Administrar categorías', module: '04', description: 'Solo en Productos; no hay entrada en Configuración.', sensitive: false },
  { key: 'employees.view', label: 'Consultar empleados', module: '03', description: 'Supervisor: solo los de su sucursal (EMP-05).', sensitive: false },
  { key: 'employees.manage', label: 'Gestionar empleados', module: '03', description: 'Cuenta y empleado son entidades separadas.', sensitive: true },
  { key: 'roles.manage', label: 'Gestionar roles y permisos', module: '03', description: 'Figma EMP-06: dueño no editable; predefinidos no eliminables.', sensitive: true },
  { key: 'account.unlock', label: 'Desbloqueo administrativo', module: '03', description: 'Nadie se desbloquea a sí mismo; exclusivo del Administrador.', sensitive: true },
  { key: 'session.revoke', label: 'Revocar sesiones', module: '11', description: 'S6: responsable, fecha, hora y motivo; caja queda huérfana.', sensitive: true },
  { key: 'reports.view', label: 'Consultar reportes', module: '10', description: 'Solo lectura, acotado a sucursal activa.', sensitive: false },
  { key: 'report.export', label: 'Exportar CSV/XLSX', module: '10', description: 'G11: permiso explícito; sin él la acción se oculta.', sensitive: true },
  { key: 'audit.view', label: 'Consultar auditoría', module: '11', description: 'Delegación pendiente; hoy solo Propietario.', sensitive: true },
  { key: 'config.manage', label: 'Administrar configuración', module: '11', description: 'Delegación pendiente; hoy solo Propietario.', sensitive: true },
  { key: 'branches.manage', label: 'Gestionar sucursales', module: '02', description: 'B14: sucursal única se edita en CONF-02.', sensitive: true },
  { key: 'notifications.configure', label: 'Configurar notificaciones', module: '09', description: 'NOT-03: solo Propietario.', sensitive: true },
  { key: 'branch.supervise', label: 'Supervisión de sucursal', module: '01', description: 'G3: excepción al filtro propio del Cajero en Semana/Mes.', sensitive: false },
  { key: 'destructive.override', label: 'Acciones destructivas con autorización', module: '00', description: 'G10: clave de autorización o rol de supervisión.', sensitive: true },
  { key: 'sales.view.all', label: 'Ver ventas de la sucursal', module: '10', description: 'B4: consolidado + selector por empleado.', sensitive: false },
  { key: 'sales.view.own', label: 'Ver solo ventas propias', module: '10', description: 'B3: filtro FIJO e inamovible por EMP-XXX.', sensitive: false },
  { key: 'widgets.customize', label: 'Personalizar widgets', module: '01', description: 'W6/T35: solo Administrador en este MVP.', sensitive: false },
  { key: 'costs.view', label: 'Ver costos y márgenes', module: '08', description: 'G10: oculto para Usuario común.', sensitive: true },
];

export const ROLES: Role[] = [
  {
    code: 'ROL-ADMIN', name: 'Propietario', kind: 'owner',
    description: 'Administrador técnico. Permisos totales, no editable, no eliminable.',
    permissions: PERMISSIONS.map((p) => p.key),
    scope: { branches: 'all', sales: 'consolidated', showCosts: true, customizeWidgets: true, showDestructive: true, configureNotifications: true },
    editable: false, deletable: false, accountsCount: 1, createdAt: NOW,
  },
  {
    code: 'ROL-CAJERO', name: 'Cajero', kind: 'predefined',
    description: 'Opera POS con caja abierta y sucursal activa; filtro fijo por EMP-XXX (B3).',
    permissions: ['pos.operate', 'cash.open', 'cash.movements', 'cash.close.own', 'cash.orphan.recover', 'inventory.view', 'products.view', 'reports.view', 'sales.view.own'],
    scope: { branches: 'active', sales: 'own', showCosts: false, customizeWidgets: false, showDestructive: false, configureNotifications: false },
    editable: true, deletable: false, accountsCount: 2, createdAt: NOW,
  },
  {
    code: 'ROL-ALMACENISTA', name: 'Almacenista', kind: 'predefined',
    description: 'Movimientos y transferencias en sucursales asignadas; sin costos (G10).',
    permissions: ['inventory.view', 'inventory.manage', 'inventory.transfers', 'products.view', 'products.create', 'reports.view'],
    scope: { branches: 'assigned', sales: 'own', showCosts: false, customizeWidgets: false, showDestructive: false, configureNotifications: false },
    editable: true, deletable: false, accountsCount: 1, createdAt: NOW,
  },
  {
    code: 'ROL-SUPERVISOR', name: 'Supervisor', kind: 'predefined',
    description: 'Todo lo operativo de su sucursal; puede intervenir cajas de terceros (B4).',
    permissions: ['pos.operate', 'pos.refund.method.change', 'pos.pending.resolve', 'cash.open', 'cash.movements', 'cash.close.own', 'cash.close.third-party', 'inventory.view', 'inventory.manage', 'inventory.transfers', 'inventory.delete', 'products.view', 'products.edit', 'products.create', 'employees.view', 'reports.view', 'report.export', 'sales.view.all', 'destructive.override'],
    scope: { branches: 'active', sales: 'selectable', showCosts: false, customizeWidgets: false, showDestructive: true, configureNotifications: false },
    editable: true, deletable: false, accountsCount: 1, createdAt: NOW,
  },
];

// ---------------------------------------------------------------------------
// Organización
// ---------------------------------------------------------------------------

const BUSINESS: Business = {
  code: 'BUS-001', name: 'Mi negocio', currency: 'MXN', currencyLocked: false,
  flags: { sucursalesMultiples: true, empleadosRegistrados: true },
  state: 'operational', implicitBranchCode: 'SUC-001', createdAt: NOW,
};

const BRANCHES: Branch[] = [
  { code: 'SUC-001', name: 'Centro', address: 'Av. Principal 123', phone: '55 1234 5678', isImplicit: true, disabledPaymentMethods: [], priceOverrides: {}, activo: true, createdAt: NOW },
  { code: 'SUC-002', name: 'Norte', isImplicit: false, disabledPaymentMethods: [], priceOverrides: {}, activo: true, createdAt: NOW },
  { code: 'SUC-003', name: 'Sur', isImplicit: false, disabledPaymentMethods: [], priceOverrides: {}, activo: true, createdAt: NOW },
];

const PAYMENT_METHODS: PaymentMethod[] = [
  { code: 'MP-001', name: 'Efectivo', isCash: true, affectsCash: true, globalEnabled: true, activo: true, createdAt: NOW },
  { code: 'MP-002', name: 'Tarjeta', isCash: false, affectsCash: false, globalEnabled: true, activo: true, createdAt: NOW },
  { code: 'MP-003', name: 'Transferencia', isCash: false, affectsCash: false, globalEnabled: true, activo: true, createdAt: NOW },
];

const EMPLOYEES: Employee[] = [
  { code: 'EMP-003', fullName: 'Ana López', phone: '55 1111 1111', email: 'ana@minegocio.mx', position: 'Propietaria', branchCodes: ['SUC-001', 'SUC-002', 'SUC-003'], defaultBranchCode: 'SUC-001', status: 'active', accountCode: 'EMP-003', roleCode: 'ROL-ADMIN', activo: true, createdAt: NOW },
  { code: 'EMP-004', fullName: 'Carlos Mendoza', phone: '55 2222 2222', email: 'carlos@minegocio.mx', position: 'Cajero', branchCodes: ['SUC-001'], defaultBranchCode: 'SUC-001', status: 'active', accountCode: 'EMP-004', roleCode: 'ROL-CAJERO', activo: true, createdAt: NOW },
  { code: 'EMP-005', fullName: 'Luis Ruiz', phone: '55 3333 3333', position: 'Almacenista', branchCodes: ['SUC-002'], defaultBranchCode: 'SUC-002', status: 'active', accountCode: 'EMP-005', roleCode: 'ROL-ALMACENISTA', activo: true, createdAt: NOW },
  { code: 'EMP-007', fullName: 'Marta Soto', phone: '55 4444 4444', position: 'Supervisora', branchCodes: ['SUC-001', 'SUC-003'], defaultBranchCode: 'SUC-001', status: 'active', accountCode: 'EMP-007', roleCode: 'ROL-SUPERVISOR', activo: true, createdAt: NOW },
];

const ACCOUNTS: Account[] = EMPLOYEES.filter((e) => e.accountCode).map((e) => ({
  code: e.code, status: 'active', failedAttempts: 0, pinFailedAttempts: 0,
  pinHash: e.code === 'EMP-004' ? 'hash-6digits' : undefined,
  linkedPhone: e.phone, lastSuccessfulAccess: NOW,
}));

const SESSIONS: Session[] = [
  { id: 'SES-001', accountCode: 'EMP-003', roleCode: 'ROL-ADMIN', activeBranchCode: 'SUC-001', startedAt: NOW, expiresAt: '2026-12-07T21:00:00.000Z', lastActivityAt: NOW, status: 'active' },
];

const TERMINALS: Terminal[] = [
  { code: 'TER-001', label: 'Terminal POS · Centro', branchCode: 'SUC-001', registered: true, rememberDevice: false },
];

// ---------------------------------------------------------------------------
// Catálogo (semilla canónica reutilizada)
// ---------------------------------------------------------------------------

const SALE_PRICES: Record<string, number> = { 'PROD-018': 185, 'PROD-019': 180, 'PROD-022': 95, 'PROD-031': 42, 'PROD-067': 165 };

const PRODUCTS: Product[] = CATALOGO_MOCK.map((p) => ({
  code: p.code as ProductCode,
  name: p.name,
  barcode: p.codeBarras,
  categoryCode: (p.categoria === 'Café y té' ? 'CAT-001' : p.categoria === 'Panadería' ? 'CAT-002' : p.categoria === 'Accesorios' ? 'CAT-003' : 'CAT-004') as CategoryCode,
  salePrice: SALE_PRICES[p.code] ?? 0,
  acquisitionCost: undefined,
  minimumStock: p.minimo,
  stock: p.existencias,
  stockState: p.existencias === 0 ? 'Agotado' : p.existencias < p.minimo ? 'Bajo stock' : 'Con stock',
  activo: true,
  createdAt: NOW,
}));

const CATEGORIES: ProductCategory[] = [
  { code: 'CAT-001', name: 'Café y té', description: 'Granos, café molido y té.', activeProductsCount: 2, activo: true, createdAt: NOW },
  { code: 'CAT-002', name: 'Panadería', activeProductsCount: 1, activo: true, createdAt: NOW },
  { code: 'CAT-003', name: 'Accesorios', activeProductsCount: 1, activo: true, createdAt: NOW },
  { code: 'CAT-004', name: 'Bebidas', activeProductsCount: 1, activo: true, createdAt: NOW },
];

const PRICE_HISTORY: PriceHistoryEntry[] = PRODUCTS.slice(0, 2).map((p, i) => ({
  code: `AUD-00${i + 1}`, productCode: p.code, field: 'salePrice',
  previousValue: p.salePrice - 10, newValue: p.salePrice,
  changedAt: NOW, changedBy: 'EMP-003',
}));

const STOCK: Stock[] = PRODUCTS.map((p) => ({ productCode: p.code, branchCode: 'SUC-001', quantity: p.stock, minimumStock: p.minimumStock, updatedAt: NOW }));

const INVENTORY_MOVEMENTS: InventoryMovement[] = [
  { code: 'MOV-381', productCode: 'PROD-018', branchCode: 'SUC-001', type: 'entrada', quantity: 24, balanceAfter: 18, reason: 'Compra', automatic: false, createdAt: NOW, createdBy: 'EMP-005' },
  { code: 'MOV-380', productCode: 'PROD-019', branchCode: 'SUC-001', type: 'venta', quantity: -2, balanceAfter: 3, reason: 'Venta VTA-1043', automatic: true, referenceCode: 'VTA-1043', createdAt: NOW },
];

const TRANSFERS: Transfer[] = [
  { code: 'TRF-001', productCode: 'PROD-031', originBranchCode: 'SUC-002', destinationBranchCode: 'SUC-001', quantity: 10, status: 'en-transito', sentAt: NOW, createdAt: NOW },
];

const STOCK_ALERTS: StockAlert[] = PRODUCTS.filter((p) => p.stockState !== 'Con stock').map((p) => ({
  type: p.stockState === 'Agotado' ? 'agotado' : 'bajo-stock',
  productCode: p.code, branchCode: 'SUC-001',
  message: `${p.name} · ${p.code} · existencias ${p.stock} / mínimo ${p.minimumStock}`,
}));

// ---------------------------------------------------------------------------
// Ventas, caja y finanzas
// ---------------------------------------------------------------------------

const SALES: Sale[] = [
  {
    code: 'VTA-1043', branchCode: 'SUC-001', cashierCode: 'EMP-004', terminalCode: 'TER-001',
    lines: PRODUCTS.slice(0, 3).map((p) => ({ productCode: p.code, quantity: 1, unitPrice: p.salePrice, discount: 0, subtotal: p.salePrice })),
    globalDiscount: 86, paymentMethodCode: 'MP-001', customerName: 'María López',
    total: 774, status: 'confirmada', confirmedAt: '2026-11-08T10:42:00.000Z', createdAt: '2026-11-08T10:42:00.000Z',
  },
];

const PENDING_SALES: PendingSaleOperation[] = [
  { code: 'VTA-PEND-0042', ownerCode: 'EMP-004', terminalCode: 'TER-001', branchCode: 'SUC-001', lines: [], globalDiscount: 0, total: 520, stage: 'carrito', status: 'recuperable', lastModifiedAt: NOW },
];

const CASH_SESSIONS: CashSession[] = [
  { code: 'CAJ-002', employeeCode: 'EMP-004', branchCode: 'SUC-001', openedAt: NOW, initialFund: 500, status: 'huérfana', orphanedAt: NOW, createdAt: NOW },
];

const CASH_MOVEMENTS: CashMovement[] = [
  { code: 'MOVC-001', cashSessionCode: 'CAJ-002', type: 'fondo-inicial', amount: 500, affectsPhysicalCash: true, createdAt: NOW },
  { code: 'MOVC-002', cashSessionCode: 'CAJ-002', type: 'venta-efectivo', amount: 774, affectsPhysicalCash: true, createdAt: NOW },
];

const FINANCE_CATEGORIES: FinanceCategory[] = [
  { code: 'VENTAS', name: 'Ventas', kind: 'ingreso', implicit: true, active: true },
  { code: 'CATF-001', name: 'Insumos', kind: 'gasto', implicit: false, active: true },
  { code: 'CATF-002', name: 'Servicios', kind: 'gasto', implicit: false, active: true },
];

const INCOMES: Income[] = [
  { code: 'ING-00018', branchCode: 'SUC-001', concept: 'Ingreso extraordinario', amount: 1200, paymentMethodCode: 'MP-002', exceptional: true, createdAt: NOW },
];

const EXPENSES: Expense[] = [
  { code: 'GAS-00049', branchCode: 'SUC-001', concept: 'OXXO · bolsas y empaque', amount: 650, paymentMethodCode: 'MP-001', categoryCode: 'CATF-001', linkedToCash: false, createdAt: NOW },
];

// ---------------------------------------------------------------------------
// Notificaciones, reportes, dashboard y auditoría
// ---------------------------------------------------------------------------

const NOTIFICATIONS: Notification[] = [
  { code: 'NOT-101', type: 'bajo-stock', priority: 'alta', branchCode: 'SUC-001', title: 'Productos con bajo stock', message: '3 productos por debajo del mínimo', state: 'generada', createdAt: NOW, sourceEntity: { module: '05', code: 'PROD-019' }, aggregateKey: 'bajo-stock:SUC-001' },
  { code: 'NOT-102', type: 'caja-huerfana', priority: 'alta', branchCode: 'SUC-001', title: 'Caja huérfana', message: 'CAJ-002 sin sesión activa desde las 09:00', state: 'generada', createdAt: NOW, sourceEntity: { module: '07', code: 'CAJ-002' } },
  { code: 'NOT-103', type: 'venta', priority: 'media', branchCode: 'SUC-001', title: 'Venta registrada', message: 'VTA-1043 · $774.00', state: 'leida', createdAt: NOW, readAt: NOW, sourceEntity: { module: '06', code: 'VTA-1043' } },
];

const NOTIFICATION_PREFERENCES: NotificationPreferences[] = [{
  ownerOnly: true,
  channels: [
    { channel: 'in-app', enabled: true },
    { channel: 'email', enabled: false, comingSoon: true },
    { channel: 'push', enabled: false, comingSoon: true },
  ],
  types: [
    { type: 'alta', enabled: true, locked: true },
    { type: 'media', enabled: true, locked: false },
    { type: 'baja', enabled: true, locked: false },
  ],
  thresholds: { aggregationHours: 24, discardRegenerationDays: 7, retentionDays: 90 },
}];

const REPORT_DEFINITIONS: ReportDefinition[] = [
  { code: 'rep-02', title: 'Ventas', description: 'B3/B4: filtro propio del Cajero o consolidado por empleado.', route: '/reports/sales', requiresPermission: 'reports.view' },
  { code: 'rep-03', title: 'Inventario', description: 'Por sucursal activa.', route: '/reports/inventory', requiresPermission: 'reports.view' },
  { code: 'rep-04', title: 'Caja', description: 'Diferencia por sesión, nunca suma.', route: '/reports/cash', requiresPermission: 'reports.view' },
  { code: 'rep-05', title: 'Finanzas', description: 'Ingreso comercial separado del flujo de efectivo.', route: '/reports/financial', requiresPermission: 'reports.view' },
];

const EXPORTS: ExportRecord[] = [
  { code: 'EXP-010', reportCode: 'rep-02', format: 'xlsx', description: 'Ventas · octubre 2026', rowCount: 1284, status: 'retenida', expiresAt: '2027-03-07T00:00:00.000Z', createdAt: NOW },
];

const AUDIT: AuditEvent[] = [
  { code: 'AUD-014', module: '04', action: 'prod.price-change', actorCode: 'EMP-003', subject: { type: 'PROD-018', code: 'PROD-018' }, result: 'ok', sensitive: true, previousValue: 175, nextValue: 185, createdAt: NOW },
  { code: 'AUD-013', module: '03', action: 'roles.permissions-change', actorCode: 'EMP-003', subject: { type: 'ROL-SUPERVISOR', code: 'ROL-SUPERVISOR' }, result: 'ok', sensitive: true, previousValue: ['reports.view'], nextValue: ['reports.view', 'report.export'], createdAt: NOW },
];

const WIDGETS: WidgetDefinition[] = [
  { key: 'cash-status', label: 'Estado de Caja Activa', kind: 'critical', presets: ['independiente', 'con-sucursales', 'con-empleados'] },
  { key: 'requires-attention', label: 'Requiere tu Atención', kind: 'critical', presets: ['independiente', 'con-sucursales', 'con-empleados'] },
  { key: 'sales-today', label: 'Ventas del Día', kind: 'optional', presets: ['independiente'] },
  { key: 'branch-comparison', label: 'Comparativa entre Sucursales', kind: 'optional', presets: ['con-sucursales'] },
  { key: 'top-products', label: 'Top Productos Más Vendidos', kind: 'optional', presets: ['independiente', 'con-sucursales'] },
  { key: 'quick-actions', label: 'Acceso Rápido a Operaciones', kind: 'optional', presets: ['independiente', 'con-sucursales', 'con-empleados'] },
  { key: 'low-stock', label: 'Bajo Stock y Agotados', kind: 'critical', requiredPermission: 'inventory.view', presets: ['con-empleados'] },
  { key: 'pending-transfers', label: 'Transferencias Pendientes', kind: 'critical', requiredPermission: 'inventory.transfers', presets: ['con-empleados'] },
  { key: 'employee-activity', label: 'Actividad de Empleados', kind: 'optional', presets: ['con-empleados'] },
  { key: 'shift-sales', label: 'Ventas del Turno', kind: 'optional', requiredPermission: 'pos.operate', presets: ['con-empleados'] },
];

const WIDGET_PREFERENCES: WidgetPreference[] = [{
  accountCode: 'EMP-003',
  order: ['cash-status', 'requires-attention', 'sales-today', 'quick-actions'],
  hidden: [], deleted: [], updatedAt: NOW,
}];

const DASHBOARD_INDICATORS: DashboardIndicator[] = [
  { eyebrow: 'VENTAS DEL DÍA', value: '$6,240', delta: '+12% vs ayer', range: 'hoy' },
  { eyebrow: 'TRANSACCIONES', value: '18', delta: '+3 vs ayer', range: 'hoy' },
  { eyebrow: 'INGRESOS − GASTOS', value: '$4,210', delta: 'Ingresos $6,240 · Gastos $2,030', range: 'hoy' },
  { eyebrow: 'UTILIDAD BRUTA ESTIMADA', value: '$3,180', delta: '', range: 'hoy' },
];

const DASHBOARD_ALERTS: DashboardAlert[] = [
  { title: 'Productos con bajo stock', detail: '3 productos por debajo del mínimo', route: '/inventory/alerts', action: 'Ir a Inventario', priority: 'alta' },
  { title: 'Productos agotados', detail: '2 productos sin existencias', route: '/inventory/alerts', action: 'Ir a Inventario', priority: 'alta' },
  { title: 'Caja pendiente de cierre', detail: 'La Caja de ayer sigue abierta', route: '/cash', action: 'Ir a Caja', priority: 'media' },
];

const SETTINGS: BusinessSettings[] = [{
  business: BUSINESS,
  branches: BRANCHES,
  paymentMethods: PAYMENT_METHODS,
  receipt: {
    format: 'thermal-80', issuerName: BUSINESS.name, issuerAddress: BRANCHES[0].address,
    issuerPhone: BRANCHES[0].phone, nonFiscalLegend: 'No válido como factura', legendEnabled: true,
  },
  security: {
    passwordMinLength: 8, passwordRequiresUppercase: true, passwordRequiresDigit: true,
    posInactivityMinutes: 15, pinLength: 6, maxFailedAttempts: 5,
    orphanCashNotifyAfterHours: 2, orphanCashInterventionAfterHours: 24,
    orphanCashEscalateAfterHours: 48, auditRetentionMonths: 12, autoCloseOrphanCash: false,
  },
  updatedAt: NOW,
}];

/** Semilla completa; el interceptor la clona antes de entregarla. */
export const MOCK_SEED: Record<ApiResource, unknown[]> = {
  business: [BUSINESS],
  branches: BRANCHES,
  'payment-methods': PAYMENT_METHODS,
  employees: EMPLOYEES,
  accounts: ACCOUNTS,
  roles: ROLES,
  permissions: PERMISSIONS,
  sessions: SESSIONS,
  terminals: TERMINALS,
  products: PRODUCTS,
  categories: CATEGORIES,
  'price-history': PRICE_HISTORY,
  stock: STOCK,
  'inventory-movements': INVENTORY_MOVEMENTS,
  transfers: TRANSFERS,
  'stock-alerts': STOCK_ALERTS,
  sales: SALES,
  'pending-sales': PENDING_SALES,
  returns: [],
  'cash-sessions': CASH_SESSIONS,
  'cash-movements': CASH_MOVEMENTS,
  incomes: INCOMES,
  expenses: EXPENSES,
  'finance-categories': FINANCE_CATEGORIES,
  notifications: NOTIFICATIONS,
  'notification-preferences': NOTIFICATION_PREFERENCES,
  'report-definitions': REPORT_DEFINITIONS,
  exports: EXPORTS,
  audit: AUDIT,
  widgets: WIDGETS,
  'widget-preferences': WIDGET_PREFERENCES,
  'dashboard-indicators': DASHBOARD_INDICATORS,
  'dashboard-alerts': DASHBOARD_ALERTS,
  settings: SETTINGS,
};
