import { Routes } from '@angular/router';
import { soloModeGuard } from './dashboard.guards';

export const dashboardRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/dashboard/dashboard.component').then((m) => m.DashboardComponent) },
  {
    path: 'configuracion',
    loadComponent: () => import('./pages/settings/settings.component').then((m) => m.ConfiguracionComponent),
  },
  {
    path: 'configuracion/my-profile',
    loadComponent: () => import('./pages/my-profile/my-profile.component').then((m) => m.MiPerfilComponent),
  },
  {
    path: 'configuracion/security',
    loadComponent: () => import('./pages/security/security.component').then((m) => m.SeguridadConfigComponent),
  },
  {
    path: 'configuracion/payment-methods',
    loadComponent: () => import('./pages/payment-methods/payment-methods.component').then((m) => m.MetodosPagoConfigComponent),
  },
  {
    path: 'configuracion/audit',
    loadComponent: () => import('./pages/audit/audit.component').then((m) => m.AuditoriaConfigComponent),
  },
  {
    path: 'configuracion/sesiones',
    loadComponent: () => import('./pages/active-sessions/active-sessions.component').then((m) => m.SesionesActivasComponent),
  },
  {
    path: 'configuracion/comprobantes',
    loadComponent: () => import('./pages/voucher-config/voucher-config.component').then((m) => m.ComprobantesConfigComponent),
  },
  {
    path: 'configuracion/notifications',
    loadComponent: () => import('./pages/notification-preferences/notification-preferences.component').then((m) => m.PreferenciasNotificacionesComponent),
  },
  {
    path: 'select-branch',
    canActivate: [soloModeGuard],
    loadComponent: () => import('./pages/select-branch/select-branch.component').then((m) => m.SelectBranchComponent),
  },
];


