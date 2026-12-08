/**
 * ViewModel de sesión, rol y permisos.
 *
 * Centraliza los casos límite que hoy están dispersos en las vistas:
 *  - §1.2 / Figma EMP-06: quién puede editar/eliminar roles.
 *  - B3/B4: Cajero = filtro fijo EMP-XXX; Supervisor/Admin = consolidado.
 *  - G10/G11: costos ocultos y exportación condicionada a `report.export`.
 *  - T35/W6: solo Administrador personaliza widgets.
 *  - NOT-03: solo Propietario configura notificaciones.
 *  - T39 / E10: sin sucursal asignada → empty state bloqueante, salvo que
 *    el negocio opere en modo «Con empleados» sin sucursales (SUC-001 implícita).
 *  - §1.4: 5 intentos fallidos → bloqueo administrativo; PIN nunca inicia sesión.
 */

import { Injectable, computed, inject, signal } from '@angular/core';
import { forkJoin } from 'rxjs';
import type { Account, Business, Branch, Employee, PermissionKey, Role, Session } from '../models';
import {
  ACCOUNTS_REPOSITORY, BRANCHES_REPOSITORY, BUSINESS_REPOSITORY, EMPLOYEES_REPOSITORY,
  ROLES_REPOSITORY, SESSIONS_REPOSITORY,
} from '../providers';
import type { CrudApiRepository } from '../repositories/crud-api.repository';

@Injectable({ providedIn: 'root' })
export class SessionViewModel {
  private readonly sessionRepo = inject(SESSIONS_REPOSITORY) as CrudApiRepository<Session>;
  private readonly employeeRepo = inject(EMPLOYEES_REPOSITORY) as CrudApiRepository<Employee>;
  private readonly roleRepo = inject(ROLES_REPOSITORY) as CrudApiRepository<Role>;
  private readonly accountRepo = inject(ACCOUNTS_REPOSITORY) as CrudApiRepository<Account>;
  private readonly branchRepo = inject(BRANCHES_REPOSITORY) as CrudApiRepository<Branch>;
  private readonly businessRepo = inject(BUSINESS_REPOSITORY) as CrudApiRepository<Business>;

  readonly session = signal<Session | null>(null);
  readonly employee = signal<Employee | null>(null);
  readonly account = signal<Account | null>(null);
  readonly role = signal<Role | null>(null);
  readonly branches = signal<Branch[]>([]);
  readonly business = signal<Business | null>(null);
  readonly loaded = signal(false);

  /** Carga la sesión activa y todo el contexto de permisos en una sola vez. */
  load(): void {
    forkJoin({
      sessions: this.sessionRepo.list(),
      employees: this.employeeRepo.list(),
      roles: this.roleRepo.list(),
      accounts: this.accountRepo.list(),
      branches: this.branchRepo.list(),
      business: this.businessRepo.list(),
    }).subscribe(({ sessions, employees, roles, accounts, branches, business }) => {
      const active = sessions.find((s) => s.status === 'active') ?? null;
      this.session.set(active);
      this.employee.set(active ? employees.find((e) => e.code === active.accountCode) ?? null : null);
      this.account.set(active ? accounts.find((a) => a.code === active.accountCode) ?? null : null);
      this.role.set(active ? roles.find((r) => r.code === active.roleCode) ?? null : null);
      this.branches.set(branches.filter((b) => b.activo));
      this.business.set(business[0] ?? null);
      this.loaded.set(true);
    });
  }

  readonly permissions = computed<ReadonlySet<PermissionKey>>(
    () => new Set<PermissionKey>(this.role()?.permissions ?? []),
  );

  can(permission: PermissionKey): boolean {
    return this.permissions().has(permission);
  }

  // --- Reglas de contexto operativo ---------------------------------------

  readonly activeBranchCode = computed(
    () => this.session()?.activeBranchCode ?? this.business()?.implicitBranchCode ?? 'SUC-001',
  );

  readonly assignedBranchCodes = computed(() => this.employee()?.branchCodes ?? []);

  /** T39: bloqueante en POS/Caja/Inventario. */
  readonly hasNoAssignedBranch = computed(() => this.assignedBranchCodes().length === 0);

  /** E10: «Con empleados» sin múltiples sucursales → SUC-001 implícita, sin selector. */
  readonly usesImplicitBranch = computed(() => {
    const flags = this.business()?.flags;
    return !!flags?.empleadosRegistrados && !flags.sucursalesMultiples;
  });

  readonly shouldBlockOperations = computed(() => this.hasNoAssignedBranch() && !this.usesImplicitBranch());

  readonly requiresBranchSelection = computed(() => this.assignedBranchCodes().length >= 2);

  /** AUTH-13: cambio de sucursal solo sin caja abierta ni operación en curso. */
  readonly salesFilter = computed(() => this.role()?.scope.sales ?? 'own');

  readonly isOwnSalesFilter = computed(() => this.salesFilter() === 'own');

  readonly showCosts = computed(() => this.can('costs.view') && this.role()?.scope.showCosts === true);

  readonly showDestructive = computed(
    () => this.can('destructive.override') || this.role()?.scope.showDestructive === true,
  );

  readonly canCustomizeWidgets = computed(() => this.can('widgets.customize'));

  readonly canConfigureNotifications = computed(() => this.can('notifications.configure'));

  readonly canExport = computed(() => this.can('report.export'));

  readonly isOwner = computed(() => this.role()?.kind === 'owner');

  /** §1.2: el rol Propietario nunca se edita ni se elimina. */
  canEditRole(role: Role): boolean {
    return role.editable && !this.isReadOnlyOwner(role);
  }

  /** EMP-06: personalizados solo se eliminan si no tienen cuentas asignadas. */
  canDeleteRole(role: Role): boolean {
    return role.deletable && role.accountsCount === 0 && !this.isReadOnlyOwner(role);
  }

  private isReadOnlyOwner(role: Role): boolean {
    return role.kind === 'owner';
  }

  /** C4: la cuenta bloqueada requiere desbloqueo administrativo; nunca automático. */
  readonly accountBlocked = computed(() => this.account()?.status === 'blocked');

  /** C4: 5 intentos fallidos → bloqueo sin desbloqueo automático. */
  readonly failedAttempts = computed(() => this.account()?.failedAttempts ?? 0);

  /** §2.7: el PIN solo desbloquea una sesión vigente, nunca inicia sesión. */
  readonly canUsePin = computed(() => this.session()?.status === 'active');
}
