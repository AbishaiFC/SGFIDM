import { Routes } from '@angular/router';

export const inicioRoutes: Routes = [
  { path: '', redirectTo: 'configure', pathMatch: 'full' },
  {
    path: 'configure',
    loadComponent: () =>
      import('./pages/welcome-config/welcome-config.component').then(
        (m) => m.BienvenidaConfiguracionComponent,
      ),
  },
  {
    path: 'first-steps',
    loadComponent: () =>
      import('./pages/first-steps/first-steps.component').then((m) => m.PrimerosPasosComponent),
  },
];


