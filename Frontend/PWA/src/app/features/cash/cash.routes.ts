import { Routes } from '@angular/router';

export const cashRoutes: Routes = [
  { path: '', loadComponent: () => import('./pages/cash/cash.component').then((m) => m.cashComponent) },
  { path: 'open', loadComponent: () => import('./pages/open-cash/open-cash.component').then((m) => m.AbrircashComponent) },
  { path: 'close', loadComponent: () => import('./pages/close-cash/close-cash.component').then((m) => m.CerrarcashComponent) },
  { path: 'session/:code', loadComponent: () => import('./pages/session-detail/session-detail.component').then((m) => m.SessionDetalleComponent) },
];


