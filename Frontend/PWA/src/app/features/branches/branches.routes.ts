import { Routes } from '@angular/router';

/** Módulo 02 — branches (SUC-01..07). mode Con branches. */
export const branchesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/branches/branches.component').then((m) => m.branchesComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/register-branch/register-branch.component').then(
        (m) => m.RegistrarbranchComponent,
      ),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/branch-detail/branch-detail.component').then(
        (m) => m.DetallebranchComponent,
      ),
  },
];


