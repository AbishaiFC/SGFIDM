import { Routes } from '@angular/router';

/** Módulo 02 — Sucursales (SUC-01..07). Modo Con sucursales. */
export const sucursalesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/branches/branches.component').then((m) => m.SucursalesComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/register-branch/register-branch.component').then(
        (m) => m.RegistrarSucursalComponent,
      ),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/branch-detail/branch-detail.component').then(
        (m) => m.DetalleSucursalComponent,
      ),
  },
];


