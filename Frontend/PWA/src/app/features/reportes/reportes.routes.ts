import { Routes } from '@angular/router';

/** Módulo 10 — Reportes. Solo se registra REP-01 (centro de reportes, modo Solo). */
export const reportesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/reportes/reportes.component').then((m) => m.ReportesComponent),
  },
  {
    path: 'exportaciones',
    loadComponent: () =>
      import('./pages/exportaciones/exportaciones.component').then((m) => m.ExportacionesComponent),
  },
  {
    path: 'finanzas',
    loadComponent: () =>
      import('./pages/reporte-finanzas/reporte-finanzas.component').then(
        (m) => m.ReporteFinanzasComponent,
      ),
  },
  {
    path: 'caja',
    loadComponent: () =>
      import('./pages/reporte-caja/reporte-caja.component').then((m) => m.ReporteCajaComponent),
  },
  {
    path: 'inventario',
    loadComponent: () =>
      import('./pages/reporte-inventario/reporte-inventario.component').then(
        (m) => m.ReporteInventarioComponent,
      ),
  },
  {
    path: 'caja/:codigo',
    loadComponent: () =>
      import('./pages/resumen-cierre/resumen-cierre.component').then((m) => m.ResumenCierreComponent),
  },
  {
    path: 'ventas',
    loadComponent: () =>
      import('./pages/reporte-ventas/reporte-ventas.component').then((m) => m.ReporteVentasComponent),
  },
];
