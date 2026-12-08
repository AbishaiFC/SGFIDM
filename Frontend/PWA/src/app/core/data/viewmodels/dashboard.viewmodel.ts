/** INICIO-03 / INICIO-09 — Dashboard gobernado por rol y permisos. */

import { Injectable, computed, inject, signal } from '@angular/core';
import { forkJoin } from 'rxjs';
import type { DashboardAlert, DashboardIndicator, DateRangeKey, WidgetDefinition, WidgetPreference } from '../models';
import {
  DASHBOARD_ALERTS_REPOSITORY, DASHBOARD_INDICATORS_REPOSITORY,
  WIDGETS_REPOSITORY, WIDGET_PREFERENCES_REPOSITORY,
} from '../providers';
import type { CrudApiRepository } from '../repositories/crud-api.repository';
import { SessionViewModel } from './session.viewmodel';

@Injectable({ providedIn: 'root' })
export class DashboardViewModel {
  private readonly indicatorsRepo = inject(DASHBOARD_INDICATORS_REPOSITORY) as CrudApiRepository<DashboardIndicator>;
  private readonly alertsRepo = inject(DASHBOARD_ALERTS_REPOSITORY) as CrudApiRepository<DashboardAlert>;
  private readonly widgetsRepo = inject(WIDGETS_REPOSITORY) as CrudApiRepository<WidgetDefinition>;
  private readonly preferencesRepo = inject(WIDGET_PREFERENCES_REPOSITORY) as CrudApiRepository<WidgetPreference>;
  private readonly session = inject(SessionViewModel);

  readonly indicators = signal<DashboardIndicator[]>([]);
  readonly alerts = signal<DashboardAlert[]>([]);
  readonly widgets = signal<WidgetDefinition[]>([]);
  readonly preferences = signal<WidgetPreference[]>([]);
  /** RF6–RF9: Hoy por defecto; Semana = lunes 00:00; Mes = día 1 00:00. */
  readonly range = signal<DateRangeKey>('hoy');

  load(): void {
    forkJoin({
      indicators: this.indicatorsRepo.list(),
      alerts: this.alertsRepo.list(),
      widgets: this.widgetsRepo.list(),
      preferences: this.preferencesRepo.list(),
    }).subscribe((data) => {
      this.indicators.set(data.indicators);
      this.alerts.set(data.alerts);
      this.widgets.set(data.widgets);
      this.preferences.set(data.preferences);
    });
  }

  /** T36: layout fijo por rol. W6/T35: solo Admin puede personalizar. */
  readonly visibleWidgets = computed(() => {
    const account = this.session.employee()?.code;
    const prefs = this.preferences().find((p) => p.accountCode === account);
    const hidden = new Set(prefs?.hidden ?? []);
    const deleted = new Set(prefs?.deleted ?? []);
    const role = this.session.role();
    return this.widgets().filter((w) => {
      if (deleted.has(w.key)) return false;
      if (hidden.has(w.key)) return false;
      if (w.requiredPermission && !this.session.can(w.requiredPermission)) return false;
      if (!role || role.kind === 'owner') return true;
      // Vistas fijas por rol: solo widgets explícitamente habilitados al rol.
      return w.kind === 'critical' || !!w.requiredPermission;
    });
  });

  readonly visibleAlerts = computed(() => this.alerts().filter((alert) => {
    if (alert.priority === 'alta') return true;
    return this.session.showCosts() || alert.route !== '/finance';
  }));

  readonly indicatorsForRange = computed(() => this.indicators().filter((i) => i.range === this.range()));

  readonly canCustomize = computed(() => this.session.canCustomizeWidgets());
}
