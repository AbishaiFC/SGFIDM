import { Routes } from '@angular/router';

/** Módulo 05 — Inventario. Solo se registra INV-01 (existencias generales). */
export const inventarioRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/inventory/inventory.component').then((m) => m.InventarioComponent),
  },
  {
    path: 'alertas',
    loadComponent: () =>
      import('./pages/stock-alerts/stock-alerts.component').then((m) => m.AlertasStockComponent),
  },
  {
    path: 'movimientos',
    loadComponent: () =>
      import('./pages/movement-history/movement-history.component').then(
        (m) => m.HistorialMovimientosComponent,
      ),
  },
  {
    path: 'movimientos/registrar',
    loadComponent: () =>
      import('./pages/register-movement/register-movement.component').then(
        (m) => m.RegistrarMovimientoComponent,
      ),
  },
  {
    path: ':codigo',
    loadComponent: () =>
      import('./pages/stock-detail/stock-detail.component').then(
        (m) => m.DetalleExistenciasComponent,
      ),
  },
];


