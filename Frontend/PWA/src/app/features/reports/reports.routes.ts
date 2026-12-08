import { Routes } from '@angular/router';

/** Módulo 10 — Reportes. Solo se registra REP-01 (centro de reports, mode Solo). */
export const reportesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/reports/reports.component').then((m) => m.ReportesComponent),
  },
  {
    path: 'exportaciones',
    loadComponent: () =>
      import('./pages/exports/exports.component').then((m) => m.ExportacionesComponent),
  },
  {
    path: 'finanzas',
    loadComponent: () =>
      import('./pages/financial-report/financial-report.component').then(
        (m) => m.ReporteFinanzasComponent,
      ),
  },
  {
    path: 'cash',
    loadComponent: () =>
      import('./pages/cash-report/cash-report.component').then((m) => m.ReportecashComponent),
  },
  {
    path: 'inventario',
    loadComponent: () =>
      import('./pages/inventory-report/inventory-report.component').then(
        (m) => m.ReporteInventarioComponent,
      ),
  },
  {
    path: 'cash/:code',
    loadComponent: () =>
      import('./pages/closing-summary/closing-summary.component').then((m) => m.ResumenCierreComponent),
  },
  {
    path: 'ventas',
    loadComponent: () =>
      import('./pages/sales-report/sales-report.component').then((m) => m.ReporteVentasComponent),
  },
];


