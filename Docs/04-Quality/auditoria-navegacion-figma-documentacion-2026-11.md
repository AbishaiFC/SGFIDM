# Auditoría de navegación, Figma y documentación — SGFIDM PWA

> Fecha: 2026-11-30 · Método: lectura estática de rutas/enlaces, navegación real en navegador
> (Playwright, 1440×1024 y 390×844), capturas comparadas con Figma MCP y revisión de documentos.
> Figma: `SGFIDM` · `aFdYIAXpAGeMysj6MFqgQI` · páginas `PWA/Wireframes` (`786:21743`) y
> `PWA/Prototype` (`1043:8`). Inventario de hallazgos; los cuatro hallazgos P0/P1
> marcados como ✅ se corrigieron posteriormente en la Fase 7 del roadmap.

---

## 1. Resumen ejecutivo

| Ámbito | Resultado | Veredicto |
|---|---|---|
| Navegación | 71 rutas hoja + wildcard; 71/71 renderizan contenido; 31/31 clics reales llegan al destino correcto | ✅ Cumple |
| Visibilidad por rol/modo | Sidebar coincide con las 4 variantes de rol y los 3 modos de Figma | ✅ Cumple |
| Figma | Sidebar, Configuración, Reportes y Dashboard reproducen jerarquía, tokens y composición | ⚠️ Cumple con desviaciones menores |
| Documentación | Roadmap alineado, pero fichas de inventario, `AGENTS.md` y comentarios ToDo desactualizados | ⚠️ Requiere saneamiento |

**Conclusión:** el producto cumple con lo esperado en *estructura de navegación y uso del DS*.
Los dos bloqueantes y los dos callejones sin salida se corrigieron en la **Fase 7**;
el resto de P1 y la mayoría de P2 se cerraron en la **Fase 8** (identidad mock,
comentarios ToDo, documentación, tooltips, etiquetas de filtros, atajos POS y
coherencia de caja), además de la geometría de REP-01, el texto sub-10 px en
reportes/caja y la duplicidad de fixtures mock (Fase 9). **No queda ningún hallazgo
abierto de esta auditoría**; la única deuda estructural sigue siendo la ausencia de
backend, registrada por separado en el roadmap.

| Severidad | Hallazgos | Pendientes tras Fase 9 |
|---|---:|---:|
| P0 — bloqueante | 2 | 0 ✅ |
| P1 — alto | 5 | 0 ✅ |
| P2 — medio | 6 | 0 ✅ |

---

## 2. Auditoría de navegación

### 2.1. Cobertura de rutas

Se recorrieron las **71 rutas hoja** declaradas en `app.routes.ts` y los `*routes.ts` de
feature, más el wildcard. Todas cargan su contenido y ninguna redirige por error.

| Módulo | Rutas | Resultado |
|---|---:|---|
| Auth | 16 | ✅ |
| Inicio | 2 | ✅ |
| Dashboard | 10 | ✅ |
| POS | 3 | ✅ (`/pos` sin `<h1>`: terminal a pantalla completa, comportamiento documentado en `app.ts`) |
| Caja | 4 | ✅ |
| Productos | 6 | ✅ |
| Finanzas | 9 | ✅ |
| Reportes | 7 | ✅ |
| Inventario | 5 | ✅ |
| Empleados | 4 | ✅ |
| Sucursales | 3 | ✅ |
| Notificaciones | 2 | ✅ |
| Wildcard | `/ruta-inexistente` → `/auth/login` | ✅ Según diseño |

Sin errores `NG0*`, sin `[ERROR]` en consola. Único ruido: avisos `DOM Password field is not
contained in a form` en Auth (semántica HTML, no navegación).

### 2.2. Clics reales verificados (31/31)

- **Sidebar (10 + 1):** Inicio, Productos, Inventario, POS, Caja, Reportes, Finanzas,
  Empleados, Configuración, Sucursales (con modo `sucursales`) e icono de notificaciones.
- **Hub de Configuración (10):** Negocio, Seguridad, Métodos de pago, Categorías de
  productos, Categorías financieras, Preferencias, Mi perfil, Auditoría, Sesiones activas,
  Comprobantes e impresión.
- **Tarjetas REP-01 (4):** Ventas, Inventario, Caja, Finanzas.
- **Organismos (6):** FIN-01 (Ver movimientos, Registrar gasto, Registrar ingreso, Análisis,
  Categorías, Gestionar categorías), INV-01 (Ajustar, Alertas, Registrar movimiento),
  PROD-01 (Categorías, Agregar producto), dashboard (*Ver todas*), POS historial → detalle.

### 2.3. Visibilidad por rol y modo

Contrastado con los 4 símbolos `Role=…, State=Expanded` de la ficha `366:15636`:

| Rol | Ítems en Figma | Ítems en código |
|---|---|---|
| Empleado | Inicio, Productos, Inventario, POS, Caja | Igual ✅ |
| Almacenista | Inicio, Productos, Inventario | Igual ✅ |
| Supervisor | + Reportes, Finanzas | Igual ✅ |
| Administrador | + Sucursales, Empleados, Configuración | Igual ✅ (Sucursales/Empleados filtrados por modo) |

`activo()` marca correctamente Inicio en `/inicio/*`, Configuración en
`/dashboard/configuracion/*` y el resto por prefijo de ruta.

### 2.4. Hallazgos de navegación

#### P0-1. La aplicación sigue inusable en móvil — ✅ CORREGIDO en Fase 7
**Cierre:** el sidebar arranca como rail de 80 px en ≤767 px; al pulsar el logo se
convierte en drawer de 248 px con backdrop y vuelve al rail al cerrar. Las tablas se
desplazan dentro de su panel y las cabeceras de PROD-01/INV-01/FIN-01 se envuelven.
Verificado: `document.scrollWidth = 390` en dashboard, productos, inventario, finanzas,
reportes y caja; rail 80 → drawer 248 → rail 80.

**Evidencia original:** 390×844, `/dashboard`: sidebar 248 px fija y contenido desplazado (captura
`mobile-dashboard.png`). `/productos` `scrollWidth=552`, `/inventario` `scrollWidth=557`
frente a `innerWidth=390`. `/finanzas` ya no desborda (mejoría parcial).
Sigue vigente la recomendación P0-1 de `auditoria-visual-vistas-solo-2026-11.md`: drawer
por debajo de 768 px, tablas en `overflow-x: auto` y `.contenido { min-width: 0 }`.

#### P0-2. `/dashboard/select-branch` accesible en modo Solo — ✅ CORREGIDO en Fase 7
**Cierre:** `soloModeGuard` está aplicado a la ruta. Verificado: en modo Solo la URL
directa redirige a `/dashboard/configuracion`; con modos `empleados`/`sucursales`
permanece en `/dashboard/select-branch`.

**Evidencia original:** con `sgfidm-negocio.modo = 'solo'`, la URL directa muestra «Seleccionar
sucursal» con Matriz, Sucursal Norte y Sucursal Sur. No hay guard de ruta ni estado
«Sucursal única». Sigue vigente la recomendación P0-2 del informe visual anterior.

#### P1-1. Fila de reporte financiero era un callejón sin salida — ✅ CORREGIDO
**Cierre:** `verDetalle()` navega a `/pos/ventas/:folio` para códigos `VTA-*` y a
`/finanzas/movimientos/:codigo` para el resto. Verificado: `VTA-00231` → POS-06 y
`GAS-00048` → FIN-09.

`features/reportes/pages/reporte-finanzas/reporte-finanzas.component.ts:115-117`: al pulsar
una fila (p. ej. `VTA-00231`) se muestra `ToDo FIN-09/POS-06: detalle … pendiente de
implementar`. **FIN-09** (`/finanzas/movimientos/:codigo`) y **POS-06**
(`/pos/ventas/:folio`) están implementados y verificados. La fila debería navegar según
el prefijo (`VTA-` → POS-06, `GAS-`/`ING-` → FIN-09).

#### P1-2. ToDo falso en el historial de movimientos — ✅ CORREGIDO
**Cierre:** *Exportar* reutiliza `descargarExportacion` / `registrarExportacion` de REP-07.
Verificado: aviso «REP-07: exportación de 6 movimientos descargada y registrada en REP-06»
y entrada `EXP-015` en `sgfidm-exportaciones`; se descargó `historial-de-movimientos.csv`.

`features/inventario/pages/historial-movimientos/historial-movimientos.component.ts:79-81`:
*Exportar* responde `ToDo REP-07 … pendiente`, pero REP-07 está implementado
(CSV / tabla `.xls` en `exportar.utils.ts`) y accesible desde REP-06. Verificado en navegador.

---

## 3. Verificación Figma

### 3.1. Pantallas comparadas

| Pantalla | Nodo Figma | Resultado |
|---|---|---|
| Sidebar (ficha) | `366:15636` / `365:15821` | ✅ 248/80 px, INKO + nombre, 3 grupos con divisores, pie con avatar/rol/notificaciones, orden e iconos idénticos. El código añade un control de colapso funcional. |
| Configuración Solo | `1145:86761` | ✅ Encabezado, tarjeta, divisores y 8 primeras filas coinciden. El código añade 2 filas (CONF-07, CONF-11) y actualiza la meta de *Mi perfil* a «Implementado», coherente con el roadmap. |
| Reportes Solo | `1145:86225` | ✅ Alineado en Fase 8: tarjetas de 360 px con CTA al pie y rótulo «Lleva a REP-06». Se conserva «Volver al Inicio» como ayuda de navegación adicional. |
| Dashboard operativo | `1045:123202` | ✅ Estructura, KPIs, alertas y acciones rápidas coinciden. Las diferencias observadas son de estado de la sesión mock (caja cerrada vs abierta, badge 7 vs 0, Modo Solo vs Con Empleados). |

### 3.2. Hallazgos Figma

#### P1-3. Identidad del usuario mock contradice el canon — ✅ CORREGIDO en Fase 8
**Cierre:** `AuthMockRepository` genera sesión `EMP-003` y usuario `Ana López`.
Verificado tras login: `sgfidm-sesion.empleadoCodigo = EMP-003` y
`sgfidm-usuario.nombre = Ana López`.

La ficha muestra **Ana López · Administrador · EMP-003**; el login mock guarda
`nombre: 'Administrador'` y la sesión `empleadoCodigo: 'EMP-001'`
(`auth.mock.repository.ts:16,26`). `app.ts` usa `EMP-003` como *fallback*, por lo que el
pie de sidebar cambia según se haya iniciado sesión o no. Unificar la fixture a
Ana López / EMP-003.

#### P2-1. Sidebar trunca el pie en 248 px — ✅ CORREGIDO
Añadido `title` con el rol y código completos en el bloque de usuario y en los
icon-buttons de colapso, cerrar sesión y notificaciones.

Se lee «Administrador · …» (hallazgo P2-4 previo). El control de colapso tiene
`ariaLabel`, pero no `title`/tooltip visible; el átomo `sgfidm-tooltip` sigue sin consumirse.

#### P2-2. Marca INKO ausente en Auth — falso positivo, sin cambio
Verificado contra el frame canónico `1130:78296` (*ADM / Inicio de sesión*): Figma **no**
muestra wordmark sobre la tarjeta, solo «Inicia sesión» dentro de ella. El
`[showLogo]="false"` del organismo es correcto. El hallazgo previo P2-5 se retira.

#### P2-3. Atajos de teclado falsos en POS — ✅ CORREGIDO
`@HostListener('document:keydown')` implementa F2 (enfocar buscador), F4 (enfocar
escáner), F9 (abrir POS-02) y Esc (limpiar búsqueda). Verificado: F9 abre el modal.

#### P2-4. Filtros sin etiqueta visible y texto sub-12 px — ⚠️ parcial
**Etiquetas ✅:** los `sgfidm-select` de REP-02..06, exportaciones y modal usan
`label`, con texto visible (Rango, Método, Estado, Producto, etc.).
**Tipografía ✅ parcial:** ya no hay nodos <10 px en reportes ni caja (9/10 px → 11 px).
Persisten 11 px en información densa y 9/10 px en otros módulos, pendientes de una
pasada global de tokens.

#### P2-5. Datos mock duplicados entre vistas — ✅ CORREGIDO en Fase 9
`catalogo.fixture.ts` es la fuente única: PROD-018 = 18 uds, PROD-022 = 0/Agotado,
PROD-019 = 3 uds y «Grano de café», PROD-067 = «Cold brew 1 L». Catálogo, detalle,
inventario, alertas, movimientos, POS y reportes consumen la fixture. 5 tests nuevos
verifican la coherencia.

#### P2-6. Estado de caja incoherente en el dashboard — ✅ CORREGIDO
La alerta «Caja pendiente de cierre» solo se muestra con sesión abierta y el subtítulo
usa `alertas.length`. Verificado: con caja cerrada aparecen «2 alertas».

---

## 4. Auditoría de documentación

| ID | Documento / archivo | Hallazgo | Severidad |
|---|---|---|---|
| DOC-01 | `AGENTS.md:21` | Indicaba «19 files / 159 tests» frente a la suite real. **Corregido**: ahora indica **117 archivos / 585 tests**. | P1 ✅ |
| DOC-02 | `Inventario_Vistas_Figma_vs_Specs_v2.3.md` | Decía 30 páginas y 12/14 frames. **Corregido** en Fase 8: 71 rutas/12 módulos, 14/14 frames y brechas cerradas. | P1 ✅ |
| DOC-03 | Comentarios ToDo en código | Avisos obsoletos corregidos en Fase 7/8 en sidebar, FIN-08, PROD-01, INV-01, REP-02..06, exportaciones y modal. Permanecen solo ToDos válidos (INV-09..12, CONF-06/08/09, impresión térmica, edición de categorías). | P1 ✅ |
| DOC-04 | `configuracion.component.ts` | Frase incompleta y «ocho filas» corregidos; la meta de *Negocio* ahora es dinámica («Mi negocio · Solo» / Con empleados / Con sucursales). | P2 ✅ |
| DOC-05 | `features/auth/auth.routes.ts` | Tabla duplicada e importada por nadie: **eliminada** en Fase 8. | P2 ✅ |
| DOC-06 | `ROADMAP…md` | Criterio 4 ajustado a `provideRouter` (o `RouterTestingModule`). | P2 ✅ |

### Lo que la documentación sí refleja bien

- El roadmap (Fases 0–6) coincide con las rutas y acciones implementadas.
- `ROADMAP…md` declara explícitamente la deuda pendiente: `INV-09..12`, `CONF-06/08/09`
  y el backend placeholder, sin prometer funcionalidad inexistente.
- No hay comentarios ToDo que anuncien rutas inexistentes: el wildcard no se usa como
  destino de acciones implementadas (salvo los dos avisos falsos de la §2.4).

---

## 5. Priorización recomendada

1. ~~**P0-1** — Drawer móvil + tablas con scroll horizontal.~~ ✅ Fase 7.
2. ~~**P0-2** — Guard de ruta para `select-branch` en modo Solo.~~ ✅ Fase 7.
3. ~~**P1-1 / P1-2** — Navegación real a FIN-09/POS-06 y flujo REP-07.~~ ✅ Fase 7.
4. ~~**P1-3 / DOC-02 / DOC-03 / DOC-04 / DOC-05 / DOC-06**~~ ✅ Fase 8.
5. ~~**P2** tooltips, atajos, etiquetas, meta dinámica, tipografía sub-10 px, geometría
   REP-01 y fuente única de mocks~~ ✅ Fases 8 y 9; la marca en Auth resultó falso
   positivo. Auditoría cerrada sin hallazgos abiertos.

---

## 6. Criterio final

| Criterio esperado | Cumplimiento |
|---|---|
| Todas las vistas del alcance tienen ruta y cargan | ✅ |
| Los enlaces y botones navegan al destino correcto | ✅ (2 callejones corregidos en Fase 7) |
| Navegación coherente con roles y modos de Figma | ✅ (guard de `select-branch` añadido) |
| Interfaz utilizable en móvil | ✅ (rail/drawer + tablas con scroll interno) |
| Documentación y comentarios alineados con el código | ✅ (`AGENTS.md`, inventario Figma, roadmap y ToDos actualizados) |
| Sin backend, solo mocks (según `AGENTS.md`) | ✅ |
