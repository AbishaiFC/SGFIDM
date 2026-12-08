/**
 * Catálogo único de recursos de la API. La URL base vive en `environment.apiBaseUrl`.
 * Para conectar el backend real solo se cambia esa URL y `useMockData: false`;
 * los repositorios y ViewModels no se modifican.
 */

export const API_RESOURCES = [
  'business',
  'branches',
  'payment-methods',
  'employees',
  'accounts',
  'roles',
  'permissions',
  'sessions',
  'terminals',
  'products',
  'categories',
  'price-history',
  'stock',
  'inventory-movements',
  'transfers',
  'stock-alerts',
  'sales',
  'pending-sales',
  'returns',
  'cash-sessions',
  'cash-movements',
  'incomes',
  'expenses',
  'finance-categories',
  'notifications',
  'notification-preferences',
  'report-definitions',
  'exports',
  'audit',
  'widgets',
  'widget-preferences',
  'dashboard-indicators',
  'dashboard-alerts',
  'settings',
] as const;

export type ApiResource = (typeof API_RESOURCES)[number];

export const AUTH_ENDPOINTS = {
  login: '/auth/login',
  loginEmployee: '/auth/login-employee',
  otp: '/auth/otp',
  me: '/auth/me',
  session: '/auth/session',
  logout: '/auth/logout',
  recovery: '/auth/recovery',
  resetPassword: '/auth/reset-password',
  account: '/auth/account',
} as const;

/** Prefijo de código autogenerado por recurso (T1). */
export const CODE_PREFIXES: Partial<Record<ApiResource, string>> = {
  branches: 'SUC',
  employees: 'EMP',
  accounts: 'EMP',
  roles: 'ROL',
  sessions: 'SES',
  terminals: 'TER',
  products: 'PROD',
  categories: 'CAT',
  'price-history': 'AUD',
  stock: 'STK',
  'inventory-movements': 'MOV',
  transfers: 'TRF',
  'stock-alerts': 'NOT',
  sales: 'VTA',
  'pending-sales': 'VTA-PEND',
  returns: 'DEV',
  'cash-sessions': 'CAJ',
  'cash-movements': 'MOVC',
  incomes: 'ING',
  expenses: 'GAS',
  'finance-categories': 'CATF',
  notifications: 'NOT',
  exports: 'EXP',
  audit: 'AUD',
};

export function isApiResource(value: string): value is ApiResource {
  return (API_RESOURCES as readonly string[]).includes(value);
}
