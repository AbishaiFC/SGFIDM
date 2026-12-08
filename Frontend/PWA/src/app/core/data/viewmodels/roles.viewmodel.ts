/** EMP-06 / EMP-07 — Roles y permisos como ViewModel. */

import { Injectable, computed, inject, signal } from '@angular/core';
import { forkJoin } from 'rxjs';
import type { Permission, PermissionKey, Role } from '../models';
import { PERMISSIONS_REPOSITORY, ROLES_REPOSITORY } from '../providers';
import type { CrudApiRepository } from '../repositories/crud-api.repository';
import { SessionViewModel } from './session.viewmodel';

export interface RolePermissionRow {
  role: Role;
  permissions: Permission[];
  editable: boolean;
  deletable: boolean;
}

@Injectable({ providedIn: 'root' })
export class RolesViewModel {
  private readonly roleRepo = inject(ROLES_REPOSITORY) as CrudApiRepository<Role>;
  private readonly permissionRepo = inject(PERMISSIONS_REPOSITORY);
  private readonly session = inject(SessionViewModel);

  readonly roles = signal<Role[]>([]);
  readonly permissions = signal<Permission[]>([]);
  readonly loaded = signal(false);
  readonly loading = signal(false);
  readonly error = signal<string | null>(null);

  load(): void {
    this.loading.set(true);
    forkJoin({ roles: this.roleRepo.list(), permissions: this.permissionRepo.list() }).subscribe({
      next: ({ roles, permissions }) => {
        this.roles.set(roles);
        this.permissions.set(permissions);
        this.loaded.set(true);
        this.loading.set(false);
      },
      error: (err: unknown) => {
        this.error.set(err instanceof Error ? err.message : 'No se pudieron cargar los roles');
        this.loading.set(false);
      },
    });
  }

  readonly matrix = computed<RolePermissionRow[]>(() => this.roles().map((role) => ({
    role,
    permissions: this.permissions().filter((p) => role.permissions.includes(p.key)),
    editable: this.session.canEditRole(role),
    deletable: this.session.canDeleteRole(role),
  })));

  readonly predefined = computed(() => this.roles().filter((r) => r.kind === 'predefined'));
  readonly custom = computed(() => this.roles().filter((r) => r.kind === 'custom'));

  has(role: Role, key: PermissionKey): boolean {
    return role.permissions.includes(key);
  }

  /** Los cambios de permisos afectan INMEDIATAMENTE a todas las cuentas del rol. */
  toggle(role: Role, key: PermissionKey): void {
    const next = role.permissions.includes(key)
      ? role.permissions.filter((p) => p !== key)
      : [...role.permissions, key];
    this.roleRepo.update(role.code, { permissions: next }).subscribe((updated) => {
      this.roles.update((roles) => roles.map((r) => r.code === updated.code ? updated : r));
    });
  }
}
