import { Routes } from '@angular/router';

// Admin
import { LoginComponent } from './features/auth/pages/admin/login/login.component';
import { RegisterComponent } from './features/auth/pages/admin/register/register.component';
import { VerifyEmailComponent } from './features/auth/pages/admin/verify-email/verify-email.component';
import { RecoverAccountComponent } from './features/auth/pages/admin/recover-account/recover-account.component';
import { RecoverySentComponent } from './features/auth/pages/admin/recovery-sent/recovery-sent.component';
import { ResetPasswordComponent } from './features/auth/pages/admin/reset-password/reset-password.component';
import { PasswordResetSuccessComponent } from './features/auth/pages/admin/password-reset-success/password-reset-success.component';

// Employee
import { EmployeeAcceptInvitationComponent } from './features/auth/pages/employee/accept-invitation/accept-invitation.component';
import { EmployeeLinkPhoneComponent } from './features/auth/pages/employee/link-phone/link-phone.component';
import { EmployeeLoginComponent } from './features/auth/pages/employee/login/login.component';
import { EmployeeVerifyPhoneComponent } from './features/auth/pages/employee/verify-phone/verify-phone.component';
import { EmployeeAccessSetupComponent } from './features/auth/pages/employee/access-setup/access-setup.component';
import { EmployeeSetPasswordComponent } from './features/auth/pages/employee/set-password/set-password.component';

// General
import { CashPendingComponent } from './features/auth/pages/general/cash-pending/cash-pending.component';
import { TerminalBlockedComponent } from './features/auth/pages/general/terminal-blocked/terminal-blocked.component';
import { SessionRevokedComponent } from './features/auth/pages/general/session-revoked/session-revoked.component';


export const routes: Routes = [
  { path: '', redirectTo: '/auth/admin/login', pathMatch: 'full' },
  {
    path: 'auth',
    children: [
      {
        path: 'admin', children: [
          { path: 'login', component: LoginComponent },
          { path: 'register', component: RegisterComponent },
          { path: 'verify-email', component: VerifyEmailComponent },
          { path: 'recover-account', component: RecoverAccountComponent },
          { path: 'recovery-sent', component: RecoverySentComponent },
          { path: 'reset-password', component: ResetPasswordComponent },
          // ToDo: Pendiente de eliminar
          { path: 'password-reset-success', component: PasswordResetSuccessComponent },
        ]
      },
      {
        path: 'employee', children: [
          { path: 'login', component: EmployeeLoginComponent },
          { path: 'verify-phone', component: EmployeeVerifyPhoneComponent },
          { path: 'access-setup', component: EmployeeAccessSetupComponent },
          { path: 'link-phone', component: EmployeeLinkPhoneComponent },
          { path: 'set-password', component: EmployeeSetPasswordComponent },
          { path: 'accept-invitation', component: EmployeeAcceptInvitationComponent },
        ]
      },
      { path: 'cash-pending', component: CashPendingComponent },
      { path: 'terminal-blocked', component: TerminalBlockedComponent },
      { path: 'session-revoked', component: SessionRevokedComponent },
    ],
  },
  {
    path: 'home',
    loadChildren: () => import('./features/home/home.routes').then((m) => m.inicioRoutes),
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
    path: 'cash',
    loadChildren: () => import('./features/cash/cash.routes').then((m) => m.cashRoutes),
  },
  {
    path: 'products',
    loadChildren: () => import('./features/products-list/products-list.routes').then((m) => m.productsListRoutes),
  },
  {
    path: 'finance',
    loadChildren: () => import('./features/finance/finance.routes').then((m) => m.finanzasRoutes),
  },
  {
    path: 'reports',
    loadChildren: () => import('./features/reports/reports.routes').then((m) => m.reportesRoutes),
  },
  {
    path: 'employees',
    loadChildren: () =>
      import('./features/employees/employees.routes').then((m) => m.empleadosRoutes),
  },
  {
    path: 'branches',
    loadChildren: () =>
      import('./features/branches/branches.routes').then((m) => m.branchesRoutes),
  },
  {
    path: 'notifications',
    loadChildren: () =>
      import('./features/notifications/notifications.routes').then((m) => m.notificacionesRoutes),
  },
  {
    path: 'inventory',
    loadChildren: () =>
      import('./features/inventory/inventory.routes').then((m) => m.inventarioRoutes),
  },
  { path: '**', redirectTo: '/auth/admin/login' },
];


