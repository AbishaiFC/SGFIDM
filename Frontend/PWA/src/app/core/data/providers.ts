/**
 * Proveedores de la capa de datos. Reemplaza al antiguo `data-switch.service.ts`
 * (cuyas dos ramas devolvían el mismo mock y nunca se usó).
 *
 * Regla de oro: todos los repositorios son HTTP. La única diferencia entre
 * «mock» y «real» es el interceptor y la URL de `environment`.
 */

import { HttpClient } from '@angular/common/http';
import { InjectionToken, type Provider } from '@angular/core';
import { AuthRepository } from '../services/data/repositories/auth.repository';
import { ProductoRepository } from '../services/data/repositories/producto.repository';
import { AuthApiRepository } from './repositories/auth.api.repository';
import { CrudApiRepository } from './repositories/crud-api.repository';
import { ProductoApiRepository } from './repositories/producto.api.repository';
import type { ApiResource } from './api/api-routes';
import type {
  Account, AuditEvent, Branch, Business, BusinessSettings, CashMovement, CashSession,
  DashboardAlert, DashboardIndicator, Employee, Expense, ExportRecord, FinanceCategory,
  Income, InventoryMovement, Notification, NotificationPreferences, PaymentMethod,
  PendingSaleOperation, Permission, PriceHistoryEntry, Product, ProductCategory,
  ReportDefinition, Return as SaleReturn, Role, Sale, Session, Stock, StockAlert, Terminal, Transfer,
  WidgetDefinition, WidgetPreference,
} from './models';

export const BUSINESS_REPOSITORY = new InjectionToken<CrudApiRepository<Business>>('BUSINESS_REPOSITORY');
export const BRANCHES_REPOSITORY = new InjectionToken<CrudApiRepository<Branch>>('BRANCHES_REPOSITORY');
export const PAYMENT_METHODS_REPOSITORY = new InjectionToken<CrudApiRepository<PaymentMethod>>('PAYMENT_METHODS_REPOSITORY');
export const EMPLOYEES_REPOSITORY = new InjectionToken<CrudApiRepository<Employee>>('EMPLOYEES_REPOSITORY');
export const ACCOUNTS_REPOSITORY = new InjectionToken<CrudApiRepository<Account>>('ACCOUNTS_REPOSITORY');
export const ROLES_REPOSITORY = new InjectionToken<CrudApiRepository<Role>>('ROLES_REPOSITORY');
export const PERMISSIONS_REPOSITORY = new InjectionToken<CrudApiRepository<Permission>>('PERMISSIONS_REPOSITORY');
export const SESSIONS_REPOSITORY = new InjectionToken<CrudApiRepository<Session>>('SESSIONS_REPOSITORY');
export const TERMINALS_REPOSITORY = new InjectionToken<CrudApiRepository<Terminal>>('TERMINALS_REPOSITORY');
export const PRODUCTS_REPOSITORY = new InjectionToken<CrudApiRepository<Product>>('PRODUCTS_REPOSITORY');
export const CATEGORIES_REPOSITORY = new InjectionToken<CrudApiRepository<ProductCategory>>('CATEGORIES_REPOSITORY');
export const PRICE_HISTORY_REPOSITORY = new InjectionToken<CrudApiRepository<PriceHistoryEntry>>('PRICE_HISTORY_REPOSITORY');
export const STOCK_REPOSITORY = new InjectionToken<CrudApiRepository<Stock>>('STOCK_REPOSITORY');
export const INVENTORY_MOVEMENTS_REPOSITORY = new InjectionToken<CrudApiRepository<InventoryMovement>>('INVENTORY_MOVEMENTS_REPOSITORY');
export const TRANSFERS_REPOSITORY = new InjectionToken<CrudApiRepository<Transfer>>('TRANSFERS_REPOSITORY');
export const STOCK_ALERTS_REPOSITORY = new InjectionToken<CrudApiRepository<StockAlert>>('STOCK_ALERTS_REPOSITORY');
export const SALES_REPOSITORY = new InjectionToken<CrudApiRepository<Sale>>('SALES_REPOSITORY');
export const PENDING_SALES_REPOSITORY = new InjectionToken<CrudApiRepository<PendingSaleOperation>>('PENDING_SALES_REPOSITORY');
export const RETURNS_REPOSITORY = new InjectionToken<CrudApiRepository<SaleReturn>>('RETURNS_REPOSITORY');
export const CASH_SESSIONS_REPOSITORY = new InjectionToken<CrudApiRepository<CashSession>>('CASH_SESSIONS_REPOSITORY');
export const CASH_MOVEMENTS_REPOSITORY = new InjectionToken<CrudApiRepository<CashMovement>>('CASH_MOVEMENTS_REPOSITORY');
export const INCOMES_REPOSITORY = new InjectionToken<CrudApiRepository<Income>>('INCOMES_REPOSITORY');
export const EXPENSES_REPOSITORY = new InjectionToken<CrudApiRepository<Expense>>('EXPENSES_REPOSITORY');
export const FINANCE_CATEGORIES_REPOSITORY = new InjectionToken<CrudApiRepository<FinanceCategory>>('FINANCE_CATEGORIES_REPOSITORY');
export const NOTIFICATIONS_REPOSITORY = new InjectionToken<CrudApiRepository<Notification>>('NOTIFICATIONS_REPOSITORY');
export const NOTIFICATION_PREFERENCES_REPOSITORY = new InjectionToken<CrudApiRepository<NotificationPreferences>>('NOTIFICATION_PREFERENCES_REPOSITORY');
export const REPORT_DEFINITIONS_REPOSITORY = new InjectionToken<CrudApiRepository<ReportDefinition>>('REPORT_DEFINITIONS_REPOSITORY');
export const EXPORTS_REPOSITORY = new InjectionToken<CrudApiRepository<ExportRecord>>('EXPORTS_REPOSITORY');
export const AUDIT_REPOSITORY = new InjectionToken<CrudApiRepository<AuditEvent>>('AUDIT_REPOSITORY');
export const WIDGETS_REPOSITORY = new InjectionToken<CrudApiRepository<WidgetDefinition>>('WIDGETS_REPOSITORY');
export const WIDGET_PREFERENCES_REPOSITORY = new InjectionToken<CrudApiRepository<WidgetPreference>>('WIDGET_PREFERENCES_REPOSITORY');
export const DASHBOARD_INDICATORS_REPOSITORY = new InjectionToken<CrudApiRepository<DashboardIndicator>>('DASHBOARD_INDICATORS_REPOSITORY');
export const DASHBOARD_ALERTS_REPOSITORY = new InjectionToken<CrudApiRepository<DashboardAlert>>('DASHBOARD_ALERTS_REPOSITORY');
export const SETTINGS_REPOSITORY = new InjectionToken<CrudApiRepository<BusinessSettings>>('SETTINGS_REPOSITORY');

function provideApiResource<T extends object>(token: InjectionToken<CrudApiRepository<T>>, resource: ApiResource): Provider {
  return {
    provide: token,
    useFactory: (http: HttpClient) => new CrudApiRepository<T>(http, resource),
    deps: [HttpClient],
  };
}

export function proveerRepositorios(): Provider[] {
  const providers: Provider[] = [
    { provide: ProductoRepository, useClass: ProductoApiRepository },
    { provide: AuthRepository, useClass: AuthApiRepository },
    provideApiResource(BUSINESS_REPOSITORY, 'business'),
    provideApiResource(BRANCHES_REPOSITORY, 'branches'),
    provideApiResource(PAYMENT_METHODS_REPOSITORY, 'payment-methods'),
    provideApiResource(EMPLOYEES_REPOSITORY, 'employees'),
    provideApiResource(ACCOUNTS_REPOSITORY, 'accounts'),
    provideApiResource(ROLES_REPOSITORY, 'roles'),
    provideApiResource(PERMISSIONS_REPOSITORY, 'permissions'),
    provideApiResource(SESSIONS_REPOSITORY, 'sessions'),
    provideApiResource(TERMINALS_REPOSITORY, 'terminals'),
    provideApiResource(PRODUCTS_REPOSITORY, 'products'),
    provideApiResource(CATEGORIES_REPOSITORY, 'categories'),
    provideApiResource(PRICE_HISTORY_REPOSITORY, 'price-history'),
    provideApiResource(STOCK_REPOSITORY, 'stock'),
    provideApiResource(INVENTORY_MOVEMENTS_REPOSITORY, 'inventory-movements'),
    provideApiResource(TRANSFERS_REPOSITORY, 'transfers'),
    provideApiResource(STOCK_ALERTS_REPOSITORY, 'stock-alerts'),
    provideApiResource(SALES_REPOSITORY, 'sales'),
    provideApiResource(PENDING_SALES_REPOSITORY, 'pending-sales'),
    provideApiResource(RETURNS_REPOSITORY, 'returns'),
    provideApiResource(CASH_SESSIONS_REPOSITORY, 'cash-sessions'),
    provideApiResource(CASH_MOVEMENTS_REPOSITORY, 'cash-movements'),
    provideApiResource(INCOMES_REPOSITORY, 'incomes'),
    provideApiResource(EXPENSES_REPOSITORY, 'expenses'),
    provideApiResource(FINANCE_CATEGORIES_REPOSITORY, 'finance-categories'),
    provideApiResource(NOTIFICATIONS_REPOSITORY, 'notifications'),
    provideApiResource(NOTIFICATION_PREFERENCES_REPOSITORY, 'notification-preferences'),
    provideApiResource(REPORT_DEFINITIONS_REPOSITORY, 'report-definitions'),
    provideApiResource(EXPORTS_REPOSITORY, 'exports'),
    provideApiResource(AUDIT_REPOSITORY, 'audit'),
    provideApiResource(WIDGETS_REPOSITORY, 'widgets'),
    provideApiResource(WIDGET_PREFERENCES_REPOSITORY, 'widget-preferences'),
    provideApiResource(DASHBOARD_INDICATORS_REPOSITORY, 'dashboard-indicators'),
    provideApiResource(DASHBOARD_ALERTS_REPOSITORY, 'dashboard-alerts'),
    provideApiResource(SETTINGS_REPOSITORY, 'settings'),
  ];

  return providers;
}
