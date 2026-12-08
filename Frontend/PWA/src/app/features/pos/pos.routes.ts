import { Routes } from '@angular/router';

export const posRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/pos-terminal/pos-terminal.component').then((m) => m.PosTerminalComponent) },
  { path: 'historial', loadComponent: () => import('./pages/sales-history/sales-history.component').then((m) => m.HistorialVentasComponent) },
  { path: 'ventas/:folio', loadComponent: () => import('./pages/sale-detail/sale-detail.component').then((m) => m.DetalleVentaComponent) },
];


