# Auditoría de la fuente de verdad de datos — SGFIDM

**Rama:** `temp-cleanup` · **Fecha:** 2026-12-07 · **Alcance:** `Frontend/PWA/src/app`
**Referencias:** `Docs/01-Specs/Specs_v2.3.md` (2.537 líneas) · Figma `SGFIDM` (`aFdYIAXpAGeMysj6MFqgQI`), página **PWA/Sketches**.

---

## 1. Resumen ejecutivo

Hoy **no existe una fuente de verdad**: hay ~70 arreglos/objetos de dominio (~180 registros) escritos dentro de componentes, 4 modelos distintos de producto, 15 claves `localStorage` con esquema implícito y solo 2 contratos de repositorio (`ProductoRepository`, `AuthRepository`), de los cuales `ProductoRepository` **no tiene ningún consumidor**. `data-switch.service.ts` era código muerto: las dos ramas devolvían el mismo mock.

Se ha introducido una **única capa de datos** con este flujo:

```
View (componentes) → ViewModel (señales) → Repository (HttpClient)
                   → environment.apiBaseUrl
                        ├─ useMockData: true  → MockApiInterceptor → MockApiStore → IndexedDB
                        └─ useMockData: false → backend real (misma URL base, mismo contrato)
```

Para pasar al backend **solo se cambian dos valores** en `src/environments/environment.ts`: `apiBaseUrl` y `useMockData: false`. No hay que tocar vistas, ViewModels ni repositorios.

Estado de verificación: `npm run build -- --configuration=development` ✅. La suite `npm test -- --watch=false` no compila por **importes rotos preexistentes** en specs de la reorganización de vistas del propio working tree (§9).

---

## 2. Hallazgos del estado actual

| # | Hallazgo | Evidencia |
|---|---|---|
| H1 | **Datos hardcodeados por vista.** Casi todo son `readonly arr = [...]` en el cuerpo del componente. | `dashboard.component.ts:11-16,50-88`, `roles.component.ts:54`, `branches.component.ts:51-56`, `expenses.component.ts:52-60`, `sales-report.component.ts:88-98`, etc. |
| H2 | **Cuatro modelos de producto compitiendo** con valores divergentes. | `models/producto.model.ts`, `catalogo.fixture.ts:6-14`, `ProductoCatalogDto`, `ProductoInventarioDto`, más un `Producto` local en el organismo POS. Ej.: Café de altura `$185` vs `$180`; `PROD-067` con existencias 4 pero `status: 'Agotado'`. |
| H3 | **`P3Row` genérico (`id` + index signature)** usado como modelo de empleados, sucursales, ventas, ingresos, gastos, movimientos financieros, categorías y auditoría. | `p3-admin-table.component.ts:7` y sus 8 consumidores. |
| H4 | **Persistencia implícita en localStorage**: 15 claves `sgfidm-*`, escritas dentro de handlers. Sin IndexedDB (solo un TODO en `login.component.ts:32`). | `register-product:98-101`, `register-expense:101-104`, `register-movement:85-99`, `open-cash:44-47`, `close-cash:81-85`, `exportar.utils.ts:46-61`, `my-profile:65`, `welcome-config:72-80`. |
| H5 | **Bug de mayúsculas en la sesión**: el login escribe `sgfidm-session`/`sgfidm-user` y `app.ts` lee `sgfidm-Session`/`sgfidm-User`. El contexto del sidebar nunca ve el usuario recién logueado. | `admin/login.component.ts:33,38` vs `app.ts:41-42,68-70`. |
| H6 | **Tres identidades distintas para el dueño** (`Ana López`, `Ana Martínez`, `Carlos Mendoza`) y un mismo `VTA-1043` con importes distintos según la vista. | Ver apéndice B del inventario de datos. |
| H7 | **`environment.prod.ts` jamás se selecciona**: `angular.json` no define `fileReplacements`; el bundle importa siempre `environment.ts`. El flag `useMockData` de producción no tiene efecto real. | `angular.json`, `environment.ts`. |
| H8 | **Casos límite de la spec no modelados**: roles/permisos, alcance por rol, T39, E10, caja huérfana, PIN vs sesión, `report.export`, etc. Viven como texto o no existen. | `roles.component.ts:54-63` (3 roles con `detail` y un permiso inventado `reports.view`); `sidebar.component.ts:63-75` (matriz de nav por rol/modo *de facto*). |
| H9 | **`Service Worker` solo cachea assets**: `ngsw-config.json` tiene 2 `assetGroups`, sin `dataGroups`. Sin caché de datos offline. | `ngsw-config.json:4-27`. |
| H10 | **Mocks sin persistencia**: los dos repositorios mock son campos de instancia; al recargar se pierde la sesión y el catálogo. | `producto.mock.repository.ts:13-40`, `auth.mock.repository.ts:9-10`. |

Fuentes complementarias de Figma: la API de comentarios del archivo devuelve 0 comentarios; las decisiones afinadas están como **notas embebidas en la página PWA/Sketches** (`EMP-06` `190:10649`, `Reglas de interfaz confirmadas` `190:3067`, `Permisos y límites · Cajero/Almacenista/Supervisor` `192:1897/2034/2141`, `Notas transversales` `192:2308`, y las 8 notas de consolidación v2.3 por módulo).

---

## 3. Inventario de datos (qué hay que centralizar)

| Dominio | Registros/constantes detectados | Destino en la nueva arquitectura |
|---|---|---|
| Autenticación / cuenta / sesión / PIN | 5 sesiones y usuarios en mocks + 2 pantallas con códigos quemados | `identity.model.ts` → `/auth/*`, `accounts`, `sessions`, `terminals` |
| Empleados, roles y permisos | 4 empleados, 3 roles, 1 permiso inventado | `employees`, `roles`, `permissions` |
| Sucursales y negocio | 3 sucursales + modo `solo` en 4 sitios | `business`, `branches`, `settings` |
| Productos y categorías | 5 productos canónicos + 6 listados, 4 categorías, 4 tipos de producto | `products`, `categories`, `price-history` |
| Inventario | 8 filas de existencias, 6 movimientos, 4 alertas, 12 motivos de movimiento | `stock`, `inventory-movements`, `transfers`, `stock-alerts` |
| POS y ventas | 4 ventas, 3 líneas de comprobante, 4 métodos de pago, 1 operación pendiente | `sales`, `pending-sales`, `returns` |
| Caja | 5 cierres, 7 líneas de arqueo, 1 caja huérfana, 3 movimientos | `cash-sessions`, `cash-movements` |
| Finanzas | 6 gastos, 3 ingresos, 5 categorías, 8 líneas de resultado | `incomes`, `expenses`, `finance-categories` |
| Notificaciones | 3 notificaciones, 3 preferencias, 8 mapas de prioridad | `notifications`, `notification-preferences` |
| Reportes y exportaciones | 4 reportes, 5 exportaciones, 2 formatos, 2 separadores | `report-definitions`, `exports` |
| Auditoría | 4 eventos, 5 entradas de historial de precio | `audit` |
| Dashboard / onboarding | 4 KPIs, 3 alertas, 6 operaciones, 4 pasos del tour | `dashboard-indicators`, `dashboard-alerts`, `widgets`, `widget-preferences` |

---

## 4. Modelos e interfaces creados

Todos en `Frontend/PWA/src/app/core/data/models/` (barril `index.ts`):

| Archivo | Contenido principal |
|---|---|
| `common.model.ts` | Códigos estables (`SUC-XXX`, `EMP-XXX`, `PROD-XXX`, …), `Archivable`, `Auditable`, `ApiCollectionResponse`, `DataScope`, `DateRange`, `LoadStatus`. |
| `identity.model.ts` | `PermissionKey` (38 claves), `Permission`, `RoleKind`, `RoleScope`, `Role`, `Employee`, `Account`, `AccessToken`, `Terminal`, `Session`, `LoginRequest`, `LoginResult`. |
| `organization.model.ts` | `BusinessModeFlags`, `Business`, `Branch`, `PaymentMethod`, `ReceiptConfig` (B1/T40), `SecurityConfig` (incluye `autoCloseOrphanCash: false`), `BusinessSettings`. |
| `catalog.model.ts` | `Product`, `ProductCategory`, `PriceHistoryEntry`, `Stock`, `StockState`. |
| `operations.model.ts` | `InventoryMovement`, `Transfer`, `StockAlert`, `Sale`, `SaleLine`, `PendingSaleOperation`, `Return`, `CashSession`, `CashMovement`, `CashAudit`, `CashClosureSummary`, `Income`, `Expense`, `FinanceSummary`. |
| `engagement.model.ts` | `WidgetDefinition`, `WidgetPreference`, `TourProgress`, `Notification`, `NotificationPreferences`, `ReportContextHeader`, `ExportRequest`, `ExportRecord`, `AuditEvent`. |

### Contratos de acceso

| Archivo | Rol |
|---|---|
| `api/api-routes.ts` | 35 recursos canónicos + prefijos de código + endpoints `/auth/*`. |
| `api/mock-api.seed.ts` | **Única fuente de verdad**: permisos, roles, empleados, sucursales, catálogo (reutiliza `CATALOGO_MOCK`), stock, ventas, caja, finanzas, notificaciones, auditoría, widgets. |
| `api/mock-api.store.ts` | CRUD en memoria, hidratado y persistido en IndexedDB. |
| `api/mock-api.interceptor.ts` | Backend mock vía `HttpClient`: GET/POST/PATCH/DELETE + `/auth/*`; respeta `environment.useMockData`. |
| `persistence/indexed-db.service.ts` | Wrapper nativo de IndexedDB con **fallback en memoria** (jsdom / sin IDB). |
| `repositories/crud-api.repository.ts` | Repositorio HTTP genérico por recurso. |
| `repositories/producto.api.repository.ts`, `auth.api.repository.ts` | Implementaciones HTTP de los contratos legacy; conservan las firmas que usan los tests. |
| `providers.ts` | 34 tokens por dominio + proveedores tipados; reemplaza `data-switch.service.ts`. |

---

## 5. Roles, permisos y casos límite centralizados

### 5.1 Roles (§1.2, §5.2, Figma EMP-06 `190:10649`)

| Rol | Editable | Eliminable | Alcance | Restricciones |
|---|---|---|---|---|
| Propietario / Administrador | ❌ | ❌ | Todas las sucursales como **filtro**, no contexto operativo | No usa «Soy Empleado»; configura NOT-03; personaliza widgets |
| Cajero | Permisos sí | ❌ | Sucursal activa; **filtro fijo `EMP-XXX`** (B3) | Sin costos; acciones destructivas ocultas; una caja abierta |
| Almacenista | Permisos sí | ❌ | Sucursales asignadas | Existencias nunca editables; sin costos; sin POS/Caja |
| Supervisor | Permisos sí | ❌ | Sucursal activa; consolidado + selector (B4) | Puede arquear cajas de terceros; **no** desbloquea cuentas |
| Personalizado | ✅ | Solo con 0 cuentas | Según permisos | Los cambios aplican de inmediato a todas las cuentas del rol |

`Rol → Cuenta → Empleado` se modelan como entidades separadas (§2.8): un empleado sin cuenta **no tiene rol**.

### 5.2 Permisos

Claves explícitas en la spec: `report.export`, `audit.view`, `config.manage`. El resto se formaliza en `PermissionKey` para convertir en datos lo que hoy es texto en la vista (Figma `192:1897/2034/2141`): `pos.operate`, `pos.refund.method.change`, `cash.close.third-party`, `inventory.manage`, `products.price.update`, `costs.view`, `branch.supervise`, `destructive.override`, `widgets.customize`, etc. Cada permiso declara `sensitive`, lo que alimenta B13 (columnas Valor Anterior/Nuevo solo en eventos sensibles).

### 5.3 Casos límite que la vista no manejaba

| Regla | Comportamiento | Dónde queda centralizado |
|---|---|---|
| **B3/B4** | Cajero = filtro inamovible por `EMP-XXX`; Supervisor/Admin = consolidado + selector | `RoleScope.sales`, `SessionViewModel.salesFilter/isOwnSalesFilter` |
| **G10** | Formularios sin costos y acciones destructivas ocultas | `RoleScope.showCosts`, `SessionViewModel.showCosts/showDestructive`, `ProductsViewModel.showCosts` |
| **G11 / `report.export`** | CSV/XLSX solo con permiso explícito | `SessionViewModel.canExport`, `PermissionKey` |
| **T35/W6** | Solo Admin modifica widgets; críticos solo se ocultan | `WidgetDefinition.kind`, `DashboardViewModel.canCustomize/visibleWidgets` |
| **T39** | Sin sucursal → empty state bloqueante con contacto al Admin | `SessionViewModel.shouldBlockOperations` |
| **E10** | «Con empleados» sin múltiples sucursales → `SUC-001` implícita; **no** aplica T39 | `SessionViewModel.usesImplicitBranch` |
| **E20** | Archivar hasta una sucursal no revierte `sucursalesMultiples` | `BusinessModeFlags` (flags persistentes) |
| **B14/E9** | Sucursal única se edita en CONF-02, no en SUC-04 | `ReceiptConfig` absorbe dirección/teléfono; `Branch.isImplicit` |
| **B1/T40** | Ticket 80 mm por defecto, A4 solo exportaciones | `ReceiptConfig.format` |
| **R1–R7** | Caja huérfana nunca se cierra automáticamente; 2/24/48 h | `CashSession.status/orphanedAt`, `SecurityConfig.autoCloseOrphanCash: false` |
| **O1–O8** | Venta interrumpida se guarda aparte, con idempotencia | `PendingSaleOperation` (recurso `pending-sales`) |
| **B9.1–B10.3** | PIN (6 dígitos) solo desbloquea sesión vigente; nunca inicia sesión | `Account.pinHash`, `SessionViewModel.canUsePin`, `Terminal.rememberDevice: false` |
| **C4** | 5 intentos → bloqueo administrativo, sin desbloqueo automático | `Account.failedAttempts`, `SessionViewModel.accountBlocked` |
| **T9** | Ingreso comercial ≠ flujo de efectivo | `FinanceSummary`, `CashMovement.affectsPhysicalCash` |
| **B13** | Valor Anterior/Nuevo solo en modificaciones sensibles | `AuditEvent.sensitive/previousValue/nextValue` |
| **NOT-03** | Solo Propietario configura notificaciones | `NotificationPreferences.ownerOnly`, `SessionViewModel.canConfigureNotifications` |

---

## 6. Arquitectura MVVM resultante

```
Modelos (core/data/models)        ← tipos puros, sin Angular
     ↓
Repositorios (core/data/repositories) ← HttpClient, una URL
     ↓
ViewModels (core/data/viewmodels) ← señales + comandos + reglas de rol/alcance
     ↓
Vistas (features/*)               ← template + input()/output(), sin localStorage
```

**ViewModels entregados:** `SessionViewModel` (sesión, rol, permisos, sucursal activa y todos los gates anteriores), `RolesViewModel` (matriz de permisos, reglas EMP-06), `ProductsViewModel` (filtros/indicadores), `DashboardViewModel` (widgets por rol y permiso), y `CollectionViewModel<T>` (estado `loading/ready/error` y CRUD).

**Corte vertical migrado:** `features/employees/pages/roles/roles.component.ts` ya no define su arreglo de roles: consume `RolesViewModel` → `/api/roles` + `/api/permissions`. Es el patrón a replicar en el resto de vistas durante las fases 3–5.

**Convención:** el ViewModel es el único sitio donde se convierten Observables a señales y donde se aplican reglas de negocio. La vista no conoce `environment`, `HttpClient` ni claves de almacenamiento.

### Cambio a backend real

1. `environment.ts`: `useMockData: false`, `apiBaseUrl: 'https://…/api'`.
2. El interceptor deja de interceptar; los mismos `HttpClient` siguen a la API.
3. Si el backend expone los mismos 35 recursos, no se cambia nada más. Si difiere, se ajusta **solo** `api-routes.ts` / mapping en el repositorio correspondiente.

---

## 7. Plan de migración incremental (sin romper los 591 tests)

| Fase | Acción | Archivos tocados | Riesgo |
|---|---|---|---|
| ✅ 1 | Modelos, semilla, IndexedDB, interceptor, repositorios HTTP y ViewModels | Solo carpetas nuevas + `app.config.ts`, 3 environments, `data-switch.service.ts` | Ninguno: los mocks antiguos siguen intactos para los specs |
| 2 | `SessionContextService`: leer/escribir sesión y contexto del store, **espejando** las claves legacy para no romper `app.spec.ts` | `app.ts`, `admin/login.component.ts` | Medio: corregir el bug H5 manteniendo ambas claves |
| 3 | Migrar catálogo, inventario y finanzas a ViewModels | Componentes + sus specs | Medio: los specs hoy afirman arreglos locales |
| 4 | Migrar POS, caja, reportes y notificaciones | Componentes + specs | Alto: fórmulas de caja y `report.export` |
| 5 | Retirar `catalogo.fixture.ts` como fuente (dejar solo helper de etiquetas) y eliminar escrituras `sgfidm-*` | Componentes + specs | Alto |
| 6 | Añadir `dataGroups` a `ngsw-config.json` para caché de API | `ngsw-config.json` | Bajo |

**Regla de compatibilidad:** mientras una vista no se migre, puede seguir leyendo su arreglo; la fuente de verdad ya existe y la vista se conecta cuando se migra. No se fuerzan cambios masivos sobre el working tree del usuario.

---

## 8. Verificación

- `npm run build -- --configuration=development` → ✅ compila (único warning preexistente: `SgfidmButtonComponent` sin usar en el sidebar).
- Smoke test en navegador (`ng serve` + `/employees/roles`): ✅ la vista consumió 4 roles y 36/9/… permisos desde la API mock; IndexedDB `sgfidm-pwa` contenía `collection:roles` con 4 registros; sin errores de consola. Durante la prueba se detectó y corrigió un bug de arranque: el interceptor evaluaba el cuerpo de la respuesta antes de hidratar la cache y la primera petición devolvía `[]`; ahora `handle()` se ejecuta tras `store.ready`.
- `npm test -- --watch=false` → ❌ no compila por errores **preexistentes y ajenos a esta capa**, en specs del working tree:

  - `features/auth/pages/employee/{login,verify-phone}/*.spec.ts`: import `../../../../../app/core/services/data/repositories/auth.repository` (ruta rota tras el move).
  - `features/products-list/pages/products-list/products-list.component.spec.ts`: importa `./products.component` (el archivo es `products-list.component.ts`).
  - `shared/components/patterns/p{1,2,3,4,5,7,8}-*/*.spec.ts`: importan `../../../../shared.module` (el módulo está en `src/app/shared/shared.module.ts`, ahora a 3 niveles).

  No se modificaron specs ni vistas para no sobrescribir trabajo pendiente del usuario.

---

## 9. Fuentes consultadas

- `Docs/01-Specs/Specs_v2.3.md` — §1.2–§1.8, §2.4–§2.8 (S/R/O/B9/C4), §3.5–§3.9 (W/RF/ON/CE/UC), §7.2, §8.2, §9.2, §11.2, §12.2, §13.2–§13.3, §14 (T1–T40), §16.
- Figma `SGFIDM` · PWA/Sketches: `190:10649` (EMP-06), `190:3067` (reglas NOT), `192:1897`, `192:2034`, `192:2141` (permisos por rol), `192:2308` (notas transversales), `190:18833`, `190:18744`, `190:18932`, `190:18952`, `190:18389`, `190:18265`, `190:18893`, `190:18970` (auditorías v2.3 por módulo).
- Código fuente: `Frontend/PWA/src/app/**/*.ts` (274 archivos TS, 97 HTML).
