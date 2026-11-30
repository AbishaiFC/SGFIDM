import { Routes } from '@angular/router';

/** Módulo 03 — Empleados (EMP-01..12). Modo Con empleados. */
export const empleadosRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/empleados/empleados.component').then((m) => m.EmpleadosComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/registrar-empleado/registrar-empleado.component').then(
        (m) => m.RegistrarEmpleadoComponent,
      ),
  },
  {
    path: 'roles',
    loadComponent: () =>
      import('./pages/roles/roles.component').then((m) => m.RolesComponent),
  },
  {
    path: ':codigo',
    loadComponent: () =>
      import('./pages/detalle-empleado/detalle-empleado.component').then(
        (m) => m.DetalleEmpleadoComponent,
      ),
  },
];
