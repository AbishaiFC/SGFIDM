import { Routes } from '@angular/router';

export const notificacionesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/notificaciones/notificaciones.component').then((m) => m.NotificacionesComponent),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/detalle-notificacion/detalle-notificacion.component').then(
        (m) => m.DetalleNotificacionComponent,
      ),
  },
];
