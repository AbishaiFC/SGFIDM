import { Routes } from '@angular/router';

export const posRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/pos-terminal/pos-terminal.component').then((m) => m.PosTerminalComponent) },
  { path: 'historial', loadComponent: () => import('./pages/historial-ventas/historial-ventas.component').then((m) => m.HistorialVentasComponent) },
  { path: 'ventas/:folio', loadComponent: () => import('./pages/detalle-venta/detalle-venta.component').then((m) => m.DetalleVentaComponent) },
];
