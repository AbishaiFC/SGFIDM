import { Routes } from '@angular/router';

export const routes: Routes = [
  { path: '', redirectTo: '/auth/login', pathMatch: 'full' },
  {
    path: 'auth',
    children: [
      {
        path: 'login',
        loadComponent: () => import('./features/auth/pages/login/login.component').then((m) => m.LoginComponent),
      },
      {
        path: 'register',
        loadComponent: () => import('./features/auth/pages/register/register.component').then((m) => m.RegisterComponent),
      },
      {
        path: 'verify-email',
        loadComponent: () => import('./features/auth/pages/verify-email/verify-email.component').then((m) => m.VerifyEmailComponent),
      },
      {
        path: 'recover-account',
        loadComponent: () => import('./features/auth/pages/recover-account/recover-account.component').then((m) => m.RecoverAccountComponent),
      },
      {
        path: 'recovery-sent',
        loadComponent: () => import('./features/auth/pages/recovery-sent/recovery-sent.component').then((m) => m.RecoverySentComponent),
      },
      {
        path: 'reset-password',
        loadComponent: () => import('./features/auth/pages/reset-password/reset-password.component').then((m) => m.ResetPasswordComponent),
      },
      {
        path: 'employee/login',
        loadComponent: () => import('./features/auth/pages/employee-login/employee-login.component').then((m) => m.EmployeeLoginComponent),
      },
      {
        path: 'employee/verify-phone',
        loadComponent: () => import('./features/auth/pages/employee-verify-phone/employee-verify-phone.component').then((m) => m.EmployeeVerifyPhoneComponent),
      },
      {
        path: 'employee/access-setup',
        loadComponent: () => import('./features/auth/pages/employee-access-setup/employee-access-setup.component').then((m) => m.EmployeeAccessSetupComponent),
      },
      {
        path: 'employee/link-phone',
        loadComponent: () => import('./features/auth/pages/employee-link-phone/employee-link-phone.component').then((m) => m.EmployeeLinkPhoneComponent),
      },
      {
        path: 'employee/set-password',
        loadComponent: () => import('./features/auth/pages/employee-set-password/employee-set-password.component').then((m) => m.EmployeeSetPasswordComponent),
      },
      {
        path: 'employee/accept-invitation',
        loadComponent: () => import('./features/auth/pages/employee-accept-invitation/employee-accept-invitation.component').then((m) => m.EmployeeAcceptInvitationComponent),
      },
      {
        path: 'caja-pendiente',
        loadComponent: () => import('./features/auth/pages/caja-pendiente/caja-pendiente.component').then((m) => m.CajaPendienteComponent),
      },
      {
        path: 'terminal-bloqueada',
        loadComponent: () => import('./features/auth/pages/terminal-bloqueada/terminal-bloqueada.component').then((m) => m.TerminalBloqueadaComponent),
      },
      {
        path: 'sesion-revocada',
        loadComponent: () => import('./features/auth/pages/sesion-revocada/sesion-revocada.component').then((m) => m.SesionRevocadaComponent),
      },
      {
        path: 'password-reset-success',
        loadComponent: () => import('./features/auth/pages/password-reset-success/password-reset-success.component').then((m) => m.PasswordResetSuccessComponent),
      },
    ],
  },
  {
    path: 'inicio',
    loadChildren: () => import('./features/inicio/inicio.routes').then((m) => m.inicioRoutes),
  },
  {
    path: 'dashboard',
    loadChildren: () => import('./features/dashboard/dashboard.routes').then((m) => m.dashboardRoutes),
  },
  {
    path: 'pos',
    loadChildren: () => import('./features/pos/pos.routes').then((m) => m.posRoutes),
  },
  {
    path: 'caja',
    loadChildren: () => import('./features/caja/caja.routes').then((m) => m.cajaRoutes),
  },
  {
    path: 'productos',
    loadChildren: () => import('./features/productos/productos.routes').then((m) => m.productosRoutes),
  },
  {
    path: 'finanzas',
    loadChildren: () => import('./features/finanzas/finanzas.routes').then((m) => m.finanzasRoutes),
  },
  {
    path: 'reportes',
    loadChildren: () => import('./features/reportes/reportes.routes').then((m) => m.reportesRoutes),
  },
  {
    path: 'empleados',
    loadChildren: () =>
      import('./features/empleados/empleados.routes').then((m) => m.empleadosRoutes),
  },
  {
    path: 'sucursales',
    loadChildren: () =>
      import('./features/sucursales/sucursales.routes').then((m) => m.sucursalesRoutes),
  },
  {
    path: 'notificaciones',
    loadChildren: () =>
      import('./features/notificaciones/notificaciones.routes').then((m) => m.notificacionesRoutes),
  },
  {
    path: 'inventario',
    loadChildren: () =>
      import('./features/inventario/inventario.routes').then((m) => m.inventarioRoutes),
  },
  { path: '**', redirectTo: '/auth/login' },
];
