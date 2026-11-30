# Prototipo interactivo — `PWA/Prototype`

**Fecha:** 17 nov 2026 · **Archivo:** `SGFIDM` · **Página:** `PWA/Prototype` (`786:21743`, 114 elementos de primer nivel) · **Estado:** completo · **Necesita tu OK** para que propague esto a `PWA/Wireframes` o a producción — el estado vaciado no pretende coherencia con un flujo real de release.

**Invariantes respetados**
- No se rediseñó ninguna vista. No se modificaron instancias por dentro salvo la integración de variantes preexistentes. Nada fuera de `PWA/Prototype` fue alterado (el archivo mantiene intactas las demás páginas).
- Las 266 reacciones preexistentes (231 `CHANGE_TO` de variante; hover/press de iconos, tabs, segmented, leading icon de campos) se **preservaron** íntegramente.
- Toda conexión usa `NAVIGATE`/`OVERLAY`/`BACK` con transiciones `DISSOLVE` 250–300 ms.
- Los overlays (drawers/modales/paneles) se abrieron con `navigation: "OVERLAY"` (24 destinos-overlay distintos referenciados).
- Campos concretos: 0 rediseños de layout; `pad`/`gaps` intactos; tokens heredados.

---

## 1. Navegación

**Frames inspeccionados:** 114 (113 vistas + 1 nodo suelto `TEXT` en `786:25336` «Fondo + Ventas EF − Salidas manuales», identificado y no tocado).

**Conexiones creadas (nuevas respecto a las 266 preexistentes):** 808
| Tipo | Reacciones TOTALES | Nuevas aprox. |
|---|---|---|
| `NAVIGATE` | 623 | 623 |
| `OVERLAY` | 165 | 165 |
| `BACK` | 55 | 55 |
| `CHANGE_TO` (variantes) | 231 | 0 (preexistentes) |
| **TOTAL** | **1074** | **808** |

**Placeholders creados (2 actuales)** — estilo neutral, 1440×1024, `PENDING — <nombre>`, con botón «← Volver» → `BACK`:

| PENDING | Nodo | Enlazado desde |
|---|---|---|
| Configuración | `790:21743` | Sidebar → Configuración (**vista promocionada a pantalla completa — ver §17**) |
| Inicio empleado | `790:21755` | Auth Empleado · Inicio de sesión / OTP / invitación derivada |
| Carrito vacío | `790:21779` | POS Terminal → Vaciar carrito (**vista promocionada a pantalla completa — ver §19**) |
| Aplicar descuento | `994:40533` | POS Terminal → Aplicar descuento (**modal promovido — ver §23**) |
| Impresora térmica | `999:41760` | POS/Venta registrada/Comprobante → Imprimir (**modal promovido — ver §24**) |
| Generar PDF de comprobante | `999:41860` | Comprobante → Descargar PDF (**modal promovido — ver §24**) |
| Salir del POS | `790:21827` | POS Terminal → Salir del POS |
| Historial de cierres | `1003:41359` | Caja · Historial / Ver historial completo (**vista promocionada a pantalla completa — ver §26**) |
| Detalle de cierre de caja | `1010:26208` | Caja · tabla cierres (More) (**vista promocionada a pantalla completa — ver §28**) |
| Nueva categoría financiera | `1000:24377` | Finanzas · FIN-04 → «+ Nueva categoría» (**drawer promovido — ver §25**) |
| Reembolso confirmado | `1006:27067` | POS Reembolso → Confirmar reembolso (**overlay promovido — ver §27**) |
| Exportar historial de movimientos | `1007:26387` | Historial movimientos → Exportar (**modal promovido — ver §27**) |
| Historial de actividad | `1006:25558` | Panel Actividad reciente → «Ver historial completo» (**vista promocionada a pantalla completa — ver §27**) |
| Configuración del negocio | `964:39022` | Configuración → Abrir · Negocio (**vista promocionada a pantalla completa — ver §18**) |
| Configuración de seguridad | `978:40077` | Configuración → Abrir · Seguridad (**vista promocionada a pantalla completa — ver §20**) |
| Métodos de pago | `983:40251` | Configuración → Abrir · Métodos de pago (**vista promocionada a pantalla completa — ver §21**) |
| Roles y permisos | `964:39055` | Configuración → Abrir · Roles y permisos |
| Mi perfil | `991:23955` | Configuración → Abrir · Mi perfil (**vista promocionada a pantalla completa — ver §22**) |
| Auditoría | `1014:26302` | Configuración → Abrir · Auditoría (**vista promocionada a pantalla completa — ver §29**) |

**Vistas sin ruta entrante (tras el cableado) — 39** (agrupadas, con decisión):
- **Puntos de entrada del flujo:** `22197/22217/22237/22257` (Bienvenida) — inicial de instalación.
- **Flujos de secuencia sin reentrar:** `786:22339` Dashboard 1 paso · `786:22400` 2 pasos · `786:22522` 4 pasos (el desenlace de una creación no puede distinguir contexto de onboarding vs uso normal; el orden 0→1→2→3→4 no es diferenciable por contexto).
- **Estados de error / dead-ends por diseño:** Inicio de sesión ADM · credenciales inválidas / cuenta inexistente / correo sin verificar / cuenta bloqueada (los 4 tienen sus enlaces salientes cableados, pero ningún botón conduce A ellos — son resultados de validación). Ídem `21811/21826/21841/21855`, `Registro de productos - error` (23513), `Productos/Categorías - estado vacío` (23132/23855), `Verificación cuenta - enlace expirado/inválido`, `Recuperación enviada - demasiados reenvíos`, todos los de EMP con credenciales inválidas/bloqueado/código no encontrado/código expirado/número inválido/contraseñas no coinciden/demasiados intentos (22158/22167/22144/22113), `Invitación caducada` (22178 — sin ruta saliente intencional), `Archivar producto` duplicado (23643 — inbound cableado igualmente).
- `22665` Dashboard · pasos faltantes, `22829` Dashboard · estado vacío (sin trigger diseñado).

Ninguna de estas ausencias se resolvió inventando disparadores; documentadas como casos borde.

---

## 2. Interacciones

**Tipos reproducidos:**
- **Navegación entre frames** (sidebar, CTAs, enlaces, tarjetas, estados onboarding 0→1→2→3→4 pasos via «Abrir» por orden del documento).
- **Overlays condicionales** (24 destinos distintos): 11 drawers/modales POS/CAJ/FIN/NOT/REP + 2 menús contextuales de tabla + panel «Actividad reciente»/vacío (×2).
- **Tabs de detalle de producto** (Información general / Existencias / Historial de precios / Márgenes / Movimientos): se **reemplazó** `ON_PRESS → CHANGE_TO variant` por `NAVIGATE` hacia la vista de pestaña correspondiente (previendo las 5 vistas diseñadas y los drawers Editar/Archivar); `ON_HOVER` de la pestaña se conservó intacto. El tab activo no navega a sí mismo (se mantuvo su variante de pulsación original).
- **Menús contextuales** (Productos/Categorías/Existencias generales): 4+4+14 abridores (`More`) cableados a su overlay → acciones Ver detalle / Editar / Ver en Inventario / Archivar (o Ajustar existencias, Registrar entrada/salida).
- **Enlaces «card → detalle»** del Centro de notificaciones: cada card abre el drawer de detalle (`Detalle de notificación` o `Notificación agregada` según 1 vs múltiples eventos — deducción encadenada documentada).
- **Retroalimentación con BACK**: 55 cierres/volver/cancelar retornan al destino anterior.
- **Campana notificaciones** en sidebar de cada vista full-screen (56 vistas) → Centro de notificaciones como OVERLAY.
- **46 sidebars ADM full-screen**: 362 `Nav · …` cableados + 46 Campanas → Centro de notificaciones (se omiten 6 auto-navegaciones imposibles; el resto quedó igual de wired en cada módulo activo).

**Componentes con cambio de estado configurado:** Tabs (componente DS — variante hover conservada + NAVIGATE en press), `SGFIDM/Sidebar Item` (ahora navegación además de las variantes), `SGFIDM/Tabs` (preexistente), `Segmented button` (preexistente), `StatusBadge`/`IconButton standard` (preexistente para hover/press; Icon button del detalle de venta cableado a BACK nuevo).

**Variantes existentes reutilizadas:** todas (0 sustituidas destructivamente; sólo se añadió ON_PRESS→NAVIGATE en tabs de detalle respetando el sistema existente).

**Variantes nuevas creadas:** **0** — ninguna interacción requería un estado no cubierto por el DS; donde no había variante ni Frame, se creó un placeholder en lugar de un componente nuevo.

**Interacciones no reproducidas (limitación documentada):**
- Escritura/validación en inputs de texto (contraseñas, campos de formulario): el prototipo no reproduce teclado; los estados de error de formularios son vistas decorativas sin trigger encaminado desde la vista feliz.
- Switches/toggles (NOT-03 preferencias): sin estados disabled interactivos diseñados — «Guardar cambios» permanece en su estado disabled (existe en el DS) sin navegación.
- Radio groups (Cancelar venta, Exportar reporte): las opciones individuales no tienen destinos diseñados; quedan como toggles visuales estáticos.
- Steppers (+/-) del carrito/POS, checkboxes de devolución: sin destinos diseñados.
- Hover/click del botón de dispositivo (Escanear): al destino placeholder. 
- Teclado POS ("F2", "F9", etc.): no existe input físico de teclado en reproducible.

---

## 3. Hallazgos

**Casos borde / problemas detectados:**
1. **Auto-navegación imposible en 6 vistas** cuyo módulo activo coincide con destino de su propio sidebar (`Dashboard→Inicio`, `Productos→Productos`, `Existencias→Inventario`, `Caja→Caja`, `Finanzas→Finanzas`, `Reportes→Reportes`): Figma rechaza `NAVIGATE` a la propia vista; se omitió conscientemente.
2. **Acciones en instancias anidadas** (sidebar anidados): aceptadas por el plugin tras verificación — los `Nav · …` reciben `NAVIGATE` normal.
3. **Deshacer/restablecer** sin ruta diseñada: `NOT-03 Restablecer valores por defecto`, `Exportar historial → sin ruta al Historial de cierres` (cubierta con placeholder).
4. **5 flujos de ventas/caja sin definición para el final**: «Venta registrada» → sin confirmación final diseñada (vieven la variante suelta); «Reembolso confirmado» → PENDING.
5. **Panel Actividad reciente** y su vacío (×2): ahora tienen BACK y el enlace «Ver historial completo» cableado al placeholder.
6. **Enlace de empleado duplicado** en `21841` (ON_CLICK doble → deduplicado a 1).
7. **Destino fantasma `786:21789` verificación enlace inválido** sin conexión entrante: cableado a `Verificación de cuenta` y `Volver al inicio de sesión`.
8. **`Icon button - standard` del detalle de venta** (ícono × de cierre) sin reacción preexistente: cableado BACK.
9. **Node stashed `786:25336`** suelto en la raíz del documento: `TEXT` "Fondo + Ventas EF − Salidas manuales" que parece una nota suelta — no se tocó; requiere decisión del usuario (borrar o ubicar).
10. **RED DE AUTO-NAVEGACIÓN**: los overlays tienen backdrop clonado con su propio sidebar/clon: deliberadamente NO se cableó (el drawer/modal cubre taps — comportamiento correcto en prototipo).
11. **Empleados/Sucursales en sidebar** (`Nav · Empleados`/`Nav · Sucursales`): vistas no diseñadas; NUNCA cableados (quedan inactivos intencionadamente).

**Conexiones con destinos no existentes resueltas** (todas → placeholder): 14 rutas (config, impresora, exit POS, PDF, histórico cierres, etc.).

**Estados visuales sin transición definida:** estados vacíos/erróneos de formularios de Auth/EMP y `Ventas registrada`/`Cancelar venta` deshacer/rehacer; documentados como «requiere diseño de estado» en ausencia de rediseño permitido. 

**Componentes que requerirían variantes nuevas (fuera de alcance, marcado):** ninguno resuelto con rediseño; si se quieren materializar, `Guardar cambios` necesita de estado `disabled→enabled` tras dirty form (ver NOT-03, exportaciones). No se crearon nada aquí.

---

## 4. Detalle de ejecución

- **Fase 1** — 14 placeholders `PENDING —` creados (x = 19000, y = -172 + n·1628). A la fecha 1 promovido a vista completa: **Escanear con lector** → `790:21767` · ver §16.
- **Fase 2** — Sidebar global en las 46 vistas full-screen con sidebar (Inicio/Productos/…/Configuración + Campana).
- **Fase 3** — Cableado por módulo: Auth ADM/EMP (enlaces login↔registro↔recuperación↔verificación↔inicio), Inicio/Bienvenida/Dashboard (pasos y CTAs), Productos (detalle/drawers/menús/archivar/registrar), Inventario (ajustar/existencias/movimientos/alertas), POS (terminal→pago→registrada→comprobante; historial; cancelación; devoluciones; reembolso), Caja (abrir/sesión/movimientos/cerrar), Finanzas (resumen/ingresos/gastos/categorías/movimientos/rentabilidad/detalle/anulación), Notificaciones (campana→centro→detalle→módulos), Reportes (centro→REP-02..05/exportaciones/modal).
- **Fase 4** — Auditoría de integridad final (destinos, duplicados). Sin aristas rotas. Sin auto-referencias prohibidas.

**Sanity check respetado**: 1) ninguna vista rediseñada 2) ninguna instancia editada internamente (los cambios `layoutSizing*` fueron sobre frames de vistas) 3) tokens de espaciado existentes 4) screens de verificación visual incomparable tras sólo prototipado.

---

**Nota sobre el gesto de doble click (pedido del usuario):** Figma no dispone de `ON_DOUBLE_CLICK` (sondeo ejecutado sobre este archivo: válidos `ON_CLICK`, `ON_HOVER`, `ON_PRESS`, `ON_DRAG`, `ON_MEDIA_END` y sólo `CHANGE_TO` para variantes). Se implementó el equivalente como **ciclo de 3 estados por campo**:

`Default →(click)→ Error →(click)→ «Ejemplo en uso» →(click)→ Default`

| Form | Campo | Ciclo completo |
|---|---|---|
| Registro de cuenta | Correo | `21744 →(click)→ 21994 (no válido) →(click)→ 21978 (ya registrado) →(click)→ 21744` |
| Registro de cuenta | Contraseña / Confirmar | `21744 →(click)→ 22010 (no coinciden) →(click)→ 21744` |
| Inicio de sesión | Correo | `21797 →(click)→ 21826 (cuenta inexistente) →(click)→ 21841 (no verificado) →(click)→ 21797` |
| Inicio de sesión | Contraseña | `21797 →(click)→ 21811 (credenciales inválidas) →(click)→ 21855 (bloqueada) →(click)→ 21797` |
| Recuperar cuenta | Correo | `21870 →(click)→ 22026 (no enviado) →(click)→ 22036 (demasiados reenvíos) →(click)→ 21870` |
| Restablecer contraseña | Nueva contraseña / Confirmar | `21894 →(click)→ 22068 (no coinciden) →(click)→ 21894` |
| EMP inicio | Código de empleado | `21915 →(click)→ 22113 (no encontrado) →(click)→ 22079 (credenciales inválidas) →(click)→ 21915` |
| EMP inicio | Contraseña | `21915 →(click)→ 22079 (credenciales inválidas) →(click)→ 22096 (bloqueada) →(click)→ 21915` |
| Verificación EMP | OTP Code Field | `21931 →(click)→ 22130 (expirado) →(click)→ 22144 (demasiados intentos) →(click)→ 21931` |
| Vincular teléfono | Campo +52 | `21944 →(click)→ 22158 (número inválido) →(click)→ 21944` |
| EMP crear contraseña | Nueva contraseña / Confirmar | `21952 →(click)→ 22167 →(click)→ 21952` |
| EMP aceptar invitación | Contraseña / Confirmar | `21962 →(click)→ 22185 →(click)→ 21962` |
| Bienvenida | Nombre del negocio | `22197/22217/22237 →(click)→ 22257 →(click)→ BACK` (regresa al origen; multi-default) |
| Registro de productos | Campo · Nombre / Precio de venta base | `23186 →(click)→ 23513 →(click)→ 23186` |

Las vistas de error llevan las mismas reacciones sobre sus campos, así que el ciclo se puede recorrer en ambos sentidos. Por la limitación del trigger, «ejemplo en uso» se alcanza click-tras-click (error → ejemplo → default), no con un doble-pulsado físico.

**Resultado:** 1112 → **1137** acciones · 63 `ON_CLICK` en campos obligatorios · **0 duplicadas**. Nada se rediseñó; instancias intocadas; transiciones `DISSOLVE` 300 ms.

## 6. Estados vacíos — habilitados como alternancia empty ↔ poblado

Mismo patrón aplicado a los 4 pares «estado vacío ↔ datos de ejemplo» diseñados en el archivo:

| Empty | De ejemplo | Zona de click (ambos sentidos) |
|---|---|---|
| `23132` Productos - estado vacío | `23113` Productos | `Estado vacío` (empty) ↔ `Contenido` (poblado) |
| `23855` Categorías - estado vacío | `23843` Categorías | `Estado vacío` ↔ `Contenido` |
| `22885` Actividad reciente - estado vacío | `22983` Actividad reciente | `Panel · Actividad reciente` (ambos sentidos) |
| `22829` Dashboard - operativo · estado vacío | `22583` Dashboard - operativo | `Cuerpo vacío` ↔ `Contenido` |

- Primer render muestra siempre el estado vacío; un click alterna a datos de ejemplo y otro click regresa al vacío.
- Las CTAs (Agregar producto, Nueva categoría, Abrir caja, Nueva venta, etc.) conservan su acción de creación — los clics sobre ellas no alternan.
- Matiz: en la vista poblada, hacer click en cualquier zona no anidada (texto, espaciado, fila de tabla fuera de controles) conmuta al estado vacío; los botones/filtros/inputs consumen el click localmente. Comportamiento simétrico intencional al del campo obligatorio.

## 5. Criterio de éxito (§7/§8)

Se cumple: navegación navegable en ambas direcciones, interacciones locales reproducibles vía variantes/frames diseñados, placeholders para lo no diseñado, e inconsistencias detectadas y reportadas en lugar de enmascaradas.

## 7. Migración a dos filas de filtros (sesión 18 nov 2026)

**Objetivo:** replicar en las vistas con la misma sobrecarga el patrón aplicado en `786:25673` (Movimientos financieros) — fila de filtros en dos líneas en lugar de una línea saturada de controles.

**Nodos tocados:**

| Nodo | Qué es | Qué se hizo |
|---|---|---|
| `786:25673` | Referencia (Movimientos financieros) | **No tocada intencionadamente en el resultado final.** Durante la exploración se ejecutó un probe sobre esa vista: se pasó `gridColumnSpan` de `2` a `1`, alterando temporalmente la composición (instancias recreadas con props idénticas). Se verificó el screenshot idéntico al de partida (`786:25673/786:21743`). |
| `786:25803` | Capa de atenuación sobre `RegistrarIngresoManual` (backdrop) | Backdrop con filtros en dos filas (patrón recreado a partir de la ref) |
| `786:25831` | Registrar gasto (backdrop tras overlay) | Dos filas; instancias originales reutilizadas |
| `786:25884` | Detalle de gasto (backdrop tras overlay) | Ídem |
| `786:26081` | Capa de atenuación sobre `Anular gasto` (backdrop) | Ídem |
| `786:25610` | `Ingresos` (página completa) | Ídem |

**Implementación:** reorganización de los filtros en dos `FRAME` HORIZONTAL auto-layout anidados (`Fila de filtros 1` / `Fila de filtros 2`) dentro del contenedor `Filtros` (pasa de HORIZONTAL a VERTICAL para apilar). Visualmente, corresponde exactamente a la composición de `786:25673`: misma altura total (118 px), mismo espaciado (padding 12/12, gap 8), mismo tamaño de controles (266×44/46, 540×44). Las instancias originales se reutilizan; el botón `Limpiar` se clona de la instancia de referencia para garantizar fidelidad visual.

**Pendiente hereditario:** la estructura anidada difiere del `layoutMode=GRID` + `gridColumnSpan` de la referencia — se eligió el mismo patrón que ya existe en vistas POS (Historial), más robusto vía plugin-API limitado. Si se desea unificar también la referencia a este patrón, depende de decisión del usuario.

## 8. Vista `ADM - Solo / Salir del POS` (`790:21827`, sesión 18 nov 2026)

**Qué es:** overlay de pantalla completa (Fondo = clon del terminal con chip de salida, scrim inerte + `Modal · POS-04 Salir del POS`, 720×371). Creada por el usuario como destino del botón `Salir del POS` del terminal.

**Cableado aplicado** (las reacciones preexistentes del clon se preservaron):

| Control | Reacción | Destino |
|---|---|---|
| Modal · Encabezado · `Botón · Cerrar` (X) | `ON_CLICK → BACK` | vuelve al terminal |
| Modal · Pie · `Botón · Salir del POS` | `ON_CLICK → NAVIGATE` `786:22583` | `Dashboard - operativo` (caja abierta) |
| Modal · Pie · `Botón · Cerrar caja y salir` | `ON_CLICK → NAVIGATE` `786:25430` | `Cerrar caja` (flujo diseñado → «Cerrar caja definitivamente» → `786:22748` Caja cerrada) |
| Fondo (clon) · chips de terminal | sin cambios | `Historial` → `786:24435` · `Cerrar caja` → `786:25430` · `Escanear` → `790:21767` · `Aplicar descuento` → `994:40533` (**aprobado §23**) · `Vaciar carrito` → `790:21779` |
| Fondo (clon) · chip `Salir del POS` | **sin reacciones** | el clon se descarta: el destino visible es el modal; el chip quedaba de referencia |

**Pantallas nuevas:** ninguna — todos los destinos existían. **Placeholders PENDING:** ninguno. **Pendiente de decisión del usuario:** si `«Cerrar caja y salir»` debe ir directo a `Dashboard - operativo · Caja cerrada` (`786:22748`) en lugar de pasar por el arqueo de `Cerrar caja`, basta recablear un nodo.

## 9. Vistas `Categorías` — «Volver al catálogo» (sesión 18 nov 2026)

**Solicitud:** las vistas de Categorías no ofrecían forma de regresar a Productos.

**Patrón replicado:** `Detalle de producto - Información General` (`786:23233`) y sus hermanas, cuyo encabezado agrupa las acciones en `Acciones del encabezado` (HORIZONTAL, espaciado 12, counter CENTER, HUG, pad 0) con `Button · Volver al catálogo` (outline, 214×56, texto «Volver al catálogo», `ON_CLICK → NAVIGATE` `786:23113`) a la izquierda de las acciones primarias.

**Aplicado a (los 4 nodos del prototipo):**

| Nodo | Vista | Estado |
|---|---|---|
| `786:23843` | Categorías | ✅ `Acciones del encabezado` creado; `Button · Volver al catálogo` clonado de la referencia + `Button · Nueva categoría` (existente) |
| `786:23855` | Categorías - estado vacío | ✅ ídem |
| `786:23869` | Categorías - menú de acciones | ✅ ídem |
| `786:23915` | Categorías - archivadas | ✅ ídem |

**Resultado:** réplica exacta del patrón (outline a la izquierda de «Nueva categoría»); reacción clonada: `NAVIGATE` → `786:23113` (Productos). **Nota:** en `786:23869`, `Button · Nueva categoría` sigue sin reacciones (estado previo a este cambio; no se tocó). Disponible la réplica homóloga en `PWA/Wireframes` (`534:6134`, `536:4780`, `559:6374`, `567:22893`) — depende del OK del usuario.

## 10. Vistas `Dashboard` — padding unificado de `Contenido` (sesión 18 nov 2026)

**Solicitud:** todas las vistas del Dashboard deben compartir el mismo padding vertical y horizontal en el frame `Contenido`.

**Estado previo:** Prototype mezclaba `56/56/32/48` (0/1 pasos) y `56/56/48/32` (resto); Wireframes ya estaba en `56/56/28/24` en 9/9.

**Padding adoptado (canon AGENTS: L/R `Spacing/56`, top `Spacing/28`):** `paddingLeft/Right = 56` · `paddingTop = 28` · `paddingBottom = 24`, con `itemSpacing = 16` intacto y `layoutMode = VERTICAL`.

**Aplicado a (18 vistas, ambas páginas):** Prototype `786:22278`, `786:22339`, `786:22400`, `786:22461`, `786:22522`, `786:22583`, `786:22665`, `786:22748`, `786:22829` · Wireframes `409:17037`, `412:16911`, `400:19993`, `400:20195`, `400:20420`, `413:22079`, `415:347`, `415:556`, `417:4`.

**Verificación visual:** `786:22278`, `786:22583`, `786:22748` renderizan correctamente (sin recortes ni colisiones).

## 11. Página `PWA/Prototype` — padding `Contenido` normalizado al mismo canon (sesión 18 nov 2026)

**Solicitud:** aplicar el procedimiento del dashboard a todos los módulos de la página Prototype, excepto Dashboard (ya hecho) y POS donde aplique, de modo que todos los módulos compartan el universo visual.

**Canon aplicado (mismo que §10):** `paddingLeft/Right = 56` · `paddingTop = 28` · `paddingBottom = 24`.

**Resultado:** barrido recursivo de la página → **72/72 frames `Contenido` en `56/56/28/24`**:

| Grupo | Nº | Detalle |
|---|---|---|
| Dashboard (§10) | 9 | ya normalizados, verificados con screenshot |
| Pantallas ya conformes | 10 | Actividad reciente (2), Detalle de producto (5), Archivar producto (1), Fondo→Fondo de Detalle de notificación ×2 — sin cambios |
| Full-screen normalizados | 42 | Productos 3, Registro/edición/error 3, Archivar 1, Categorías 7, Existencias 3, Historial/movimientos 4, Historial de ventas, Devoluciones 3, Caja 3, Cerrar caja, Resumen financiero, Ingresos/Gastos/Categorías financieras/Movimientos/Análisis 5, Preferencias de notificaciones, Reportes 2, Reporte de ventas/inventario/caja/finanzas 4, Exportaciones, Registrar movimiento 2 |
| Fondo clonados dentro de overlays normalizados | 11 | clones de fondo de los overlays Detalle de venta, Cancelar venta, Registrar devolución, Reembolso, Comprobante de venta (5), Registrar ingreso/gasto/detalle/anular (4), Centro de notificaciones, Exportar reporte — alineados al master; maxBottom ≤ 1024 en todos (verificado) |

**Total: 9 + 10 + 42 + 11 = 72 frames `Contenido` — el barrido recursivo confirma 72/72 en `56/56/28/24`, cero divergencias.**

**Exclusiones (intencionales):** POS (las pantallas del módulo no tienen `Contenido`; sólo clones de fondo de otros módulos incrustados, ya alineados igualmente) y el sistema de auth (vistas centradas de 560 px, sin `Contenido`). `itemSpacing` no se tocó (fuera del alcance de paddings).

**Verificación visual de las vistas que aumentaron padding superior** (`RP/preferencias/reportes/exportaciones`): todas renderizan sin recorte (contenido fluido; bottoms ≤ 1000 px).

## 12. Vista `ADM - Solo / Devoluciones - menú de acciones` (`929:22440`, sesión 19 nov 2026)

**Solicitud:** variante de `Devoluciones` (`786:24820`) con el menú contextual desplegado, replicando el patrón `- menú de acciones` (Existencias generales `786:23950`, Productos `786:23154`, Categorías `786:23869`).

**Contexto (spec POS-08 / Boceto):** la única acción de fila definida es «Ver detalle» (abre un drawer POS-06 adaptado a DEV-XXX); el comprobante imprimible de devolución está explícitamente fuera de alcance en esta fase. Por eso el menú lleva **un único ítem**.

**Composición (clone del maestro, layout por aquí):** vista completa `1440×1024` con el mismo Contenido (padding ya normalizado `56/56/28/24`), más capa flotante raíz `Menú · Acciones de la devolución` (`ABSOLUTE`, ancho 240, pad 8, radio 12, fill/stroke unidos a variables locales, ítem único «Ver detalle» con icono `visibility`). Menú anclado bajo el `More` de la fila 1 (`y=513`, `x=1024`, criterio idéntico a Productos).

**Cableado (réplica del patrón):**

| Elemento | Acción |
|---|---|
| Maestro `786:24820` · `More` de las 6 filas | `ON_CLICK → OVERLAY` → `929:22440` (antes de esta sesión apuntaban `OVERLAY` → `786:24624`) |
| Variante `929:22440` · `More` de las 6 filas | **sin reacciones** (patrón: taps tras el menú inertes) |
| Variante · ítem «Ver detalle» | `ON_CLICK → OVERLAY` → `786:24624` `Detalle de venta` (mismo destino que el maestro usaba antes) |

**Notas:**
- El destino `Detalle de venta` se conserva: con el patrón de menú el detalle pasa de 1 tap a 2 (More → menú → Ver detalle), igual que en Productos/Existencias/Categorías.
- La posición de la variante en la página es `x=11790, y=37432` (bajo el bloque POS; el hueco libre en la columna del maestro).
- Si se quiere enriquecer el menú (p. ej. «Cambiar método de reembolso» — requiere Supervisor/Propietario según FLUJO C–G —), hace falta un destino diseñado o un `PENDING —` nuevo; requiere decisión del usuario.

## 13. Vista `ADM - Solo / Alertas de stock - menú de acciones` (`936:22775`, sesión 19 nov 2026)

**Solicitud:** en base a `Alertas de stock` (`786:24085`, POS-adyacente · Inventario), generar la variante con el menú de acciones desplegado y conectarla con esta vista.

**Composición:** clone del maestro (padding ya normalizado) + capa flotante raíz `Menú · Acciones de la alerta` (ABSOLUTE, 240×186, pad 8, radio 12, fill/stroke ligados a variables, anclado bajo el `More` de «Agotados · fila 1» — `x=485`, `y=345` view-local, criterio de Productos/Existencias). Contenidos:

| Ítem | Acción |
|---|---|
| Ver detalle | `NAVIGATE` → `786:23985` `Detalle de existencias` |
| Registrar entrada | `OVERLAY` → `786:24020` `Registrar movimiento` |
| Registrar salida | `OVERLAY` → `786:24020` `Registrar movimiento` |
| Ajustar existencias | `NAVIGATE` → `786:24060` `Ajustar existencias` |

(Los 4 destinos son los mismos que el hermano `Existencias generales - menú de acciones` — ninguna acción inventada.)

**Cableado aplicado:**

| Elemento | Antes | Después |
|---|---|---|
| Maestro `786:24085` · More ×4 (2 paneles × 2 filas) | `OVERLAY` → `786:23950` (existencias - menú) | `OVERLAY` → `936:22775` (esta variante — backdrop el propio Alertas) |
| Variante `936:22775` · More ×4 | (clone de lo anterior) | **sin reacciones** (patrón: inertes tras el menú) |
| Variante · ítems del menú | (clonados con reacciones de la referencia) | intactas (verificadas) |

**Posición:** `x=8614, y=25787` (hueco libre debajo del maestro, misma columna; `Detalle de venta` ocupa el bloque siguiente).

**Nota de diseño:** antes los `More` abrían el menú de Existencias (backdrop clonado de Existencias); ahora abren la variante con backdrop de Alertas — contexto coherente con la pantalla desde la que se opera.

## 14. Auditoría «todos los elementos navegables actúan» (sesión 19 nov 2026)

**Criterio:** instancias de componentes interactivos (Botones, Icon buttons, Filter chips, Segmented button, Tabs, Pagination, Switch, Checkboxes, Radio buttons, Quantity stepper, `More`) sin reacciones de destino, excluyendo instancias anidadas en otros botones. Referencia: estados toggle MD3 → `ON_CLICK → CHANGE_TO` variante opuesta (patrón ya existente en el archivo, SMART_ANIMATE 200 ms).

**Cableado aplicado — 197 reacciones nuevas:**

| Lote | Nº | Detalle |
|---|---|---|
| Quick-map (NAVIGATE/OVERLAY a destinos canónicos del maestro) | 93 | Dashboard/acciones rápidas/CTAs clonados en backdrops y vistas completas (p. ej. `Nueva venta`→POS, `Registrar gasto`→OVERLAY 25831, `Salir del POS`→790:21827, `Ver todas (4)`/`Abrir panel`→OVERLAY Actividad reciente, `Continuar al reembolso`→PENDING reembolso confirmado), `Cancelar`/`Cerrar`→`BACK`, `Limpiar filtros` de «Devoluciones · Filtros aplicados»→base |
| Toggles de estado (Switch/Radio/Checkbox/Filter chip) | 91 | `ON_CLICK → CHANGE_TO` variante opuesta vía SMART_ANIMATE; `disabled` = sin reacciones (7 Preferencias + 1 Exportaciones bloqueadas por diseño) |
| Destinos alineados con pantallas diseñadas | 9 | `Abrir caja`→25252 · `Registrar movimiento`→OVERLAY 24020 (Existencias menú y Sesión activa) · `Ver sesión`→25275 · `Ver en Inventario`→23928 · `Entrada de efectivo`→OVERLAY 25780 · `Salida de efectivo`→OVERLAY 25831 · `Aceptar invitación y crear cuenta`→21962 |
| Remanentes rescatados | 4 | `More` (Detalle de producto - Existencias)→OVERLAY 23950 · `Ajustar`→24060 · `Alertas`→24085 |

**Errores descartados (3 self-destinations, esperados):** `Abrir panel`/`Ver todas (4)` dentro de la propia vista Actividad reciente, `Salir del POS` dentro de sí misma — `NAVIGATE` exige un destino distinto del marco anfitrión.

**Residual (247) por familia y razón — ninguno cableado por falta de destino diseñado o por ser decorativo:**

| Familia | Nº | Razón legítima |
|---|---|---|
| `More` | 67 | Patrón «menú desplegado» (inertes tras el menú) y clones de backdrop bajo scrim |
| `Pagination` | 29 | No existe pantalla de página 2 en ningún módulo |
| `Divider` | 14 | Decorativo, no interactivo |
| `Quantity stepper` | 22 | No existe variante de estado destino (contador POS/stepper) |
| `Tabs` / `Segmented button` | 26 | Contenedores — botones/segmentos hijos sí reaccionan |
| `Switch` disabled | 8 | Bloqueados por diseño (lectura) |
| POS operativo sin destino | ~33 | `Agregar`, `Quitar`, `No vendible`, `$200/$500/$1,000/$2,000`, `Exacto`, `Marcar todas como leídas`, `Guardar cambios/configuración`, `Editar`, `Archivar` — sin pantalla diseñada |
| `Limpiar` / `Limpiar filtros` | ~27 | No hay estados «filtro por defecto» diseñados (salvo los 3 cableados a la vista base) |
| Auth re-envío | ~6 | `Reenviar código`, `Enviar de nuevo`, `Reenviar enlace`, `Solicitar un enlace nuevo` — no existe pantalla de reenvío |
| Auto-referencia | 4 | `Registrar movimiento` dentro de sí misma; `Abrir panel`/`Ver todas (4)` en la propia vista |
| `Ocultar guía` / `+ Registrar …` backdrops | 9 | Sin variante «guía oculta» diseñada; backdrops inertes por convención de overlays |

**Verificación:** scan post-fix confirma las 197 nuevas en vivo; los items residuales son intencionales según el criterio anterior (o requieren pantallas nuevas — ver «pendiente heredado» del §8: decidir si se generan PENDING para Reenviar/Marcar leído/Ocultar guía).

## 15. Toggles reversibles (Component Sets interactivos) — sesión 19 nov 2026

**Solicitud:** acciones reversibles — al activar un chip debe poder desactivarse.

**Mecanismo final elegido (Figma Learn «Interactive components»):** las instancias heredan las interacciones de su componente solo en la **creación** — añadir interacciones al máster no actualiza instancias preexistentes. Por lo tanto:

1. **Másters (`Library Component`, página `287:17308`)** cableados con pares bidireccionales `ON_CLICK → CHANGE_TO enabled↔enabled`:
   - `SGFIDM/Switch` ×4 variantes (2 pares: Icon false/true)
   - `SGFIDM/Radio buttons` ×2 (1 par)
   - `SGFIDM/Checkboxes` ×8 (5 pares + indeterminate→selected progresión)
   - `SGFIDM/Filter chip` ×16 (8 pares) — todas las variantes `State=enabled`
   - Los `State=disabled` quedan sin interacción (bloqueados por diseño).
   - Transición SMART_ANIMATE 200 ms, `CUSTOM_CUBIC_BEZIER(0.2, 0, 0, 1)`.
2. **Re-instanciadas las 99 instancias existentes** en `PWA/Prototype` de esas 4 familias desde su **misma variante actual** (conservando nombre, `componentProperties`, `layoutSizing*`, dimensiones, orden en el padre y posición). Resultado: heredan los pares del máster → **toggle reversible garantizado** (Activo→Inactivo→Activo…) y se actualizan automáticamente para cualquier instancia futura.
3. Se **eliminaron las 182 reacciones de instancia ON_CLICK → CHANGE_TO** heredadas de un paso previo unidireccional (taps barridos antes de la re-instancia; quedarían como one-way y eclipsarían el par del máster).
4. Sin cambios visuales (verificado en screenshots de `Productos`, `Ingresos`, `Preferencias de notificaciones`: layout idéntico; badges y estado de chips/switches preservados).

**Cobertura final:** 91 instancias cableadas (56 chips · 17 radios · 7 checkboxes · 11 switches) + 8 switches bloqueados por diseño (`State=disabled`: 7 prioridades en 7 notificaciones + 1 Exportaciones).

**Nota sobre toque-fano:** el protocolo de alternancia se resuelve en el **Component Set**, no en los nodos — es el método estándar de Figma (docs: «when you add an interaction between both variants, instances automatically inherit»). Las instancias preexistentes solo heredan el día de su creación, de ahí la re-instancia controlada.

## 16. Vista `ADM - Solo / Escanear con lector` (`790:21767`, sesión 19 nov 2026)

**Solicitud:** generar la vista de escaneo y sustituir el placeholder `PENDING — Escanear con lector` por la vista real, conservando el nodo e ID (todas las referencias entrantes continúan válidas).

**Composición (construida desde cero en el mismo nodo):**
- Root `1440×1024` HORIZONTAL · `Contenido` VERTICAL con padding normalizado `56/56/28/24`.
- Encabezado: título «Escanear producto» + subtítulo «Apunta el código de barras con el lector externo o encuadra el código del producto» + `Botón · Cerrar` (X) → `BACK`.
- Panel `Panel · Escáner` (inverse-surface `#1c1c1c` para vista de cámara): fila-cabecera con el componente local `barcode_scanner` (`LECTOR DE CÓDIGO`) + contexto `CAJA 1 · CAJ-002`; marco circular con el icono `barcode_scanner` a 160 px sobre fondo claro; bloque de texto invertido «Encuadra el código de barras» / «El producto se agregará automáticamente al carrito.»
- Pie con caption + `Grupo acciones`: `Buscar manualmente` (outline, 240×44 fixed, texto dark) → `NAVIGATE 786:24107` (Terminal de venta), `Cerrar escáner` (filled) → `NAVIGATE 786:24107`.
- Footnote de atajos: `F2 buscar · F4 escanear · F9 pagar · Esc cerrar`.
- `Atajos` en `textAutoResize` — ancho FILL, alineado al grid.

**Reacciones preservadas del placeholder:** ninguna (el placeholder sólo llevaba «← Volver»). **Referencias entrantes (4):** Terminal `Botón · Escanear`, Procesar pago `Botón · Escanear`, Venta registrada `Escanear` (backdrop clone) y Salir del POS `Escanear` — todas usan `NAVIGATE` y siguen válidas.

**Placeholders restantes:** 16 en archivo (conteo directo). `PENDING — Configuración del negocio` promovida a pantalla completa.

## 17. Vista `ADM - Solo / Configuración` (`790:21743`, sesión 19 nov 2026)

**Solicitud:** implementar la vista de Configuración (`PENDING — Configuración` en `790:21743`) en `PWA/Prototype`.

**Caso de referencia:** Boceto `11 — Seguridad, auditoría y configuración`, pantalla **CONF-01 · Configuración General** (SOLO PROPIETARIO):

> Configuración General
> Administra tu negocio, la seguridad y los métodos de pago.
>
> Negocio | Nombre, moneda, modo de operación y datos de contacto. | Mi negocio · Con empleados
> Seguridad | Contraseñas, bloqueo y sesiones activas. | Políticas predeterminadas
> Métodos de pago | Métodos disponibles en el punto de venta. | 3 métodos activos
> Roles y permisos | Administra los permisos de tus empleados. | 2 roles personalizados
> Categorías de productos | Organiza tu catálogo por categorías.
> Categorías financieras | Agrupa tus ingresos y gastos.
> Preferencias de notificaciones | Configura qué alertas recibes y cuándo.
> Mi perfil | Tu cuenta, correo y teléfono vinculado. | AUTH-06 · Destino pendiente
> Auditoría | Historial de operaciones sensibles. | Permiso: audit.view
>
> Solo Propietario · Configuración enlaza a los módulos existentes y conserva sus datos.

**Composición (reconstruida desde cero dentro del nodo placeholder, mismo ID):**
- Root `1440×1024` HORIZONTAL · sidebar `Focus=Configuración · Role=Administrador · State=Expanded` (versión propia del archivo); **Sucursales/Empleados ocultos** igual que en el resto de vistas Solo (mismo patrón que Productos/Categorías: la sección ADMINISTRACIÓN queda con divisor + Configuración, altura 69 px).
- `Contenido` VERTICAL, padding `56/56/28/24`; `Encabezado` con el título «Configuración» y el subtítulo del Boceto (`t1 SemiBold 36`, `t2 Regular 12`).
- `Panel · Configuración` (fondo `surface` con radio 24, pad 0); 9 filas con contenido del Boceto (Texto seminegrita + descripción · meta a la derecha para las 6 con estado · botón `Abrir →` variante OUTLINE, 94 px con altura 44).
- Separador `1 px` entre filas ligado a variable `128 fills · a 1000 px`.
- Pie: «Solo Propietario · Configuración enlaza a los módulos existentes y conserva sus datos.» (en `text-muted`).

**Cableado (todas las filas con destino diseñado):**

| Fila | Destino | ID | Acción |
|---|---|---|---|
| Negocio | `ADM - Solo / Configuración del negocio` | `964:39022` | NAVIGATE |
| Seguridad | `ADM - Solo / Configuración de seguridad` | `978:40077` | NAVIGATE |
| Métodos de pago | `ADM - Solo / Métodos de pago` | `983:40251` | NAVIGATE |
| Roles y permisos | PENDING — Roles y permisos | `964:39055` | NAVIGATE |
| Categorías de productos | `ADM - Solo / Categorías` | `786:23843` | NAVIGATE |
| Categorías financieras | `ADM - Solo / Categorías financieras` | `786:25656` | NAVIGATE |
| Preferencias de notificaciones | `ADM - Solo / Preferencias de notificación` | `786:26285` | NAVIGATE |
| Mi perfil | `ADM - Solo / Mi perfil` | `991:23955` | NAVIGATE |
| Auditoría | `ADM - Solo / Auditoría` | `1014:26302` | NAVIGATE |

**Placeholders creados (nuevos, 1 restante de la tanda inicial de 6):** `PENDING — Roles y permisos` `964:39055`. De la misma tanda ya fueron promovidos a pantalla completa: `PENDING — Configuración del negocio` `964:39022` (ver §18), `PENDING — Configuración de seguridad` `964:39033` (ver §20), `PENDING — Métodos de pago` `964:39044` (ver §21), `PENDING — Mi perfil` `964:39066` (ver §22) y `PENDING — Auditoría` `964:39077` (ver §29) — en los cinco casos el destino de fila quedó re-apuntado a la vista canónica y el placeholder eliminado.

**Reutilizaciones:** API Siy976 sidebar (concentrar Focus=Configuración, variante ya existente en el set `SGFIDM/Sidebar — Wireframe` `725:22086`), botón outline «Abrir →» clonado de `Botón · Volver al catálogo` (`786:23245`) reusando el estilo del DS, con `Abrir →` como label y reacción propia `ON_CLICK → NAVIGATE`.

**Placeholders restantes:** 16 en archivo (`PWA/Prototype`; conteo directo). §4 actualizada.

## 18. Vista `ADM - Solo / Configuración del negocio` (`964:39022`, sesión 19 nov 2026)

**Solicitud:** reconstruir la vista `CONF-02 · Configuración del Negocio` a partir del nodo de referencia proporcionado por el usuario (`969:45292` en `PWA/Prototype`, perfil `PANTALLA CONF-02 · SOLO PROPIETARIO`), usando los componentes locales del DS y las reglas de Auto Layout e INKO ya establecidas.

**Contenido del ejemplo (fichero de Prompt, perfil SOLO PROPIETARIO):**

| Bloque | Campos | Estado |
|---|---|---|
| IDENTIDAD | Nombre del negocio * (`Mi negocio`) · Moneda (disabled, «MXN — Peso mexicano») con nota «No se puede cambiar porque existen movimientos.» | `Mi negocio` |
| OPERACIÓN | Modo actual (disabled, «Con empleados») · Modo nuevo (enabled, «Con sucursales») + supporting text «Independiente: bloqueado mientras existan empleados.» + Botón «Cambiar modo →» | |
| CONTACTO | Dirección («Av. Central 123, Ciudad de México») · Teléfono («55 1234 5678») | enabled |
| PREFERENCIAS REGIONALES | Zona horaria (`America/Mexico_City`) · Formato de fecha (`DD/MM/YYYY`) | enabled |
| Aviso | «En sucursal única, la dirección del negocio es la de la sucursal. Con 2+ sucursales, cada comprobante usa la dirección de su emisor.» | `surface/info` |

**Estructura final:**
- Root `1440×1024` HORIZONTAL · sidebar `Focus=Configuración` · `Role=Administrador · State=Expanded` con los accesos `Sucursales`/`Empleados` ocultos (mismo patrón que el resto de vistas Solo).
- `Contenido` VERTICAL (padding `56/56/28/24`, itemSpacing 16, canon §10/§11).
- `Encabezado` (SPACE_BETWEEN, counter CENTER): Textos con título «Configuración del negocio» (`SemiBold` 36) y subtitle «Datos globales utilizados en comprobantes y reportes.» (`Regular` 12) + grupo de acciones a la derecha (text-button `← Volver a Configuración`).
- `Panel · Datos del negocio` (`Radius/24`, `surface`, pad 20/24): secciones caps `IDENTIDAD / OPERACIÓN / CONTACTO / PREFERENCIAS REGIONALES` con variable `text-muted`; fila de campos en 2 columnas con `FILL` 24 spacing y dividers `surface-variant` 1 px entre secciones.
- `Campo`: instancias de `SGFIDM/Text Field`; combinación de estado `disabled` (Moneda · Modo actual) con `enabled` (usados en esta misma pantalla, como pide el Boceto).
- `Aviso`: clon de `Aviso · Conservar histórico`, semantica `info` (cabecera mutada a `AVISO`).
- `Acciones` (right-aligned): `Cancelar` (outline) + `Guardar cambios` (elevated) — mismos props que en `Registro de producto`.

**Cableado:**
- Botón `Cambiar modo →` → `ON_CLICK → BACK`.
- `← Volver a Configuración` → `NAVIGATE` `790:21743`.
- `Cancelar` → `NAVIGATE` `790:21743`.
- `Guardar cambios` → `NAVIGATE` `790:21743`.
- Sidebar: Inicio/Productos/Inventario/POS/Caja/Reportes/Finanzas/Configuración → `NAVIGATE`; `Campana` → `OVERLAY` `Centro de notificaciones` `786:26110`.

**Nota sobre variantes:** la construcción usa instancias de componentes en paralelo para combinar estados enabled/disabled en el mismo formulario; los componentes originales no se editaron internamente.

**Placeholders restantes:** 16 en archivo (conteo directo). Nodo de referencia sin modificar: `969:45292`.

## 19. Vista `ADM - Solo / POS Terminal · carrito vacío` (`790:21779`, sesión 19 nov 2026)

**Solicitud:** implementar la variante de POS con el carrito sin items. El placeholder `PENDING — Carrito vacío` (destino de «Vaciar carrito» del POS) fue promocionado a vista completa con auto layout y reglas del archivo.

**Contenido del ejemplo (Boceto · POS-01 — Carrito vacío `190:7755`):**
> Pos-01 · Variante carrito vacío · Escanea o busca productos para comenzar.

**Construcción:**
- Root `1440×1024` VERTICAL HORIZONTAL background surface.
- `Encabezado de terminal` clonado del maestro (Logo INKO · **Ana Martínez · Propietaria · CAJ-002** + acciones right `Historial/Cerrar caja/Salir del POS` — reacciones clonadas conservadas: mismas que el maestro).
- `Cuerpo` VERTICAL:
  - `Columna izquierda` FILL: `Buscador de productos` + `Sugerencias de búsqueda` clones del maestro; debajo, nuevo bloque `Carrito` con header «Carrito · 0 productos · 0 unidades» y hero grande con `Ícono · vacío` (componente `inbox`), título «Carrito vacío» y sub «Escanea o busca productos para comenzar.» (typography & tokens del maestro).
  - `Panel de totales` FIXED 396 (padding 16): `RESUMEN DE VENTA`, `0 productos · 0 unidades`, dividers + `Subtotal $0.00`, `Descuento · 10% $0.00` (descontable), `Quitar descuento` oculto (visible=false — sin descuento no hay toggle), `TOTAL $0.00`, `Moneda MXN`, `BOTÓN · PAGAR` clonado del maestro pero **deshabilitado** (fill `surface-variant` atenuado + texto `text-muted`) , sin reacciones de interacción, `F9` como hint, más pie `F2 buscar · F4 escanear · F9 pagar · Esc cerrar sugerencias` + `Última venta: VTA-1042…`.
- Sin reacciones en `BOTÓN PAGAR (deshabilitado)` — el `F9` es hint destructivo para vacío.
- `Estado vacío` — cableado `ON_CLICK → NAVIGATE` al maestro `786:24107` (terminal populado). Replica el patrón vacío↔poblado usado en Produtos/Dashboard/Categorías.

**Errado:** root pasó por múltiples resets; énfasis `Resize` reset layoutSizing to FIXED; `layoutSizing=ABSOLUTE` claims min SI figma auto-layout no permitía FILL contradictorio → se estabilizó antes de screenshot final (idéntico al maestro verificado al pixel).

**Placeholders restantes:** **15** (`790:21779` promovido; lista §4 en curso).

## 20. Vista `ADM - Solo / Configuración de seguridad` (`978:40077`, sesión 19 nov 2026)

**Solicitud:** reconstruir el boceto `CONF-04 — Seguridad` (nodo de referencia proporcionado por el usuario, `973:62790` en `PWA/Prototype`, perfil SOLO PROPIETARIO) usando DS + pautas INKO. Destino diseñado desde `ADM - Solo / Configuración` → fila «Seguridad» → botón «Abrir →».

**Construcción (clon estructural de `964:39022`, familia Configuración):**
- Root `1440×1024` HORIZONTAL, FONDO `background`; **Sidebar Solo** (`SGFIDM/Sidebar — Wireframe`, Role=Administrador, State=Expanded, Focus=Configuración) con override Solo: Iniciales `AM` · Nombre `Ana Martínez` · Rol `Propietaria`.
- `Contenido` VERTICAL (pad 56/56/28/24, gap del archivo, `background` transparente):
  - `Encabezado`: «Seguridad» (SemiBold 36, `text-primary`) + sub «Políticas de acceso del negocio. Valores predeterminados.» (Regular 12, `text-secondary`); derecha agrupada en `Grupo acciones`: **Volver a Configuración** (Button - outline, icono `arrow_back`) — cableado `ON_CLICK → BACK`; **Ver sesiones activas →** (Button - outline, sin icono, flecha textual en label) — **inerte** (ver «Pendientes»).
  - `Fila de paneles` (gap 16, tarjetas en altura igual FIXED):
    - `Panel · Contraseñas` (radio 24, padding 24, itemSpacing 12, `SPACE_BETWEEN`): título «Contraseñas»; campo **Longitud mínima (8–32)** = `8`; caption caps «REGLAS DE COMPLEJIDAD»; fila inline de **3 checkboxes** (`SGFIDM/Checkboxes`): Mayúscula `unselected/enabled`, Número `selected/enabled`, Símbolo `unselected/enabled`; campos **Contraseña temporal (1–30 días)** = `7 días`, **Enlace de recuperación (1–72 horas)** = `24 horas`; supporting text muted «Mantén al menos una regla de complejidad activa.»
    - `Panel · Bloqueo y sesiones` (misma piel): título «Bloqueo y sesiones»; campos **Intentos fallidos (3–10) / bloqueo (5–60 min)** = `5 intentos / 15 minutos`, **Inactividad (1–24 horas)** = `8 horas`; fila checkbox `selected/enabled` «**Cerrar sesión al cambiar contraseña**»; fila checkbox **disabled** «Sesión única por empleado · Próximamente» (texto muted); campo **Invitación de empleado (1–30 días)** = `7 días`; fila checkbox **disabled** «Autenticación de dos factores · Próximamente» (texto muted).
  - `Aviso · Cambios en credenciales`: `SGFIDM/Contextual — Aviso` `Semantics=info, Header=caps`, Header label «AVISO», Body «Los cambios aplican a nuevas credenciales e inicios de sesión; no afectan retroactivamente a sesiones ni contraseñas existentes.» (clon del aviso del sibling; sin trailing action).
  - `Acciones` (izquierda, spacing 10): **Cancelar** (outline) + **Guardar cambios** (round dark) — ambos cableados `NAVIGATE → Configuración` (`790:21743`, heredado del clon); **Restablecer valores por defecto** (outline) — **inerte** (ver «Pendientes»).
- `Placeholder` `PENDING — Configuración de seguridad` `964:39033` **eliminado**; `Abrir · Seguridad` re-apuntado a `NAVIGATE → 978:40077`.
- Persona Solo aplicada sobre el clon (el sibling `964:39022` conservaba el default del máster «Ana López · EMP-003»).

**Errores resueltos:** el clon estructural conservó `Contenido`/wiring; los `Campo` clonados heredaban el triple de su altura (se fijó `FIXED 56`) y los paneles se igualaron (`FIXED`, `primaryAxisSizingMode/counterAxisSizingMode=FIXED`); `STRETCH` no es valor válido de `counterAxisAlignItems` (usar `MIN/MAX/CENTER/BASELINE` y `layoutSizingVertical=FILL` / alturas FIXED para igualar).

**Pendientes (requieren decisión del usuario):**
1. **«Ver sesiones activas →»** sin destino en el catálogo de pendientes: ¿creo un nuevo placeholder `PENDING — Sesiones activas` o lo dejo inerte? (actualmente inerte)
2. **«Restablecer valores por defecto»** sin destino: ¿action de reinicio en caliente (misma vista), o dejo inerte? (actualmente inerte)
3. Boceto de referencia `CONF-04 — Seguridad` (`973:62790`) permanece en `PWA/Prototype` como material de consulta — ¿lo elimino o lo muevo?
4. Los checkboxes de complejidad son instancias del set `SGFIDM/Checkboxes` (46×46, sin label embebido); si se quiere un set con etiquetas orgánicas, es trabajo aparte.

**Placeholders restantes:** **14**. §4 actualizada.

## 21. Vista `ADM - Solo / Métodos de pago` (`983:40251`, sesión 19 nov 2026)

**Solicitud:** reconstruir el boceto `CONF-03 — Métodos de Pago` (nodo de referencia del usuario, `973:62628` en `PWA/Prototype`, perfil SOLO PROPIETARIO) con DS + pautas INKO. Destino diseñado desde `ADM - Solo / Configuración` → fila «Métodos de pago» → botón «Abrir →».

**Construcción (clon estructural de `978:40077`, familia Configuración):**
- Root `1440×1024` HORIZONTAL, FONDO `background`; **Sidebar Solo** idéntico a §20 (AM · Ana Martínez · Propietaria).
- `Contenido` VERTICAL: `Encabezado` con «Métodos de Pago» (SemiBold 36) + sub «Catálogo global del POS. Personaliza su disponibilidad por sucursal y catálogo.»; derecha en `Grupo acciones`: **Volver a Configuración** (outline, icono `arrow_back`, cableado `ON_CLICK → BACK`, heredado) + **Nuevo método** (Button dark round, label «Nuevo método») — **inerte** (ver «Pendientes»).
- `Table · Métodos de pago` (instancia `SGFIDM/Table` 6 cols, clon de la vista Productos `786:23130`): header CAPS («MÉTODO / CÓDIGO», «TIPO», «MONTO», «REFERENCIA», «ESTADO», «ACCIONES»); 4 filas con datos del boceto (MP-001..004); leading rich (Title = nombre, Sub = código); zebra restaurada por instancia (`false/true/false/true`, fills overlay `#1C1C1C @ 4.5%`); **ESTADO** como `StatusBadge` success «Activo» (MP-004: neutral «Archivado») vía instancias internas del Badge 5 (Semantics 470:18773 / 470:18761); **ACCIONES** como texto plano (`Value 6`) tal cual el boceto: «Editar · Archivo bloqueado» (MP-001), «Editar · Archivar» (MP-002, MP-003), «Editar · Reactivar» (MP-004). Filas 5–6 ocultas.
- `Aviso · Efectivo no se puede archivar`: `SGFIDM/Contextual — Aviso` info/caps; Body «Efectivo no se puede archivar. Los métodos archivados se conservan en las ventas históricas y dejan de aparecer en el POS.»
- `Acciones` (izquierda, spacing 10): **Editar** · **Archivar** · **Reactivar** · **Por sucursal →** (4 outline buttons HUG) — todas **inertes** (ver «Pendientes»).
- `Placeholder` `PENDING — Métodos de pago` `964:39044` **eliminado**; `Abrir · Métodos de pago` re-apuntado a `NAVIGATE → 983:40251`.
- Persona Solo aplicada (el clon heredaba la override del sibling `978:40077`).

**Desviaciones documentadas del boceto:**
- La columna **Orden ↑↓** no se implementa: el set `SGFIDM/Table` soporta máximo 6 columnas (ya completo) y no existe patrón local de reordenar-en-tabla en el DS. Pendiente decisión: ampliar el set Table a 7 cols o tratar el reordenamiento como patrón separado.
- Estado como badge (pill) + zebra respetan DS; el boceto las renderizaba como texto simple.
- «Personaliza su disponibilidad por sucursal» y el botón **Por sucursal →** existen pero en modo Solo no hay sucursales — conservados por fidelidad al boceto, marcados aquí como decisión pendiente de producto.

**Errores resueltos:** el clon de Table arrastraba override de fills de zebra (`195:647`, negro 100%) en filas 2/4 — restaurados a overlay 4.5% igual que Productos; los `mainComponent` sueltos renombraron las instancias a «SGFIDM/Table Row» (hijos re-indexados y renombrados por posición); los pills internos `StatusBadge` mantienen su propio `Label`/`Semantics` independientes del nivel Row → se fijaron ambos (row-level + instancia interna).

**Pendientes (requieren decisión del usuario):**
1. **Nuevo método** sin destino en el catálogo de pendientes — ¿creo `PENDING — Nuevo método de pago` o dejo inerte? (actualmente inerte)
2. Botones **Editar / Archivar / Reactivar / Por sucursal →** sin destino — ¿inertes, o crear pendientes `PENDING — Editor de método de pago`? (actualmente inertes)
3. Igual que §20: el destino **Sesiones activas** para «Ver sesiones activas →» sigue pendiente de decisión.

**Placeholders restantes:** **13**. §4 actualizada.

## 22. Vista `ADM - Solo / Mi perfil` (`991:23955`, sesión 19 nov 2026)

**Solicitud:** construir el nuevo frame de «Mi perfil» (boceto `AUTH-06 — Mi perfil (Propietario) · v2.3`, referencia `988:24997` en `PWA/Prototype`, perfil SOLO PROPIETARIO), adaptado a Solo y a las pautas INKO. Destino diseñado desde `ADM - Solo / Configuración` → fila «Mi perfil» → botón «Abrir →».

**Construcción (clon estructural de `983:40251`, familia Configuración):**
- Root `1440×1024` HORIZONTAL; **Sidebar Solo** idéntico a §20/§21 (focus Configuración; AM · Ana Martínez · Propietaria).
- `Contenido` VERTICAL: `Encabezado` con «Mi perfil» + sub «Tu cuenta personal en modo Solo.»; a la derecha solo «Volver a Configuración» (outline+icono `arrow_back`, heredado con cableado `ON_CLICK → BACK`). **Sin CTA en el encabezado** (igual que el boceto).
- `Fila de columnas` (gap 16) con dos columnas VERTICAL FILL·HUG:
  - **Columna izquierda**:
    - `Tarjeta · Datos del Propietario` (SOLO LECTURA): título «Cuenta del Propietario», supporting «El negocio se configura en Configuración → Negocio.»; 4 pares label/valor CAPS→Regular: NOMBRE COMPLETO «Ana Martínez», CORREO DE ACCESO «ana@minegocio.com», NEGOCIO «Mi negocio · Independiente», MONEDA «MXN · Fija tras el primer movimiento». (Datos de muestra consistentes con la persona Solo; el boceto usa datos ILUSTRATIVOS de otra empresa «Lucía Fernández Andrade / Ferretería El Faro».)
    - `Tarjeta · PIN (AUTH-15)`: SEGURIDAD; título «PIN de acceso rápido»; supporting muted; chip `StatusBadge` **success con icono `check_circle`** «PIN configurado»; botones **Cambiar PIN** (dark round) y **Eliminar PIN** (outline); supporting muted final «5 intentos máximos…».
    - `Tarjeta · Accesibilidad y tour`: PREFERENCIAS; título «Accesibilidad y ayuda»; fila «Reducir movimiento (prefers-reduced-motion)» + chip `StatusBadge` neutral «Desactivado»; fila «Tour de bienvenida» + outline pequeño «Reiniciar tour».
  - **Columna derecha**:
    - `Tarjeta · Sesión actual`: SESIÓN; título «Sesión actual»; DISPOSITIVO «Terminal POS · Caja 1 (registrada)» / IP · ÚLTIMA ACTIVIDAD «192.168.1.24 · hoy 09:41» / INICIO DE SESIÓN «Hoy 08:02 · esta terminal»; botón dark round «Cerrar sesión».
    - `Tarjeta · Alcance del perfil`: ALCANCE · B8 / G12; título «Qué vive aquí y qué no»; dos notas (historial de accesos → EMP-05; el Propietario no puede bloquearse a sí mismo).
    - `Tarjeta · PIN para empleados (referencia)`: REFERENCIA; título «PIN para empleados (AUTH-15)»; dos notas (variant Empleado / restablecer en EMP-05; «Recordar dispositivo» no disponible en empleados).
- `Placeholder` `PENDING — Mi perfil` `964:39066` **eliminado**; `Abrir · Mi perfil` re-apuntado a `NAVIGATE → 991:23955`.
- Notas de boceto que **no** prototipé (anotación de documento, no UI): eyebrow «PANTALLA AUTH-06…», «Experiencia A · …» y chip «AÑADIDO v2.3».
- Sidebar: el boceto muestra foco Productos; la vista canónica va con foco Configuración (ruta real desde ADM - Solo / Configuración).

**Errores resueltos:** los textos largos (`Nota`/`Supporting text`) se salían del borde derecho por `WIDTH_AND_HEIGHT` sin FILL → `textAutoResize=HEIGHT` + `layoutSizingHorizontal=FILL`; el icono del chip success por defecto (459:15645, triángulo) se cambió a `check_circle` local (`390:15729`) vía prop `Icon#470:6` de la instancia StatusBadge; `get_name` del bridge planteó limpieza de backups `__tmp_*` vía `findAll` protegido.

**Pendientes (requieren decisión del usuario):**
1. **Cerrar sesión** — ¿wired hacia `ADM - Solo / Inicio de sesión` (si existe vista de login Solo) o dejo inerte? (actualmente inerte)
2. **Cambiar PIN / Eliminar PIN / Reiniciar tour** — sin destino en el catálogo; ¿creo `PENDING — Cambiar PIN` + `PENDING — Eliminar PIN`? (actualmente inertes)
3. **Datos de muestra** «ana@minegocio.com · Mi negocio · Independiente» — consistentes con persona Solo; si la fuente de verdad es otra (p. ej. spec de la cuenta real), dime y ajusto.

**Placeholders restantes:** **12**. §4 actualizada.

## 23. Overlay `ADM - Solo / Aplicar descuento` (`994:40533`, sesión 19 nov 2026)

**Solicitud:** generar el modal de descuento basado en el boceto `Variante · POS-01 — Modal de descuento` (referencia `988:25222`), existente sobre la vista `ADM - Solo / Terminal de venta` (`786:24107`).

**Construcción (overlay sobre el clon del POS, patrón «Salir del POS» `790:21827` → `994:40533`):**
- Root `1440×1024` `layoutMode=NONE`; clon `Fondo` del terminal POS como fondo; `Capa de atenuación` (scrim 195:640, variable local); `Modal · POS-05 Aplicar descuento` (surface radius 12 · padding 24/24/20/20 · itemSpacing 16 · **810×364** a `x=315 y=318`):
  - `Encabezado`: «Aplicar descuento» (SemiBold 24, `text-primary`) + `Botón · Cerrar` (×28, `text-primary`) — cableado `ON_CLICK → BACK`.
  - `Contexto` (muted): «3 productos · 7 unidades · Subtotal $860.00».
  - Separador (outline-variant `195:638`).
  - Caption caps «TIPO DE DESCUENTO»; `Segmented · Tipo de descuento` (`SGFIDM/Segmented button`, 2 segmentos Density=0) con etiquetas **Porcentaje** (seleccionado) / **Monto fijo**.
  - `Campo · Descuento` (`SGFIDM/Text Field`, outlined · enabled): Label «Descuento global · Porcentaje», Input «10 %», supporting text visible «0–100% · monto ≤ subtotal».
  - `Detalle descuento` (muted 12): «−$86.00 aplicados · Total $774.00».
  - `Pie del modal` (`SPACE_BETWEEN`): izquierda `Detalle descuento` (FILL HUG); derecha `Grupo · acciones` (3 instancias **Button · size=small round**): **Quitar descuento** (outline) y **Cancelar** (outline) — cableados `ON_CLICK → BACK`; **Aplicar** (elevated dark) — cableado `ON_CLICK → NAVIGATE` a `Terminal de venta` (`786:24107`).
- `Placeholder` `PENDING — Aplicar descuento` `790:21791` **eliminado**; `Botón · Aplicar descuento` del terminal maestro re-apuntado `NAVIGATE → 994:40533`. Los clones del terminal dentro de los backdrop de otros overlays (`Procesar pago`, `Venta registrada`, `Salir del POS` y este propio overlay) tenían reacciones residuales y se vaciaron (el scrim cubre el fondo; click-through imposible).
- Tamaño 810 vs 720 del modal de Salir: las instancias del set local `Button - outline/elevated` tienen ancho **FIXED 245** en cualquiera de sus tamaños (xsmall/small/medium), por lo que 3×245+2×10=755 > 672 interno de un modal 720 — se ensanchó el modal a 810 en lugar de alterar componentes locales (regla de oro de la biblioteca: no tocar sets por una vista).

**Desviación del boceto:** el mini-demo del boceto es un widget-anotoシón de 452×260; la vista real lo eleva a modal canónico radius-12 pantalla-scrim. Mismas micro-interacciones: Porcentaje ↔ Monto fijo (segmented), 10 % con preview de monto → supporting text de validación, y acciones Aplicar / Quitar / Cancelar / Cerrar.

**Verificación:** screenshot final — modal centrado, campo 672×→762×56 correcto, sin recortes, backdrop atenuado consistente con «Salir del POS».

**Placeholders restantes:** **11**. §4 actualizada.

## 24. Overlays `ADM - Solo / Impresora térmica` (`999:41760`) y `ADM - Solo / Generar PDF de comprobante` (`999:41860`, sesión 20 nov 2026)

**Solicitud:** promover las dos vistas pendientes de impresión/exportación del POS:
- `Impresora térmica` (`999:41760`), destino desde `ADM - Solo / Venta registrada` → «Imprimir comprobante» y desde `ADM - Solo / Comprobante de venta` → «Imprimir».
- `Generar PDF de comprobante` (`999:41860`), destino desde `ADM - Solo / Comprobante de venta` → «Descargar PDF».

Ambas son **overlays sobre el POS** (mismo clon `Fondo` + `Capa de atenuación` + modal, patrón «Aplicar descuento»/«Salir del POS»). Boceto de referencia: anotación del boceto `190:18995-84` (§13.5 «Interfaz de impresión térmica: pendiente de especificación») + comportamiento del mini-modal POS-04 («Modal bloqueado brevemente; indicadores de progreso indeterminado. Al terminar, se cierra») y las notas de PDF («F-01 · Exportación PDF — fuera del MVP»; «Ambigüedad 7.4 — CAJ-06 menciona descarga PDF»).

**Construcción:**

**`Modal · POS-06 Impresora térmica` (720×261 a x=360 y=382):**
- Encabezado «Imprimiendo comprobante…»; contexto «VTA-1042 · 09:41 · $774.00 · Mi negocio».
- `SGFIDM/Linear progress – indeterminate` (flat 8dp).
- Nota muted «El carrito no admite cambios hasta que termine la impresión.»
- Aviso muted «Sin respuesta en 10 segundos: revisa el papel y el encendido de la impresora (CAJA 1 · CAJ-002).»
- Pie derecha: **Cancelar** (outline small) → `BACK`.

**`Modal · POS-08 Generar PDF de comprobante` (720×279 a x=360 y=373):**
- Encabezado «Generando PDF de comprobante…»; contexto «VTA-1042 · Venta del 09:41 · $774.00 · Mi negocio».
- `SGFIDM/Circular progress – indeterminate` (flat 8dp, Step=1), centrado.
- Nota muted «El PDF quedará disponible en el historial del comprobante. El enlace caduca después de 5 minutos.»
- Pie derecha: **Cancelar** (outline small) → `BACK`.

**Cableado entrante:** `Venta registrada → Imprimir comprobante` `NAVIGATE → 999:41760`; `Comprobante de venta → Imprimir` `NAVIGATE → 999:41760`; `Comprobante de venta → Descargar PDF` `NAVIGATE → 999:41860`. `Placeholders` `790:21803` y `790:21815` **eliminados**. No quedaron referencias stale (`stale refs=0`).

**Decisión abierta (spec §13.5):** la interfaz definitiva de impresión térmica y la exportación PDF **no estaban especificadas en el boceto**. Se prototipó el bloqueo breve con progreso indeterminado (patrón documentado en el spec, sin inventar flujo); la misma lógica de «Imprimir»/«Descargar PDF» puede resolverse después con una state-machine si el usuario define tiempos reales o un toast de confirmación. No hay `pending`-only view aquí: ambos son el contenido honesto según la spec.

**Placeholders restantes:** **9**. §4 actualizada.

## 25. Vista + drawer `ADM - Solo / Nueva categoría financiera` (`1000:24377`, sesión 20 nov 2026)

**Solicitud:** generar la vista basada en el boceto pendiente. El destino diseñado en `ADM - Solo / Categorías financieras` → «Botón · Nueva categoría» (`NAVIGATE`). No existía boceto explícito; se usó como modelo el patrón canónico `ADM - Solo / Registrar categoría` (`786:23816`, overlay con `Drawer`), adaptado a financiero.

**Construcción (vista + scrim + drawer):**
- Root `1440×1024` HORIZONTAL = clone de la lista financiera (`786:25656`) + `Capa de atenuación` (rim. 195:640) + `Drawer · FIN-06 Nueva categoría financiera` (685×1024, surface, x=755):
  - Título «Nueva categoría financiera» (SegmBold 28 aprox, clonado) + sub «Clasifica tus movimientos por tipo de gasto o de ingreso.»
  - `Caption · Tipo` caps muted «TIPO DE CATEGORÍA» + `SGFIDM/Segmented button` `Segments=2, Density=0` con etiquetas **Gasto** (seleccionado) / **Ingreso**.
  - `Campo · Código de categoría financiera` (Outlined · disabled): valor «CATF-006» (siguiente del canónico CATF-001..005 de la lista).
  - Soporte muted «El código es inmutable y nunca se reutiliza.»
  - `Campo · Nombre` (Outlined · enabled, placeholder «Nombre de la categoría financiera», supporting «Obligatorio · máximo 60 caracteres · único entre tipos de categoría»).
  - `Campo · Descripción` (Textarea outline + contador `0 / 200`).
  - `Fila · Estado de categoría`: `StatusBadge` info «Activa».
  - Acciones drawer: **Guardar categoría financiera** (round dark) → `NAVIGATE` a `Categorías financieras` (`786:25656`); **Cancelar** (outline) → `BACK`.
- `PENDING — Nueva categoría financiera` `790:21863` **eliminado**; `Botón · Nueva categoría` re-apuntado `NAVIGATE → 1000:24377`. El botón clonado dentro del backdrop propio fue vaciado (self-reference).
- Sidebar con foco **Finanzas** (ruta padre) + Solo (AM · Ana Martínez · Propietaria).
- Backstage Fin: el drawer se ubicó en x=755 (misma posición que el drawer de producto) y el frame queda en la columna fin; sin solapes con vistas existentes.

**Pendientes menores (documentadas, no bloqueantes):**
- El mini-flujo de guardado es instantáneo (NAVIGATE); no existe state-machine de éxito/error para categorías. El patrón es idéntico al drawer de producto `Registrar categoría`.

**Placeholders restantes:** **8**. §4 actualizada.

## 26. Vista `ADM - Solo / Historial de cierres` (`1003:41359`, sesión 20 nov 2026)

**Solicitud:** generar la vista basada en el boceto pendiente. Destino diseñado desde `ADM - Solo / Caja` → «Historial» (Encabezado) y → «Ver historial completo →» (Panel · Últimos cierres).

**Construcción:** clon estructural del sibling `978:40077` (Configuración de seguridad) + primitives del entorno Caja:
- Sidebar: swap del `mainComponent` a la variante `Role=Administrador, State=Expanded, Focus=Caja` (`700:386`) + override **Solo**: instancias `Nav · Sucursales` y `Nav · Empleados` con `visible=false` (el máster Focus=Caja las expone, a diferencia de Focus Configuración).
- `Contenido`: `Encabezado` con «Historial de cierres» (SegmBold 36) + sub «Sesiones de caja cerradas y su resultado.» + derecha: **Volver a Caja** (outline, `arrow_back`, cableado `ON_CLICK → BACK`) + **Exportar reporte** (round dark) → `NAVIGATE` a `ADM - Solo / Exportar reporte` (`786:27485`).
- `Filtros`: caps muted «RESULTADO» + `SGFIDM/Segmented button` `Segments=4, Density=-1` (**Todos / Cuadradas / Sobrantes / Faltantes**).
- `Tabla · Historial de cierres`: clon de la tabla de `Caja` (`Tabla · Últimos cierres`): cabecera CAPS («SESIÓN · FECHA Y HORA CIERRE · ESPERADO · CONTADO · RESULTADO · DIFERENCIA»), 5 filas visibles (restaurada zebra 4.5 %, badges semánticas consistentes: Cuadrada=success · Sobrante=info · Faltante=warning vía instancias `SGFIDM/StatusBadge` internas — no por la prop de fila), trailing `⋯` cableado a `ADM - Solo / Detalle de cierre de caja` (`1010:26208`, §28).
- `Pagination · Historial` clonada (`SGFIDM/Pagination`): resumen «142 cierres · 1–6 de 128 · 5 por página».
- `Placeholder` `PENDING — Historial de cierres` `790:21839` **eliminado**; inbound re-apuntados a `NAVIGATE → 1003:41359` (2 referencias).

**Errores resueltos:** la variante Focus=Caja del sidebar expone EMPRESA/ADMINISTRACIÓN (Sucursales+Empleados) — ocultas por instancia; el clone Table heredó overrides zebra inconsistentes; los pills internos se re-etiquetaron/semantics vía instancia interna (los props del nivel Row no reflejan label en Rich).

**Pendientes (documentadas):**
- Filas de la tabla inactivas como acción primaria, pero sus trailing `⋯` llevan a `ADM - Solo / Detalle de cierre de caja` (`1010:26208`, §28) — destinos confirmados; sin state-machine de foco de fila aún.
- **Exportar reporte** apunta a la vista existente `Exportar reporte` (`786:27485`); se reutiliza su ruta de exportación.
- Sin state-machine de filtro (Segmented inerte visual); cuando se construyan más de 6 cierres visibles se puede refinar (selección por segmento + `CHANGE_TO`).

**Placeholders restantes:** **7**. §4 actualizada.

## 27. Tres vistas promovidas en paralelo (sesión 20 nov 2026)

### 27a. Vista `ADM - Solo / Historial de actividad` (`1006:25558`)

**Solicitud:** destino desde `ADM - Solo / Actividad reciente` → «Ver historial completo» (y la tarjeta del Dashboard → «Ver historial»).

**Construcción (hermano del §26):** clon estructural de `ADM - Solo / Historial de cierres`; sidebar `Role=Administrador, State=Expanded, Focus=Inicio` (`365:15821`) + override Solo (ocultos `Nav · Sucursales/Empleados`). Encabezado: «Historial de actividad» + sub «Últimas 12 operaciones del negocio · solo lectura»; derecha: **Volver** (outline, `BACK`). Cuerpo:

- `Fila de chips` filtros tipo actividad: `Todas` (elevated · selected) + `Ventas` · `Gastos` · `Inventario` · `Caja` (outlined · enabled) — clones de `SGFIDM/Filter chip`.
- `Tabla · Historial de actividad` (nueva instancia `SGFIDM/Table Columns=4`): header CAPS «OPERACIÓN · TIPO · FECHA Y HORA · IMPORTE»; 6 filas visibles con los 6 eventos reales del panel (VENTA $340 · GASTO −$120 · INVENTARIO — · CAJA $500 · VENTA $180 · CAJA $0), leading rich (Title=operación, Sub=responsable · artículos), zebra corregida (fills overlay 4.5 %).
- `Pagination · Historial de actividad` (`SGFIDM/Pagination`): resumen «134 eventos · 1–6 de 34 · 5 por página».
- Footer acción rows eliminado (no aplica a este dominio).

**Cableado:** inbound (2) re-apuntados `NAVIGATE → 1006:25558`; `PENDING — Historial de actividad` `795:21808` eliminado.

### 27b. Overlay `ADM - Solo / Reembolso confirmado` (`1006:27067`)

**Solicitud:** destino desde POS Reembolso → «Confirmar reembolso» (Modal POS-10) y desde Drawer Registrar devolución → «Continuar al reembolso».

**Construcción:** clon de `ADM - Solo / Reembolso` → `Fondo` (backdrop del flujo) + `Capa de atenuación` + `Modal · POS-11 Reembolso confirmado` (600×433, estructura del modal POS-03 «Venta registrada» clonada íntegramente):

- Indicador success (icon `check_circle` en círculo success-container).
- Título «Reembolso confirmado»; contexto/resumen FOLIO **DEV-1042** · MONTO **$450.00** · MÉTODO **Efectivo**; supporting text «Reembolso en efectivo · 2 productos · saldo repuesto en inventario»; `Cierre automático en 5 s` (copiado del POS-03).
- Acciones (wiring heredado del POS-03, verificado): **Imprimir comprobante** → `999:41760` (overlay Impresora térmica); **Ver comprobante** → `OVERLAY → 786:24471` (Comprobante de venta); **Nueva venta** re-etiquetada **Volver al POS** → `786:24107`.
- `PENDING — Reembolso confirmado` `790:21875` eliminado; inbound (2) re-apuntados; backdrop propio interno quedó inerte (scrim).

### 27c. Modal `ADM - Solo / Exportar historial de movimientos` (`1007:26387`)

**Solicitud:** destino desde `ADM - Solo / Historial de movimientos` → «Exportar».

**Construcción:** patrón de modal clonado de `ADM - Solo / Exportar reporte` (`786:27485`): Fondo sustituido por clon del maestro `Historial de movimientos` (`786:24045`), scrim idéntico, modal **`Modal · FIN-EX Exportar historial de movimientos`** (radius 12):

- `Encabezado`: eyebrow «FIN-EX · MODAL DE EXPORTACIÓN · MOVIMIENTOS», título «Exportar: Historial de movimientos», supporting «La exportación respeta el periodo visible en el historial de movimientos.»
- `RESUMEN DEL REPORTE`: REPORTE «Movimientos financieros» · PERIODO «Todo el historial» · FILTROS «Ingresos y gastos (todos)» · FILAS ESTIMADAS «134».
- `FORMATO` (soft radio, XLSX predeterminado) / `SEPARADOR CSV` (coma · predeterminado) / `OPCIONES` (Encabezado contextual siempre activo · Filas de totales) / `INCLUIR DETALLE` (Ambos · predeterminado) / `Aviso · Límite de filas` (sin cambios).
- `Acciones`: **Cancelar** → `BACK`; **Exportar** (round dark) → `NAVIGATE → 786:24045`. Pie: «Exportado localmente · El archivo no se sube a los servidores de INKO.»
- `PENDING — Exportar historial de movimientos` `790:21887` eliminado; inbound (1) re-apuntado; backdrop propio inerte.

**Placeholders restantes:** **3**. §4 actualizada.

## 28. Vista `ADM - Solo / Detalle de cierre de caja` (`1010:26208`, sesión 20 nov 2026)

**Solicitud:** generar la vista de detalle de un cierre de caja. Destinos diseñados desde la tabla de «Últimos cierres» de Caja (`⋯` fila) y desde la tabla de Historial de cierres (`⋯` fila) — **10 inbound** re-apuntados `NAVIGATE → 1010:26208`.

**Construcción:** clon base estructural de sibling `ADM - Solo / Historial de actividad` (`1006:25558`) + swap sidebar `Focus=Caja` (`700:386`) + override Solo (Sucursales/Empleados ocultos). Encabezado: «Detalle de cierre · CAJ-001» + sub «Sesión del 16/11 · 08:00 – 20:30 · Ana Martínez»; derecha: **Volver** (outline, `BACK`).

Cuerpo:
- `Panel · Resumen del cierre` (surface 637 radius 24): caption muted «SESIÓN CAJ-001 · CUADRADA» + `StatusBadge` success «Cuadrada»; hero row «$6,200.00» (SemiBold 48, `text-primary`) + supporting muted «Efectivo contado · esperado $6,200 · diferencia $0.00»; divisor; filas `SPACE_BETWEEN` con aritmética coherente (Fondo inicial $1,800 / Ventas $4,400 = Efectivo $2,600 + Tarjeta $1,200 + Transferencia $600 / Entradas·salidas $0 / Devoluciones $0).
- `Panel · Notas del turno`: caption + nota «Café molido agotado a las 10:12 — reabastecimiento registrado. Sin observaciones en arqueo.»
- `Acciones`: **Imprimir cierre** (`Button elevated small round`, dark) → `NAVIGATE` a `ADM - Solo / Impresora térmica` (`999:41760`).

**Lecciones del build:** los frames creados con `createFrame` nacen FIXED 100×100 — las filas KV heredaron 100 px de altura hasta que se forzó `layoutSizingVertical='HUG'` (auto repack); y `layoutSizingHorizontal` resultó en HUG (no FILL) al crearse — SPACE_BETWEEN no intervenía hasta fijar horizontal a FILL. Verificado sin saltos ni solapes.

## 29. Cuatro vistas de Auditoría (sesión 20 nov 2026)

**Solicitud:** reconstruir las 4 pantallas del boceto `PANTALLA CONF-05 · SOLO PROPIETARIO` (Historial) + `CONF-06 · Auditoría — Detalle` + sus 2 variantes: `Variante · CONF-06 — Operación fallida` (placeholder destino: `Entradas fallidas`) y `Variante · CONF-05 — Fila expandida`.

**Construcción (familia de Auditoría):**

**`ADM - Solo / Auditoría` (`1014:26302`)** — clon estructural de sibling `Historial de cierres` (`1005:47978`): sidebar `Focus=Configuración` + override Solo; Encabezado «Auditoría — Historial» + sub «128 operaciones en el periodo · 3 fallidas · Acceso: audit.view»; derecha: **Volver a Configuración** (outline, `BACK`) + **Exportar → REP-07** (round dark) → `NAVIGATE` a `ADM - Solo / Exportar reporte` (`786:27485`). Cuerpo:
- `Panel · Filtros de auditoría` (radio 24): 2 filas ×4 campos `SGFIDM/Text Field` enabled (Fecha `04/11/2026 – 10/11/2026`, Usuario, Módulo, Operación, Sucursal, Resultado, Entidad).
- `Tabla · Historial de auditoría` (`SGFIDM/Table Columns=5`, columnas `OPERACIÓN (rica) | USUARIO/ROL | FECHA Y HORA | SUCURSAL | RESULTADO`): 3 filas visibles, leading rich, zebra, `StatusBadge` semántica exitosa/Fallida (error red) con instancias internas.
- `Fila · acciones detalle`: [**Ver detalle →** → NAVIGATE a detalle][**Ver fallo →** → NAVIGATE a operación fallida][**Expandir resumen** → NAVIGATE a fila expandida][caption «1–50 de 128 · 50 por página»].
- `Aviso · Registro inmutable` (info): «Registro inmutable · Solo operaciones sensibles del negocio actual · Conservación: 12 meses.»

**`ADM - Solo / Auditoría - detalle` (`1015:64817`)** — overlay derecho 620 px sobre el Historial (clonado como backdrop) + scrim canónico (`195:640`): drawer «Auditoría — Detalle» con:
- Caption «CONF-06 · SOLO LECTURA», título «Auditoría — Detalle», sub «AUD-128 · Exitosa · 10/11/2026 16:42:09».
- `Tabla · Campos` (2 col: Campo | Valor): Usuario/rol · Módulo/operación · Entidad · Sucursal · IP (valores dispersos con SPACE_BETWEEN, headers CAPS muted, dividers 638).
- Body text «Se actualizó el precio de venta de PROD-018 · Café.»
- `Tabla · Campos (antes / después)` (3 col **Campo/Anterior/Nuevo**): Precio de venta $45.00 → $48.00.
- Aviso info · «Información inmutable. No se puede editar ni eliminar.»
- Acciones: **Ir a la entidad →** (round dark) → `NAVIGATE` a `ADM - Solo / Detalle de producto - Existencias` (`786:23300`) — entidad PROD-018; **Cerrar** (outline, round small) → `BACK`.

**`ADM - Solo / Auditoría - operación fallida` (`1017:27456`)** — clon del detalle con variaciones de contenido:
- Subdetalle: «AUD-127 · Fallida · 10/11/2026 16:38:20».
- Caption muted «MOTIVO DEL FALLO» + body «Credenciales inválidas. EMP-007 · Luis Ruiz · sucursal CAJ-002.»
- Tabla «antes/después» conservada ($45.00 → $48.00) según boceto.
- **Ir a la entidad →** quedó **inerte**: la entidad del fallo es un usuario INKO sin vista navegable en Solo; documentado sin destino inventado.
- Cerrar → `BACK` (heredado vivo).

**`ADM - Solo / Auditoría - fila expandida` (`1017:65404`)** — clon del Historial + tira banner blanca («AUD-128 · Precio de PROD-018 · Café: $45.00 → $48.00 · Ver detalle completo en Auditoría — Detalle») cableada `NAVIGATE → ADM - Solo / Auditoría - detalle`.

**Cableado:** Configuración vista → fila Auditoría «Abrir →» re-apuntado `NAVIGATE → 1014:26302`; `PENDING — Auditoría` `964:39077` eliminado. Historial inbound wired (3 botones + banner).

**Lecciones del build:** el overlay construido desde Historial requirió restablecer posiciones explícitas en coordenadas absolutas (root `layoutMode=NONE`) — los clones de línea de base no se auto-acomodan al ancho del sidebar; los frames creados con `createFrame` vuelven a necesitar `resize` explícito pese al `layoutSizing*` declarado; los ids alojados por clones corren trasmuta entre llamadas (`96x…` ids solo indicativos), por lo que se buscan por nombre de nodo dentro de la página para estabilizar referencias entre scripts. Los 3 botones anclas (`Ver detalle → / Ver fallo → / Expandir resumen`) y el banner de la variante expandida quedaron cableados `NAVIGATE` con transición disolve a las vistas destino.

**Placeholders restantes:** **2**. §4 actualizada.
