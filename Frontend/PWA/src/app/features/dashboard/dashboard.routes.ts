import { Routes } from '@angular/router';
import { soloModeGuard } from './dashboard.guards';

export const dashboardRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/dashboard/dashboard.component').then((m) => m.DashboardComponent) },
  {
    path: 'configuracion',
    loadComponent: () => import('./pages/configuracion/configuracion.component').then((m) => m.ConfiguracionComponent),
  },
  {
    path: 'configuracion/mi-perfil',
    loadComponent: () => import('./pages/mi-perfil/mi-perfil.component').then((m) => m.MiPerfilComponent),
  },
  {
    path: 'configuracion/seguridad',
    loadComponent: () => import('./pages/seguridad/seguridad.component').then((m) => m.SeguridadConfigComponent),
  },
  {
    path: 'configuracion/metodos-pago',
    loadComponent: () => import('./pages/metodos-pago/metodos-pago.component').then((m) => m.MetodosPagoConfigComponent),
  },
  {
    path: 'configuracion/auditoria',
    loadComponent: () => import('./pages/auditoria/auditoria.component').then((m) => m.AuditoriaConfigComponent),
  },
  {
    path: 'configuracion/sesiones',
    loadComponent: () => import('./pages/sesiones-activas/sesiones-activas.component').then((m) => m.SesionesActivasComponent),
  },
  {
    path: 'configuracion/comprobantes',
    loadComponent: () => import('./pages/comprobantes-config/comprobantes-config.component').then((m) => m.ComprobantesConfigComponent),
  },
  {
    path: 'configuracion/notificaciones',
    loadComponent: () => import('./pages/preferencias-notificaciones/preferencias-notificaciones.component').then((m) => m.PreferenciasNotificacionesComponent),
  },
  {
    path: 'select-branch',
    canActivate: [soloModeGuard],
    loadComponent: () => import('./pages/select-branch/select-branch.component').then((m) => m.SelectBranchComponent),
  },
];
