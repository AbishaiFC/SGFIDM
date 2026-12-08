import { Routes } from '@angular/router';

/** Módulo 03 — Empleados (EMP-01..12). mode Con employees. */
export const empleadosRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/employees/employees.component').then((m) => m.EmpleadosComponent),
  },
  {
    path: 'registrar',
    loadComponent: () =>
      import('./pages/register-employee/register-employee.component').then(
        (m) => m.RegistrarEmpleadoComponent,
      ),
  },
  {
    path: 'roles',
    loadComponent: () =>
      import('./pages/roles/roles.component').then((m) => m.RolesComponent),
  },
  {
    path: ':code',
    loadComponent: () =>
      import('./pages/employee-detail/employee-detail.component').then(
        (m) => m.DetalleEmpleadoComponent,
      ),
  },
];


