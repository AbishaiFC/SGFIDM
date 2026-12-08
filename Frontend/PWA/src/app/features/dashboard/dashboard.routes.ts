import { Routes } from '@angular/router';
import { soloModeGuard } from './dashboard.guards';

export const dashboardRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/dashboard/dashboard.component').then((m) => m.DashboardComponent) },
  {
    path: 'settings',
    loadComponent: () => import('./pages/settings/settings.component').then((m) => m.SettingsComponent),
  },
  {
    path: 'settings/my-profile',
    loadComponent: () => import('./pages/my-profile/my-profile.component').then((m) => m.MiPerfilComponent),
  },
  {
    path: 'settings/security',
    loadComponent: () => import('./pages/security/security.component').then((m) => m.SeguridadConfigComponent),
  },
  {
    path: 'settings/payment-methods',
    loadComponent: () => import('./pages/payment-methods/payment-methods.component').then((m) => m.MetodosPagoConfigComponent),
  },
  {
    path: 'settings/audit',
    loadComponent: () => import('./pages/audit/audit.component').then((m) => m.AuditoriaConfigComponent),
  },
  {
    path: 'settings/sessions',
    loadComponent: () => import('./pages/active-sessions/active-sessions.component').then((m) => m.SessionesActivasComponent),
  },
  {
    path: 'settings/comprobantes',
    loadComponent: () => import('./pages/voucher-config/voucher-config.component').then((m) => m.ComprobantesConfigComponent),
  },
  {
    path: 'settings/notifications',
    loadComponent: () => import('./pages/notification-preferences/notification-preferences.component').then((m) => m.PreferenciasNotificacionesComponent),
  },
  {
    path: 'select-branch',
    canActivate: [soloModeGuard],
    loadComponent: () => import('./pages/select-branch/select-branch.component').then((m) => m.SelectBranchComponent),
  },
];


