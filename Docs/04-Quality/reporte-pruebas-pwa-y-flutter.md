# Reporte de pruebas existentes: PWA (Angular) y app móvil (Flutter)

**Fecha:** 2026-12-11  
**Alcance:** inventario y ejecución real de las suites de `Frontend/PWA` y `Frontend/Mobile`.  
**Estado del código:** HEAD limpio de `develop` tras FL-DT-04 (sin cambios sin commitear).  
**Método:** conteo estático de `*.spec.ts` / `*_test.dart` y declaraciones de casos, más ejecución local de ambas suites completas (`flutter test --coverage` y `npm test -- --watch=false`).

---

## 1. Resumen ejecutivo

| Proyecto | Framework de tests | Archivos | Casos ejecutados | ✅ Pasan | ❌ Fallan | Duración |
|---|---|---:|---:|---:|---:|---:|
| PWA Angular (`Frontend/PWA`) | Vitest 5.1.1 + `@angular/build:unit-test` + jsdom 31 | 118 | 589 | 589 | 0 | 52,22 s |
| App móvil Flutter (`Frontend/Mobile`) | `flutter_test` (Flutter 3.47.7 / Dart 3.13.5) | 85 | 883 | 883 | 0 | ~66 s |
| **Total** | | **203** | **1 472** | **1 472** | **0** | — |

**Hallazgos principales**

1. Ambas suites están **completamente en verde**: PWA 589/589 y Flutter 883/883, sin fallos ni casos omitidos.
2. El fallo time-dependent de `findAggregate` quedó resuelto en FL-DT-01 (semilla con fecha relativa); no hay fallos pendientes.
3. El PWA concentra el esfuerzo en componentes de UI (354 de 589 casos en `shared/components`); Flutter cubre además dominio, datos y ViewModels.
4. Documentación desactualizada: `AGENTS.md` indica «118 files / 591 tests» para el PWA y lo describe como «the only codebase», pese a que la ejecución real reporta **589** y `Frontend/Mobile` existe.
5. Riesgo de CI resuelto: `flutter-solo.yml` fija Flutter `3.47.7`, compatible con `sdk: ^3.13.5` del `pubspec.yaml`.
6. Advertencia de compilación no bloqueante en el PWA: `NG8113: SgfidmButtonComponent is not used within the template of SgfidmSidebarComponent`.
7. Tras FL-F7-02 hay **17 imágenes golden** commitadas en `test/golden/goldens/`; la regresión visual ya compara imágenes a 360 × 800 (sección 3.5).

---

## 2. PWA Angular (`Frontend/PWA`)

### 2.1 Configuración y convenciones

| Aspecto | Detalle |
|---|---|
| Stack | Angular 22.3, TypeScript 6.0.2, Vitest 5.1.1, jsdom 31 |
| Builder | `@angular/build:unit-test` (runner `vitest`, `angular.json` → `test`) |
| Ubicación | `src/app/**/*.spec.ts` |
| Comando local | `cd Frontend/PWA && npm test -- --watch=false` (**`--watch=false` es obligatorio**; sin él queda en modo watch) |
| CI | `.github/workflows/ci.yml`: Node 24 → `npm ci` → build development → `npm test -- --watch=false` → build production |
| Estilo | `describe('Componente (ID-VISTA)')`, `TestBed.configureTestingModule`, `RouterTestingModule`, mocks de repositorios con `vi.fn()` / `vi.spyOn()` |
| Qué se verifica | Textos y estados derivados de Figma, renderizado, navegación, validaciones de formularios, manejo de errores y salida de repositorios |

Composición de los 118 specs: **114** `*.component.spec.ts`, **1** de guard (`dashboard.guards.spec.ts`), **1** de utilidades (`reportes-filtros.utils.spec.ts`), **1** fixture de catálogo (`catalogo.fixture.spec.ts`) y **1** de bootstrap (`app.spec.ts`).

### 2.2 Desglose por módulo

| Módulo (`src/app/...`) | Archivos | Casos |
|---|---:|---:|
| `app.spec.ts` (bootstrap) | 1 | 4 |
| `core/services` (fixture de catálogo) | 1 | 5 |
| `features/auth` | 15 | 59 |
| `features/branches` | 2 | 5 |
| `features/cash` | 3 | 11 |
| `features/dashboard` | 6 | 24 |
| `features/employees` | 2 | 5 |
| `features/finance` | 6 | 17 |
| `features/home` | 2 | 10 |
| `features/inventory` | 5 | 20 |
| `features/notifications` | 2 | 4 |
| `features/pos` | 5 | 17 |
| `features/products-list` | 6 | 23 |
| `features/reports` | 9 | 31 |
| `shared/components` (atoms, molecules, organisms, patterns) | 53 | 354 |
| **Total** | **118** | **589** |

### 2.3 Resultado de la ejecución

```
RUN v5.1.1
 Test Files  118 passed (118)
      Tests  589 passed (589)
   Duration  52.22s (import 60%, environment 34%, tests 3%, setup 2%, transform 1%)
```

- **118/118 archivos y 589/589 casos aprobados**, sin fallos ni casos omitidos.
- Único aviso: `NG8113` por `SgfidmButtonComponent` declarado pero no usado en `sgfidm-sidebar.component.ts:26`. No afecta al resultado.

---

## 3. App móvil Flutter (`Frontend/Mobile`)

### 3.1 Configuración y convenciones

| Aspecto | Detalle |
|---|---|
| Stack | Flutter / Dart (`sdk: ^3.13.5`), `flutter_test`, `flutter_riverpod`, `go_router`, `drift`, `dio` |
| Ubicación | `test/**/*_test.dart` |
| Comando local | `cd Frontend/Mobile && flutter test` |
| CI | `.github/workflows/flutter-solo.yml`: `flutter pub get` → `flutter analyze` → `flutter test --coverage` → `flutter build apk --release` |
| Estilo | Cada archivo referencia su ticket (`// Ticket FL-F…`); `group()` por caso de uso; `test()` para reglas puras y `testWidgets()` para UI |
| Aislamiento | `ProviderScope` con `overrideWith` para ViewModels; `ApiClient(seedLoader: ...)` con JSON mock; base Drift en memoria |
| Dispositivo base | Android 360 × 800 dp, `tester.view.physicalSize` + `devicePixelRatio: 1.0` en tests visuales |
| Cobertura funcional | Reglas de negocio (políticas), repositorios, ViewModels, widgets del design system, páginas, router/guards y tema Material 3 |

### 3.2 Desglose por capa

| Capa | Archivos | Casos declarados | Contenido principal |
|---|---:|---:|---|
| Dominio (`test/domain`) | 14 | 94 | Políticas de permisos, caja huérfana, confirmación/bloqueo POS, exportación, auditoría, catálogo, identidad, operaciones, modes, flujo efectivo vs. comercial |
| Datos (`test/data`) | 12 | 192 | Contratos e implementaciones HTTP de repositorios, API client, base Drift, seed y agregación de notificaciones |
| ViewModels (`test/presentation/viewmodels`) | 7 | 138 | Sesión, dashboard, productos, POS, caja, finanzas y reportes (Riverpod `Notifier`/`AsyncNotifier`) |
| Widgets (`test/presentation/widgets`) | 30 | 292 | 11 atoms, 14 molecules, 1 organism y 4 patrones (tablas, tour, encabezado de reporte) |
| Páginas (`test/presentation/pages`) | 15 | 98 | Las 15 vistas trazadas del MVP Solo (login, home, dashboard, productos, inventario, POS, caja, finanzas, reportes, ajustes) |
| Shell (`test/presentation/shell`) | 1 | 8 | `AppShell`: drawer, barra superior y navegación |
| Core (`test/core`) | 3 | 36 | Router `go_router`, guard de modo Solo y tema Material 3 |
| Golden (`test/golden`) | 1 | 3 | Arnés de golden a 360 × 800 y bundle de 17 pantallas |
| Matriz de cobertura (`test/coverage`) | 1 | 5 | Verificación de las 15 vistas del MVP |
| Arnés raíz (`test/widget_test.dart`) | 1 | 1 | Viewport Android y helper `expectGolden` |
| **Total** | **85** | **867 declarados / 883 ejecutados** | |

> Los 883 casos ejecutados superan los 867 declarados estáticamente porque algunos `test()` se generan dentro de bucles de datos.

### 3.3 Resultado de la ejecución

```
01:06 +883: All tests passed!

=== EXIT: 0 ===
```

- **883 casos ejecutados: 883 aprobados, 0 fallidos** (~66 s).
- `flutter analyze`: **0 issues** tras FL-DT-04 (106 issues en el HEAD anterior).
- `flutter build apk --release`: **APK generado** (56,0 MB, `build/app/outputs/flutter-apk/app-release.apk`).

### 3.4 Fallo histórico resuelto

| Campo | Valor |
|---|---|
| Caso | `findAggregate devuelve existente dentro de la ventana` (`test/data/notifications_repository_test.dart`) |
| Causa | Test dependiente del reloj: seed con `createdAt` fijo frente a `DateTime.now() - 24 h`. |
| Resolución | FL-DT-01 sustituyó la fecha fija por una semilla reciente; el caso pasa en la ejecución actual. |
| Estado | **Cerrado** (0 fallos en 883 casos). |

### 3.5 Observaciones sobre cobertura visual

- `test/widget_test.dart` define `pumpOnAndroidPhone()` y `expectGolden()` (con `matchesGoldenFile`).
- FL-F7-02 incorporó **17 imágenes golden** en `test/golden/goldens/` (14 pantallas MVP + 3 soportes) a 360 × 800 dp.
- Tras FL-DT-05, la CI (Ubuntu) compara contra `test/golden/goldens/linux/` y Windows contra `test/golden/goldens/`: `expectGolden` elige la ruta con `Platform.isLinux`, de modo que la comparación pixel a pixel sigue activa en ambos sistemas (el rasterizado de texto difiere entre SO).
- `test/golden/golden_bundle_test.dart` compara el bundle completo; la regresión visual pasa en la ejecución actual.

---

## 4. Comparativa y conclusiones

| Dimensión | PWA Angular | App móvil Flutter |
|---|---|---|
| Volumen | 118 archivos / 589 casos | 85 archivos / 883 casos |
| Estado | 100 % verde | 100 % verde |
| Foco | Componentes y vistas (UI) con repositorios mockeados | Reglas de negocio, datos, ViewModels y widgets por igual |
| Backend | No requerido (mocks por defecto, `environment.useMockData: true`) | No requerido (`ApiClient` con `seedLoader`) |
| CI | `ci.yml` (Node 24, build + test + build prod) | `flutter-solo.yml` (analyze + test --coverage + APK, Flutter 3.47.7) |
| Riesgo detectado | Doc desactualizada (591 vs. 589) y warning NG8113 | Sin riesgos bloqueantes; deuda documental menor en `AGENTS.md` |

**Conclusión:** ambas suites son amplias, ejecutables sin backend y están en verde. Los tres frentes abiertos del informe anterior (test time-dependent, versión de Flutter en CI y goldens) quedaron cerrados en FL-DT-01, FL-F7-03 y FL-F7-02 respectivamente; resta la deuda no bloqueante de documentación y el warning NG8113.

---

## 5. Estado de recomendaciones

1. ~~Corregir el test time-dependent~~ — **cerrado** en FL-DT-01 (semilla con fecha relativa).
2. ~~Alinear `flutter-solo.yml`~~ — **cerrado** en FL-F7-03 (Flutter 3.47.7).
3. **Actualizar `AGENTS.md`** — pendiente: 589 casos reales del PWA y mención explícita a `Frontend/Mobile`.
4. ~~Generar goldens reales~~ — **cerrado** en FL-F7-02 (17 imágenes a 360 × 800).
5. **Resolver el warning NG8113** — pendiente, no bloqueante.
6. **Mantener `flutter analyze` en verde con Flutter 3.47.7** — cerrado en FL-DT-04 (106 issues → 0).

---

## 6. Comandos de reproducción

```bash
# PWA Angular
cd Frontend/PWA
npm ci
npm test -- --watch=false
# Reporte por archivo (opcional):
npx ng test --watch=false --reporters=json --output-file=<ruta>/pwa-tests.json

# App móvil Flutter
cd Frontend/Mobile
flutter pub get
flutter analyze                 # 0 issues
flutter test                    # 883/883
flutter test --coverage         # como en CI
flutter build apk --release     # APK en build/app/outputs/flutter-apk/
```

---

## Apéndice A — Inventario de tests PWA (118 archivos, 589 casos)

<details>
<summary>Listado completo de specs y número de casos `it()`</summary>

| Archivo (relativo a `Frontend/PWA`) | Casos |
|---|---:|
| `src/app/app.spec.ts` | 4 |
| `src/app/core/services/data/mock/catalogo.fixture.spec.ts` | 5 |
| `src/app/features/auth/pages/admin/password-reset-success/password-reset-success.component.spec.ts` | 3 |
| `src/app/features/auth/pages/admin/recover-account/recover-account.component.spec.ts` | 4 |
| `src/app/features/auth/pages/admin/recovery-sent/recovery-sent.component.spec.ts` | 5 |
| `src/app/features/auth/pages/admin/register/register.component.spec.ts` | 5 |
| `src/app/features/auth/pages/admin/reset-password/reset-password.component.spec.ts` | 7 |
| `src/app/features/auth/pages/admin/verify-email/verify-email.component.spec.ts` | 5 |
| `src/app/features/auth/pages/employee/accept-invitation/accept-invitation.component.spec.ts` | 3 |
| `src/app/features/auth/pages/employee/access-setup/access-setup.component.spec.ts` | 3 |
| `src/app/features/auth/pages/employee/link-phone/link-phone.component.spec.ts` | 3 |
| `src/app/features/auth/pages/employee/login/login.component.spec.ts` | 3 |
| `src/app/features/auth/pages/employee/set-password/set-password.component.spec.ts` | 3 |
| `src/app/features/auth/pages/employee/verify-phone/verify-phone.component.spec.ts` | 3 |
| `src/app/features/auth/pages/general/cash-pending/cash-pending.component.spec.ts` | 4 |
| `src/app/features/auth/pages/general/session-revoked/session-revoked.component.spec.ts` | 3 |
| `src/app/features/auth/pages/general/terminal-blocked/terminal-blocked.component.spec.ts` | 5 |
| `src/app/features/branches/pages/branch-detail/branch-detail.component.spec.ts` | 3 |
| `src/app/features/branches/pages/branches/branches.component.spec.ts` | 2 |
| `src/app/features/cash/pages/close-cash/close-cash.component.spec.ts` | 5 |
| `src/app/features/cash/pages/open-cash/open-cash.component.spec.ts` | 4 |
| `src/app/features/cash/pages/session-detail/session-detail.component.spec.ts` | 2 |
| `src/app/features/dashboard/dashboard.guards.spec.ts` | 3 |
| `src/app/features/dashboard/pages/active-sessions/active-sessions.component.spec.ts` | 1 |
| `src/app/features/dashboard/pages/my-profile/my-profile.component.spec.ts` | 7 |
| `src/app/features/dashboard/pages/security/security.component.spec.ts` | 2 |
| `src/app/features/dashboard/pages/select-branch/select-branch.component.spec.ts` | 4 |
| `src/app/features/dashboard/pages/settings/settings.component.spec.ts` | 7 |
| `src/app/features/employees/pages/employee-detail/employee-detail.component.spec.ts` | 3 |
| `src/app/features/employees/pages/employees/employees.component.spec.ts` | 2 |
| `src/app/features/finance/pages/expenses/expenses.component.spec.ts` | 2 |
| `src/app/features/finance/pages/financial-movements/financial-movements.component.spec.ts` | 2 |
| `src/app/features/finance/pages/financial-summary/financial-summary.component.spec.ts` | 3 |
| `src/app/features/finance/pages/income/income.component.spec.ts` | 2 |
| `src/app/features/finance/pages/movement-detail/movement-detail.component.spec.ts` | 2 |
| `src/app/features/finance/pages/register-expense/register-expense.component.spec.ts` | 6 |
| `src/app/features/home/pages/first-steps/first-steps.component.spec.ts` | 6 |
| `src/app/features/home/pages/welcome-config/welcome-config.component.spec.ts` | 4 |
| `src/app/features/inventory/pages/inventory/inventory.component.spec.ts` | 4 |
| `src/app/features/inventory/pages/movement-history/movement-history.component.spec.ts` | 4 |
| `src/app/features/inventory/pages/register-movement/register-movement.component.spec.ts` | 5 |
| `src/app/features/inventory/pages/stock-alerts/stock-alerts.component.spec.ts` | 3 |
| `src/app/features/inventory/pages/stock-detail/stock-detail.component.spec.ts` | 4 |
| `src/app/features/notifications/pages/notification-detail/notification-detail.component.spec.ts` | 2 |
| `src/app/features/notifications/pages/notifications/notifications.component.spec.ts` | 2 |
| `src/app/features/pos/pages/process-payment/process-payment.component.spec.ts` | 4 |
| `src/app/features/pos/pages/sale-detail/sale-detail.component.spec.ts` | 4 |
| `src/app/features/pos/pages/sale-registered/sale-registered.component.spec.ts` | 3 |
| `src/app/features/pos/pages/sales-history/sales-history.component.spec.ts` | 2 |
| `src/app/features/pos/pages/sales-voucher/sales-voucher.component.spec.ts` | 4 |
| `src/app/features/products-list/pages/categories/categories.component.spec.ts` | 4 |
| `src/app/features/products-list/pages/edit-product/edit-product.component.spec.ts` | 2 |
| `src/app/features/products-list/pages/new-category/new-category.component.spec.ts` | 2 |
| `src/app/features/products-list/pages/product-detail/product-detail.component.spec.ts` | 5 |
| `src/app/features/products-list/pages/products-list/products-list.component.spec.ts` | 3 |
| `src/app/features/products-list/pages/register-product/register-product.component.spec.ts` | 7 |
| `src/app/features/reports/pages/cash-report/cash-report.component.spec.ts` | 3 |
| `src/app/features/reports/pages/closing-summary/closing-summary.component.spec.ts` | 3 |
| `src/app/features/reports/pages/exportar-modal/exportar-modal.component.spec.ts` | 4 |
| `src/app/features/reports/pages/exports/exports.component.spec.ts` | 2 |
| `src/app/features/reports/pages/financial-report/financial-report.component.spec.ts` | 4 |
| `src/app/features/reports/pages/inventory-report/inventory-report.component.spec.ts` | 2 |
| `src/app/features/reports/pages/reports/reports.component.spec.ts` | 7 |
| `src/app/features/reports/pages/sales-report/sales-report.component.spec.ts` | 3 |
| `src/app/features/reports/reportes-filtros.utils.spec.ts` | 3 |
| `src/app/shared/components/atoms/avatar/sgfidm-avatar.component.spec.ts` | 8 |
| `src/app/shared/components/atoms/badge/sgfidm-badge.component.spec.ts` | 5 |
| `src/app/shared/components/atoms/button/sgfidm-button.component.spec.ts` | 14 |
| `src/app/shared/components/atoms/checkbox/sgfidm-checkbox.component.spec.ts` | 9 |
| `src/app/shared/components/atoms/chip/sgfidm-chip.component.spec.ts` | 10 |
| `src/app/shared/components/atoms/divider/sgfidm-divider.component.spec.ts` | 7 |
| `src/app/shared/components/atoms/header-table/sgfidm-header-table.component.spec.ts` | 6 |
| `src/app/shared/components/atoms/icon-button/sgfidm-icon-button.component.spec.ts` | 8 |
| `src/app/shared/components/atoms/pin-input/sgfidm-pin-input.component.spec.ts` | 10 |
| `src/app/shared/components/atoms/progress/sgfidm-progress.component.spec.ts` | 7 |
| `src/app/shared/components/atoms/radio/sgfidm-radio.component.spec.ts` | 8 |
| `src/app/shared/components/atoms/row-table/sgfidm-row-table.component.spec.ts` | 6 |
| `src/app/shared/components/atoms/switch/sgfidm-switch.component.spec.ts` | 9 |
| `src/app/shared/components/atoms/tabs/sgfidm-tabs.component.spec.ts` | 10 |
| `src/app/shared/components/atoms/text-field/sgfidm-text-field.component.spec.ts` | 10 |
| `src/app/shared/components/atoms/tooltip/sgfidm-tooltip.component.spec.ts` | 5 |
| `src/app/shared/components/molecules/auth-card/sgfidm-auth-card.component.spec.ts` | 10 |
| `src/app/shared/components/molecules/dialog/sgfidm-dialog.component.spec.ts` | 7 |
| `src/app/shared/components/molecules/dropdown-item/sgfidm-dropdown-item.component.spec.ts` | 5 |
| `src/app/shared/components/molecules/empty-state/sgfidm-empty-state.component.spec.ts` | 8 |
| `src/app/shared/components/molecules/form-field/sgfidm-form-field.component.spec.ts` | 16 |
| `src/app/shared/components/molecules/indicator-card/sgfidm-indicator-card.component.spec.ts` | 4 |
| `src/app/shared/components/molecules/notification/sgfidm-notification.component.spec.ts` | 6 |
| `src/app/shared/components/molecules/pagination/sgfidm-pagination.component.spec.ts` | 4 |
| `src/app/shared/components/molecules/panel-card/sgfidm-panel-card.component.spec.ts` | 3 |
| `src/app/shared/components/molecules/password-field/sgfidm-password-field.component.spec.ts` | 10 |
| `src/app/shared/components/molecules/pin-field/sgfidm-pin-field.component.spec.ts` | 10 |
| `src/app/shared/components/molecules/search-bar/sgfidm-search-bar.component.spec.ts` | 4 |
| `src/app/shared/components/molecules/segmented-button/sgfidm-segmented-button.component.spec.ts` | 6 |
| `src/app/shared/components/molecules/select/sgfidm-select.component.spec.ts` | 6 |
| `src/app/shared/components/molecules/sidebar-item/sgfidm-sidebar-item.component.spec.ts` | 7 |
| `src/app/shared/components/molecules/ticket/sgfidm-ticket.component.spec.ts` | 5 |
| `src/app/shared/components/molecules/top-bar/sgfidm-top-bar.component.spec.ts` | 6 |
| `src/app/shared/components/molecules/widget/sgfidm-widget.component.spec.ts` | 4 |
| `src/app/shared/components/organisms/alerts/sgfidm-alerts-organism.component.spec.ts` | 5 |
| `src/app/shared/components/organisms/branch/sgfidm-branch-organism.component.spec.ts` | 6 |
| `src/app/shared/components/organisms/employees/sgfidm-employees-organism.component.spec.ts` | 5 |
| `src/app/shared/components/organisms/finance/sgfidm-finance-organism.component.spec.ts` | 3 |
| `src/app/shared/components/organisms/inventory/sgfidm-inventory-organism.component.spec.ts` | 5 |
| `src/app/shared/components/organisms/login/sgfidm-login-organism.component.spec.ts` | 5 |
| `src/app/shared/components/organisms/pos-terminal/sgfidm-pos-terminal-organism.component.spec.ts` | 8 |
| `src/app/shared/components/organisms/products-list/sgfidm-products-organism.component.spec.ts` | 4 |
| `src/app/shared/components/organisms/reports/sgfidm-reports-organism.component.spec.ts` | 6 |
| `src/app/shared/components/organisms/security/sgfidm-security-organism.component.spec.ts` | 5 |
| `src/app/shared/components/organisms/sidebar/sgfidm-sidebar.component.spec.ts` | 14 |
| `src/app/shared/components/patterns/p1-form/sgfidm-p1-form.component.spec.ts` | 3 |
| `src/app/shared/components/patterns/p2-paginated-table/sgfidm-p2-paginated-table.component.spec.ts` | 4 |
| `src/app/shared/components/patterns/p3-admin-table/sgfidm-p3-admin-table.component.spec.ts` | 6 |
| `src/app/shared/components/patterns/p4-destructive-confirmation/sgfidm-p4-destructive-confirmation.component.spec.ts` | 3 |
| `src/app/shared/components/patterns/p5-blocked-empty/sgfidm-p5-blocked-empty.component.spec.ts` | 4 |
| `src/app/shared/components/patterns/p6-terminal-pos/sgfidm-p6-terminal-pos.component.spec.ts` | 5 |
| `src/app/shared/components/patterns/p7-first-use-tour/sgfidm-p7-first-use-tour.component.spec.ts` | 7 |
| `src/app/shared/components/patterns/p8-report-header/sgfidm-p8-report-header.component.spec.ts` | 3 |

</details>

## Apéndice B — Inventario de tests Flutter (85 archivos, 867 declarados / 883 ejecutados)

<details>
<summary>Listado completo de tests y número de casos declarados `test()` / `testWidgets()` (16 casos adicionales se generan en bucles)</summary>

| Archivo (relativo a `Frontend/Mobile`) | Casos |
|---|---:|
| `test/test/core/router/app_router_test.dart` | 8 |
| `test/test/core/router/solo_guard_test.dart` | 6 |
| `test/test/core/theme/app_theme_test.dart` | 22 |
| `test/test/coverage/coverage_matrix_test.dart` | 5 |
| `test/test/data/api_client_test.dart` | 6 |
| `test/test/data/app_database_test.dart` | 6 |
| `test/test/data/auth_repository_test.dart` | 5 |
| `test/test/data/business_repository_test.dart` | 5 |
| `test/test/data/cash_repository_test.dart` | 22 |
| `test/test/data/dashboard_repository_test.dart` | 21 |
| `test/test/data/finance_repository_test.dart` | 30 |
| `test/test/data/notifications_repository_test.dart` | 23 |
| `test/test/data/products_repository_test.dart` | 24 |
| `test/test/data/reports_repository_test.dart` | 22 |
| `test/test/data/sales_repository_test.dart` | 25 |
| `test/test/data/seed_test.dart` | 3 |
| `test/test/domain/audit_policy_test.dart` | 6 |
| `test/test/domain/branch_access_policy_test.dart` | 6 |
| `test/test/domain/business_mode_test.dart` | 9 |
| `test/test/domain/cash_vs_commercial_test.dart` | 8 |
| `test/test/domain/catalog_test.dart` | 6 |
| `test/test/domain/engagement_test.dart` | 6 |
| `test/test/domain/export_policy_test.dart` | 6 |
| `test/test/domain/identity_test.dart` | 6 |
| `test/test/domain/operations_test.dart` | 10 |
| `test/test/domain/orphan_cash_policy_test.dart` | 8 |
| `test/test/domain/permissions_policy_test.dart` | 4 |
| `test/test/domain/pos_confirmation_policy_test.dart` | 4 |
| `test/test/domain/pos_lock_policy_test.dart` | 7 |
| `test/test/domain/receipt_policy_test.dart` | 8 |
| `test/test/golden/golden_bundle_test.dart` | 3 |
| `test/test/presentation/pages/auth/login_page_test.dart` | 4 |
| `test/test/presentation/pages/cash/cash_page_test.dart` | 8 |
| `test/test/presentation/pages/cash/close_cash_page_test.dart` | 5 |
| `test/test/presentation/pages/cash/open_cash_page_test.dart` | 7 |
| `test/test/presentation/pages/dashboard/activity_panel_test.dart` | 6 |
| `test/test/presentation/pages/dashboard/dashboard_page_test.dart` | 6 |
| `test/test/presentation/pages/finance/register_expense_page_test.dart` | 7 |
| `test/test/presentation/pages/home/first_steps_page_test.dart` | 7 |
| `test/test/presentation/pages/home/welcome_config_page_test.dart` | 6 |
| `test/test/presentation/pages/inventory/inventory_page_test.dart` | 6 |
| `test/test/presentation/pages/pos/pos_terminal_page_test.dart` | 12 |
| `test/test/presentation/pages/products/products_page_test.dart` | 6 |
| `test/test/presentation/pages/products/register_product_page_test.dart` | 5 |
| `test/test/presentation/pages/reports/reports_page_test.dart` | 7 |
| `test/test/presentation/pages/settings/settings_page_test.dart` | 6 |
| `test/test/presentation/shell/app_shell_test.dart` | 8 |
| `test/test/presentation/viewmodels/cash_viewmodel_test.dart` | 20 |
| `test/test/presentation/viewmodels/dashboard_viewmodel_test.dart` | 17 |
| `test/test/presentation/viewmodels/finance_viewmodel_test.dart` | 16 |
| `test/test/presentation/viewmodels/pos_viewmodel_test.dart` | 32 |
| `test/test/presentation/viewmodels/products_viewmodel_test.dart` | 16 |
| `test/test/presentation/viewmodels/reports_viewmodel_test.dart` | 15 |
| `test/test/presentation/viewmodels/session_viewmodel_test.dart` | 22 |
| `test/test/presentation/widgets/atoms/sf_avatar_test.dart` | 9 |
| `test/test/presentation/widgets/atoms/sf_badge_test.dart` | 15 |
| `test/test/presentation/widgets/atoms/sf_button_test.dart` | 15 |
| `test/test/presentation/widgets/atoms/sf_checkbox_test.dart` | 11 |
| `test/test/presentation/widgets/atoms/sf_divider_test.dart` | 8 |
| `test/test/presentation/widgets/atoms/sf_header_table_test.dart` | 9 |
| `test/test/presentation/widgets/atoms/sf_icon_button_test.dart` | 15 |
| `test/test/presentation/widgets/atoms/sf_progress_test.dart` | 10 |
| `test/test/presentation/widgets/atoms/sf_row_table_test.dart` | 8 |
| `test/test/presentation/widgets/atoms/sf_text_field_test.dart` | 12 |
| `test/test/presentation/widgets/atoms/sf_tooltip_test.dart` | 4 |
| `test/test/presentation/widgets/molecules/sf_confirmation_sheet_test.dart` | 8 |
| `test/test/presentation/widgets/molecules/sf_dialog_test.dart` | 11 |
| `test/test/presentation/widgets/molecules/sf_empty_state_test.dart` | 9 |
| `test/test/presentation/widgets/molecules/sf_indicator_card_test.dart` | 4 |
| `test/test/presentation/widgets/molecules/sf_notification_test.dart` | 10 |
| `test/test/presentation/widgets/molecules/sf_panel_card_test.dart` | 5 |
| `test/test/presentation/widgets/molecules/sf_password_field_test.dart` | 13 |
| `test/test/presentation/widgets/molecules/sf_pin_field_test.dart` | 12 |
| `test/test/presentation/widgets/molecules/sf_search_bar_test.dart` | 12 |
| `test/test/presentation/widgets/molecules/sf_segmented_button_test.dart` | 7 |
| `test/test/presentation/widgets/molecules/sf_select_test.dart` | 9 |
| `test/test/presentation/widgets/molecules/sf_sidebar_item_test.dart` | 8 |
| `test/test/presentation/widgets/molecules/sf_ticket_test.dart` | 8 |
| `test/test/presentation/widgets/molecules/sf_top_bar_test.dart` | 14 |
| `test/test/presentation/widgets/organisms/sf_sidebar_test.dart` | 8 |
| `test/test/presentation/widgets/patterns/p2_paginated_table_test.dart` | 8 |
| `test/test/presentation/widgets/patterns/p3_admin_table_test.dart` | 8 |
| `test/test/presentation/widgets/patterns/p7_first_use_tour_test.dart` | 13 |
| `test/test/presentation/widgets/patterns/p8_report_header_test.dart` | 9 |
| `test/test/widget_test.dart` | 1 |

</details>
