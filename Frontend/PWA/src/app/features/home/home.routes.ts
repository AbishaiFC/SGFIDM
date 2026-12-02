import { Routes } from '@angular/router';

export const inicioRoutes: Routes = [
  { path: '', redirectTo: 'configurar', pathMatch: 'full' },
  {
    path: 'configurar',
    loadComponent: () =>
      import('./pages/welcome-config/welcome-config.component').then(
        (m) => m.BienvenidaConfiguracionComponent,
      ),
  },
  {
    path: 'primeros-pasos',
    loadComponent: () =>
      import('./pages/first-steps/first-steps.component').then((m) => m.PrimerosPasosComponent),
  },
];


