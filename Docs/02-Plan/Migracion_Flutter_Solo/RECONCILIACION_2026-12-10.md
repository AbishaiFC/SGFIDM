# Reconciliación técnica — Migración Flutter MVP Solo

**Fecha:** 2026-12-10 · **HEAD:** `dee2677` (rama `develop`, merge de FL-F2-31) ·
**Árbol de trabajo:** borrador local sin commitear de F3–F7 sobre ese HEAD ·
**Método:** `git log/show/ls-files`, parseo de frontmatter y casillas de los 87 tickets,
contraste con rutas PWA (`Frontend/PWA/src/app/**/*.routes.ts`), inspección del código
borrador y ejecución de `flutter analyze` + `flutter test` en HEAD (worktree temporal
limpio) y en el árbol de trabajo.

## 1. Resumen ejecutivo — conteo exacto

Partición de los 87 tickets según evidencia, no según ningún conteo manual previo:

| Categoría | Cantidad | Detalle |
|---|---:|---|
| **Hecho confirmado** (commit mergeado en HEAD + `estado: hecho` en HEAD) | **56 (64,4 %)** | F0 completo (2) + F1 completo (23) + F2 completo (31) |
| **En verificación local** (borrador en working tree, sin commit) | **31 (35,6 %)** | F3 (3) + F4 (15) + F5 (10) + F7 (3) |
| En curso formal (`en_curso`) | 0 | Ningún ticket en HEAD ni en el árbol de trabajo |
| Pendiente sin borrador | 0 | Los 31 pendientes tienen borrador local |
| Bloqueado | 0 | Ningún ticket marcado `bloqueado` |

Contable según el protocolo del proyecto (solo HEAD es verdad): **56 hechos /
0 en curso / 31 pendientes**. Los 31 pendientes de HEAD son exactamente F3–F7.

Por fase (confirmados en HEAD / total):

| Fase | Confirmados | Total | Borrador local |
|---|---:|---:|---|
| F0 Fundamentos | 2 | 2 | — |
| F1 Contrato de datos | 23 | 23 | — |
| F2 Design System | 31 | 31 | — |
| F3 Shell y navegación | 0 | 3 | 3 tickets |
| F4 Vistas del MVP | 0 | 15 | 15 tickets |
| F5 Reglas de negocio | 0 | 10 | 10 tickets |
| F7 Verificación | 0 | 3 | 3 tickets |
| **Total** | **56** | **87** | **31** |

Advertencia de verificación: «confirmado en HEAD» significa registrado y mergeado,
no «verde hoy». Al reejecutar la verificación en HEAD, `flutter analyze` falla
(162 issues) y 1 test de FL-F1-15 falla (§5). Hay deuda de verificación sobre los
56 ya cerrados que debe corregirse sin reabrir fases completas.

## 2. Evidencia del estado en HEAD (`dee2677`)

- **Historial:** cada ticket F1-09…F2-31 llegó con su propio merge
  `feat(FL-<ID>)` (53 IDs distintos aparecen en mensajes de commit). FL-F0-01,
  FL-F0-02 y FL-F1-03 entraron en los commits iniciales sin ID en el mensaje
  (`d5853b8`, `aad5abc`, `dd00a49`), pero su código y ticket están en el árbol.
  No existe ningún commit FL-F3/F4/F5/F7 en HEAD.
- **Frontmatter en HEAD:** 56 `hecho` + 31 `pendiente` (F3–F7 con `agente`
  vacío y fecha 2026-12-07). La tabla de `CHECKLIST.md` en HEAD refleja eso
  correctamente (56/31); solo su bloque «Resumen» ya estaba desactualizado.
- **App no ensamblada en HEAD:** `lib/main.dart` sigue siendo el contador demo
  de Flutter. El MVP Solo no es ejecutable desde HEAD; el ensamblado vive en
  el borrador local.

## 3. Evidencia del árbol de trabajo (borrador F3–F7)

`git status`: 62 archivos tracked modificados (288 inserciones / 400 borrados)
más archivos untracked. Relevante para el plan:

- **Documentos:** `CHECKLIST.md` y los 31 tickets F3–F7 modificados. En 29 de
  ellos el único cambio es `pendiente → hecho` (2 líneas); FL-F3-01 (26 líneas)
  y FL-F3-02 (24 líneas) además cierran sus casillas internas. La guía
  `GUIA_IMPLEMENTACION_PENDIENTES.md` y la matriz
  `Docs/04-Quality/cobertura_flutter_solo_mvp.md` son untracked.
- **Código untracked (28 archivos `lib/`):** `core/router/` (2: router + guard),
  `presentation/shell/app_shell.dart` (1), `presentation/pages/` (15 páginas),
  `domain/usecases/` (10 políticas F5).
- **Tests untracked (30 archivos):** router (2), shell (1), páginas (15),
  dominio (10), cobertura (1), golden (1).
- **Tracked modificado fuera de F3–F7:** `main.dart` (demo → `ProviderScope` +
  router), `pubspec.yaml` (+`go_router: ^14.0.0`), `pubspec.lock`, `app_theme.dart`,
  `notifications_repository.dart` (solo quita `const`), `dashboard_viewmodel.dart`,
  `finance_viewmodel.dart`, `sf_segmented_button.dart` y 22 tests de F1/F2.
- **Fuera del plan** (no tocar en esta reconciliación): `.kilo/`,
  `Frontend/PWA/.kilo/`, `Frontend/PWA/component-dependency-map.html`,
  `devtools_options.yaml`.

El borrador **compila y sus tests pasan en su mayoría** (768 tests en el árbol,
§5), pero pasa ≠ cumple los criterios de cada ticket (ver §6).

## 4. Discrepancias documentales identificadas

| ID | Fuente | Dice | Realidad | Severidad |
|---|---|---|---|---|
| D-01 | `README.md:20` (HEAD y árbol, sin cambios desde el inicio) | 5/87 hechos (F0 + F1-01/02/03) | 56/87 confirmados en HEAD | Alta: subreporta 51 tickets |
| D-02 | `CHECKLIST.md` Resumen (HEAD y árbol) | 48 hechos / 39 pendientes | Tabla HEAD: 56/31. Tabla árbol: 87/0 | Alta: el resumen nunca se recomputó; ni siquiera coincide con su propia tabla |
| D-03 | `CHECKLIST.md` árbol (tabla) | 87 `hecho` | HEAD: 56 `hecho` / 31 `pendiente`; 31 sin commit no cuentan como hechos | Alta: sobrereporta 31 |
| D-04 | `CHECKLIST.md` árbol, filas F3-03…F7-03 | Agente «Kilo», 2026-12-09 | Frontmatter de esos tickets: `agente:` vacío, 2026-12-07 (fecha de plantilla) | Media: atribución sin respaldo en el ticket; viola el paso 2 del protocolo |
| D-05 | Casillas internas `TICKETS/*.md` | Muchos `hecho` con casillas sin marcar | En HEAD solo 9/56 `hecho` tienen checklist completo (FL-F0-02, FL-F1-01…08). 47 tienen pendientes: FL-F0-01 (0/9), FL-F1-09…20 parcial (5 marcadas c/u), FL-F1-21…23 y FL-F2-01…31 (0/N). En el árbol, F3–F7 solo cierra FL-F3-01 (10/0) y FL-F3-02 (9/0); los otros 29 tienen 0 marcadas | Media: la casilla no es evidencia fiable en ninguna dirección; el cierre debe probarse por código + test + commit |
| D-06 | `GUIA_IMPLEMENTACION_PENDIENTES.md` §2 | Advierte D-01/D-02 y que solo F3-01/F3-02 cierran su checklist | Confirmado exacto por parseo y por Git | — (la guía es correcta) |

Resolución de D-01…D-04 aplicada en esta reconciliación: ver §7 (A-01/A-02).
D-05 queda como deuda de higiene documental: no se marcan casillas a mano sin
reverificar; se corrigen ticket a ticket al validar/commitear (P-01…P-08).

## 5. Verificación ejecutada: HEAD vs árbol de trabajo

Entorno local: Flutter 3.47.7 / Dart 3.13.5 (coincide con `README.md` del plan
y con `environment.sdk: ^3.13.5` en `pubspec.yaml:22`).

| Comando | HEAD `dee2677` (worktree limpio) | Árbol de trabajo (borrador F3–F7) |
|---|---|---|
| `flutter analyze` | **FAIL** — 162 issues (0 errores, 32 warnings, 130 info) | **FAIL** — 24 issues (0 errores, 23 warnings, 1 info) |
| `flutter test` | 662 ✓ / **1 ✗** (663 tests) | 767 ✓ / **1 ✗** (768 tests; +105 del borrador F3–F7) |
| Único test rojo | `notifications_repository_test.dart` — «findAggregate devuelve existente dentro de la ventana» (24 h, §11.2), línea 434: Expected not null, Actual null | El mismo test, idéntico fallo |

Conclusiones:

- El test rojo es **preexistente en HEAD** (FL-F1-15): el diff local de
  `notifications_repository.dart` solo elimina `const` y no puede causarlo.
  Hipótesis a investigar: ventana de agregación de 24 h contra marcas de
  tiempo seed/fijas del test. Es deuda sobre un ticket «hecho», no un
  impedimento del borrador F3–F7, pero bloquea el CI verde de FL-F7-03.
- `flutter analyze` está rojo en ambos árboles ⇒ el paso «Analyze» de CI
  fallaría hoy. En el árbol quedan 23 warnings: 7 `unused_field` en
  `reports_viewmodel.dart` (FL-F1-23, archivo no modificado ⇒ preexistente),
  11 `cast_from_null_always_fails` y 5 variables sin usar en tests de
  ViewModels modificados localmente, 2 variables sin usar en tests F2.
- Los 105 tests nuevos del borrador pasan, incluidos los de páginas y
  políticas; pero varios tests **aseveran el comportamiento defectuoso**
  (guard, §6-F3-03) o son tautológicos (cobertura, §6-F7-01), así que «pasa»
  no equivale a «ticket cumplido».

## 6. Impedimentos técnicos para validar los 31 tickets locales

### Bloqueantes (impiden declarar `hecho`)

1. **FL-F3-03 — El guard bloquea una ruta del MVP.**
   `lib/core/router/solo_guard.dart:9` incluye `'/inventory'` en
   `soloUnavailableRoutes` y redirige a `/home`. La ruta `/inventory` sí está
   declarada en el `ShellRoute` (`app_router.dart:139-142`) pero es inalcanzable:
   el redirect global (`app_router.dart:185-191`) la intercepta siempre.
   `test/core/router/solo_guard_test.dart:15` afirma el bug
   (`expect(soloGuard('/inventory'), '/home')`). Corrección: quitar
   `/inventory` del set, invertir ese test y añadir navegación real a
   `/inventory` en modo Solo.
2. **FL-F4-01…15 — Las páginas no llegan a la capa de datos.**
   Búsqueda en `lib/presentation/pages/**`: **0 referencias** a
   Repository/ViewModel/Provider. El router instancia 6 páginas como `const`
   sin datos (FirstSteps, Dashboard, Products, Inventory, Reports, Settings)
   y los callbacks de los formularios **descartan el payload y solo navegan**:
   login (`app_router.dart:79`), bienvenida (`:112`), registrar producto
   (`:136`), abrir caja (`:159`), cerrar caja (`:165`), registrar gasto
   (`:171`); el checkout POS (`:146`) salta a `/cash` sin registrar venta.
   Navegar ≠ persistir. Cada F4 exige conectar callback → ViewModel/
   repositorio con tests de éxito, error visible y persistencia (patrón en
   `GUIA_IMPLEMENTACION_PENDIENTES.md` §4).
3. **FL-F7-02 — Golden tests placeholder.**
   `test/golden/golden_bundle_test.dart` dibuja `Text('SGFIDM')` (20 líneas):
   sin `matchesGoldenFile`, sin `golden_bundle.dart`, sin ningún PNG, sin los
   14 frames contra Figma ni variantes 320 dp. Implementación completa pendiente.
4. **FL-F7-03 — CI incompatible y en rojo.**
   `.github/workflows/flutter-solo.yml:16` fija Flutter **3.24.0**, cuyo Dart
   (3.5.x) no satisface `sdk: ^3.13.5` de `pubspec.yaml:22`: `flutter pub get`
   fallaría en CI. Además `flutter analyze` está rojo (§5) y
   `flutter build apk --release` no se ha ejecutado sobre el borrador.
   Corregir a Flutter 3.47.7 (versión registrada en el plan y presente en
   local), dejar analyze en verde y correr el build APK en una rama con
   trigger (`feature/*`, `fix/*`, `ci/*`, `develop`, `main`).

### Correcciones previas obligatorias (no bloquean código, sí el cierre)

5. **FL-F7-01 — Matriz de rutas diverge del router en 4/15.**
   El router sigue las rutas reales del PWA (verificado en
   `features/home/home.routes.ts:6` → `/home/configure`,
   `features/products-list/products-list.routes.ts:11` → `/products/registrar`,
   `features/finance/finance.routes.ts:18` → `/finance/gastos/registrar`,
   `features/dashboard/dashboard.routes.ts:7` → `/dashboard/settings`).
   La matriz `Docs/04-Quality/cobertura_flutter_solo_mvp.md` dice
   `/home/welcome`, `/products/register`, `/finance/expense`, `/settings`.
   Debe corregirse **la matriz**, no el router (regla de `Frontend/Mobile/AGENTS.md`:
   paths idénticos al PWA). Además `coverage_matrix_test.dart` es tautológico:
   asevera que un literal definido en el propio test tiene 15 elementos, sin
   leer ni la matriz ni `mvpPaths`. Reescribirlo cruzando matriz ↔ router ↔
   archivos de página/test.
6. **FL-F3-01/F3-02 — Validables, pero su conjunto es indivisible.**
   Son los únicos dos tickets del borrador con checklist interno cerrado y
   tests en verde; el router coincide con el PWA. Para commitearlos hacen
   falta juntos: `app_router.dart`, `solo_guard.dart` (tras corregir el
   bloqueo), `app_shell.dart` + providers, `main.dart`, `pubspec.yaml/lock`
   (`go_router`) y sus tests. FL-F3-02 además debe resolver el fallback de
   `ShellContext` vacío para que no oculte errores de lectura (guía §F3-02)
   y verificar 320/360 dp (no hecho en esta reconciliación).
7. **FL-F5-01…10 — Reglas puras creadas, nadie las consume.**
   Las 10 políticas y sus 10 tests existen y pasan, pero **0 imports** desde
   el resto de `lib/` fuera de `domain/usecases/`: ni páginas, ni ViewModels,
   ni el guard aplican F5-01…10 (p. ej. F5-03 bloqueo T39, F5-05 PIN por
   lifecycle, F5-10 temporizador POS). El cierre de cada F5 exige su consumo
   en el flujo correspondiente o una redefinición explícita de alcance.

### Deuda preexistente en HEAD (no atribuible al borrador F3–F7)

8. Test de agregación 24 h de FL-F1-15 rojo en HEAD (ver §5).
9. `flutter analyze` rojo en HEAD: 162 issues (32 warnings, 130 info).
10. 7 `unused_field` en `reports_viewmodel.dart` (FL-F1-23).
11. Casillas internas sin marcar en 47/56 tickets `hecho` de HEAD (D-05).

## 7. Acciones correctivas

### Aplicadas en esta reconciliación (documentación)

- **A-01** `README.md`: progreso 5/87 → **56/87 confirmados en HEAD (F0–F2)**,
  con nota de que F3–F7 son borrador local sin commitear ni validar y enlace
  a este informe.
- **A-02** `CHECKLIST.md`: filas FL-F3-01…FL-F7-03 vuelven a `pendiente`
  (conservando agente/fecha del borrador como trazabilidad, no como cierre:
  el frontmatter de 29 de esos tickets sigue sin agente, D-04); bloque
  «Resumen» recomputado desde la tabla (**56 hechos / 31 pendientes**);
  cabecera actualizada a 2026-12-10 con nota de reconciliación. No se toca
  ninguna fila F0–F2 ni ningún `TICKETS/FL-*.md`.
- **A-03** Este informe (`RECONCILIACION_2026-12-10.md`).

### Propuestas, en orden (una IA = un ticket; ningún `hecho` sin commit propio)

- **P-01 — FL-F3-03 primero:** quitar `/inventory` del guard, invertir su
  test, añadir navegación real a `/inventory`. Es prerequisito de F4-08.
- **P-02 — FL-F7-01 (doc):** corregir las 4 rutas de la matriz a la forma PWA
  y reescribir `coverage_matrix_test.dart` como cruce real matriz ↔ router.
- **P-03 — FL-F3-01 y FL-F3-02:** verificación visual 320/360 dp y commit del
  conjunto router/shell/`main.dart`/`pubspec` (con P-01 aplicado).
- **P-04 — FL-F4-01…15, uno a uno:** conectar cada callback a su
  ViewModel/repositorio; tests de persistencia, error visible sin éxito
  falso y estados vacío/carga; comprobación manual Android 360 dp y 320 dp.
- **P-05 — FL-F5-01…10:** consumir cada policy desde su flujo (POS, caja,
  inventario, finanzas, reportes) con el test de la regla + test del flujo.
- **P-06 — Higiene HEAD (tickets correctivos nuevos, no reabrir fases):**
  test de agregación 24 h (FL-F1-15), warnings de `reports_viewmodel`
  (FL-F1-23) y resto de `analyze`; casillas de D-05 solo al reverificar.
- **P-07 — FL-F7-02:** `golden_bundle.dart` real, 14 frames a 360×800 dp,
  variantes 320 dp sin overflow, PNG revisados en Git.
- **P-08 — FL-F7-03:** CI con Flutter 3.47.7, `analyze` + `test --coverage` +
  `build apk --release` verdes en rama `develop`/`feature/*`; solo entonces
  recalcular el Resumen a 87/87 y cerrar el MVP. Hasta entonces, los conteos
  oficiales son **56 hechos / 31 pendientes**.

Riesgo inmediato si el borrador se acepta sin P-01…P-08: trabajar sobre
archivos untracked es perderlos en cualquier `clean`/cambio de máquina;
aceptar los tests actuales como evidencia deja pasar el guard roto, la
pérdida de datos en formularios y falsos verdes de cobertura/golden/CI.

## Anexo — reproducción

```powershell
git log --oneline -130                                  # merges FL-F1-09…F2-31, HEAD dee2677
git show HEAD:Docs/02-Plan/Migracion_Flutter_Solo/CHECKLIST.md   # tabla HEAD 56/31
git status --short; git diff HEAD --stat                # 62 tracked + untracked F3–F7
cd Frontend/Mobile; flutter analyze; flutter test       # árbol: 24 issues; 767✓/1✗
# Baseline HEAD: git worktree add --detach <tmp> dee2677 → analyze 162 issues; test 662✓/1✗
```
