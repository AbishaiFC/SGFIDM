import { Routes } from '@angular/router';

/** Módulo 08 — Finanzas. Solo se registra FIN-08 (drawer, modo Solo). */
export const finanzasRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/financial-summary/financial-summary.component').then(
        (m) => m.ResumenFinancieroComponent,
      ),
  },
  {
    path: 'gastos',
    loadComponent: () =>
      import('./pages/expenses/expenses.component').then((m) => m.GastosComponent),
  },
  {
    path: 'gastos/registrar',
    loadComponent: () =>
      import('./pages/register-expense/register-expense.component').then(
        (m) => m.RegistrarGastoComponent,
      ),
  },
  {
    path: 'ingresos',
    loadComponent: () =>
      import('./pages/income/income.component').then((m) => m.IngresosComponent),
  },
  {
    path: 'ingresos/registrar',
    loadComponent: () =>
      import('./pages/register-income/register-income.component').then(
        (m) => m.RegistrarIngresoComponent,
      ),
  },
  {
    path: 'categorias',
    loadComponent: () =>
      import('./pages/financial-categories/financial-categories.component').then(
        (m) => m.CategoriasFinancierasComponent,
      ),
  },
  {
    path: 'movimientos',
    loadComponent: () =>
      import('./pages/financial-movements/financial-movements.component').then(
        (m) => m.MovimientosFinancierosComponent,
      ),
  },
  {
    path: 'movimientos/:codigo',
    loadComponent: () =>
      import('./pages/movement-detail/movement-detail.component').then(
        (m) => m.DetalleMovimientoComponent,
      ),
  },
  {
    path: 'analisis',
    loadComponent: () =>
      import('./pages/profitability-analysis/profitability-analysis.component').then(
        (m) => m.AnalisisRentabilidadComponent,
      ),
  },
];


