import { Routes } from '@angular/router';

export const cajaRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/cash/cash.component').then((m) => m.CajaComponent) },
  { path: 'abrir', loadComponent: () => import('./pages/open-cash/open-cash.component').then((m) => m.AbrirCajaComponent) },
  { path: 'cerrar', loadComponent: () => import('./pages/close-cash/close-cash.component').then((m) => m.CerrarCajaComponent) },
  { path: 'sesiones/:codigo', loadComponent: () => import('./pages/session-detail/session-detail.component').then((m) => m.SesionDetalleComponent) },
];


