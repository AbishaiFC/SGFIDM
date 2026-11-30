import { Routes } from '@angular/router';

/** Módulo 02 — Sucursales (SUC-01..07). Modo Con sucursales. */
export const sucursalesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/sucursales/sucursales.component').then((m) => m.SucursalesComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/registrar-sucursal/registrar-sucursal.component').then(
        (m) => m.RegistrarSucursalComponent,
      ),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/detalle-sucursal/detalle-sucursal.component').then(
        (m) => m.DetalleSucursalComponent,
      ),
  },
];
