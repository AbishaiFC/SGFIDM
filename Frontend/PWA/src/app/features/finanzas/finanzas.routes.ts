import { Routes } from '@angular/router';

/** Module 08 — Finance. Only FIN-08 is registered (drawer, Solo mode). */
export const finanzasRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/resumen-financiero/resumen-financiero.component').then(
        (m) => m.ResumenFinancieroComponent,
      ),
  },
  {
    path: 'gastos',
    loadComponent: () =>
      import('./pages/gastos/gastos.component').then((m) => m.GastosComponent),
  },
  {
    path: 'gastos/registrar',
    loadComponent: () =>
      import('./pages/registrar-gasto/registrar-gasto.component').then(
        (m) => m.RegistrarGastoComponent,
      ),
  },
  {
    path: 'ingresos',
    loadComponent: () =>
      import('./pages/ingresos/ingresos.component').then((m) => m.IngresosComponent),
  },
  {
    path: 'ingresos/registrar',
    loadComponent: () =>
      import('./pages/registrar-ingreso/registrar-ingreso.component').then(
        (m) => m.RegistrarIngresoComponent,
      ),
  },
  {
    path: 'categorias',
    loadComponent: () =>
      import('./pages/categorias-financieras/categorias-financieras.component').then(
        (m) => m.CategoriasFinancierasComponent,
      ),
  },
  {
    path: 'movimientos',
    loadComponent: () =>
      import('./pages/movimientos-financieros/movimientos-financieros.component').then(
        (m) => m.MovimientosFinancierosComponent,
      ),
  },
  {
    path: 'movimientos/:codigo',
    loadComponent: () =>
      import('./pages/detalle-movimiento/detalle-movimiento.component').then(
        (m) => m.DetalleMovimientoComponent,
      ),
  },
  {
    path: 'analisis',
    loadComponent: () =>
      import('./pages/analisis-rentabilidad/analisis-rentabilidad.component').then(
        (m) => m.AnalisisRentabilidadComponent,
      ),
  },
];
