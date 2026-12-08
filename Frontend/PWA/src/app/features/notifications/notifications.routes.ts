import { Routes } from '@angular/router';

export const notificacionesRoutes: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/notifications/notifications.component').then((m) => m.NotificacionesComponent),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/notification-detail/notification-detail.component').then(
        (m) => m.DetalleNotificacionComponent,
      ),
  },
];


