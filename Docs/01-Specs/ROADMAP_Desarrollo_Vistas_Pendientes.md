# Roadmap de desarrollo — vistas y flujos pendientes (SGFIDM PWA)

Fecha: 2026-11-28 · Alcance: modo **Solo** primero; modos *Con empleados* y
*Con sucursales* al final. Fuente de IDs: `Inventario_Vistas_Figma_vs_Specs_v2.3.md`
y `SGFIDM_PATRONES_ADM.md`.

---

## 1. Estado verificado

Se recorrieron en navegador **27 rutas** con sesión mock: todas cargaron su
encabezado esperado y ninguna redirigió por error. La ruta inexistente
`/ruta-inexistente` cae al wildcard `/auth/login`, según el diseño.

| Módulo | Rutas verificadas |
|---|---|
| Auth | `/auth/login`, `/auth/register`, `/auth/recover-account`, `/auth/employee/*`, `/auth/caja-pendiente`, `/auth/terminal-bloqueada`, `/auth/sesion-revocada` |
| Inicio | `/inicio/configurar`, `/inicio/primeros-pasos`, `/dashboard`, `/dashboard/configuracion`, `/dashboard/configuracion/mi-perfil`, `/dashboard/select-branch` |
| Productos | `/productos`, `/productos/registrar`, `/productos/categorias`, `/productos/:codigo` |
| Inventario | `/inventario`, `/inventario/alertas`, `/inventario/movimientos`, `/inventario/movimientos/registrar`, `/inventario/:codigo` |
| Finanzas | `/finanzas`, `/finanzas/gastos/registrar` |
| Reportes | `/reportes`, `/reportes/ventas`, `/reportes/inventario`, `/reportes/caja`, `/reportes/finanzas`, `/reportes/exportaciones` |
| Caja / POS | `/caja`, `/caja/abrir`, `/caja/cerrar`, `/pos` |

**Enlaces comprobados con clic real**: tarjetas REP-02..05 → `/reportes/*`;
historial → `/reportes/exportaciones`; *Mi perfil* y *Categorías de productos*
desde Configuración; *Ver todas* desde dashboard; *Gestionar categorías* desde
`registrar-producto`; los 8 ítems del sidebar; *Ver en Inventario* desde la
pestaña *Existencias* de detalle de producto. Todos navegan al destino correcto.

**Comentarios ToDo desactualizados corregidos**: `reportes`, `detalle-producto`,
`inventario`, `registrar-movimiento` y la meta de `AUTH-06` en Configuración.
Ya no se anuncia como pendiente lo que está implementado.

---

## 2. Inventario de pendientes

Leyenda: **Vista** = requiere pantalla y ruta nueva; **Acción** = se resuelve
con un diálogo/servicio sobre una vista existente; **Dato** = depende del backend.

| ID | Nombre | Tipo | Ruta propuesta | Estado |
|---|---|---|---|---|
| PROD-04 | Editar producto | Vista | `/productos/:codigo/editar` | ✅ Implementado |
| PROD-05a | Crear categoría | Vista | `/productos/categorias/nueva` | ✅ Implementado (editar sigue pendiente) |
| PROD-06 | Archivar producto | Acción | Diálogo P4 sobre detalle | ✅ Implementado |
| FIN-02 | Ingresos | Vista | `/finanzas/ingresos` | ✅ Implementado |
| FIN-03 | Listado de gastos | Vista | `/finanzas/gastos` | ✅ Implementado |
| FIN-04 | Categorías financieras | Vista | `/finanzas/categorias` | ✅ Implementado |
| FIN-05 | Movimientos financieros | Vista | `/finanzas/movimientos` | ✅ Implementado |
| FIN-06 | Análisis de rentabilidad | Vista | `/finanzas/analisis` | ✅ Implementado (estimado) |
| FIN-07 | Registrar ingreso | Vista | `/finanzas/ingresos/registrar` | ✅ Implementado |
| FIN-09 | Detalle de movimiento | Vista | `/finanzas/movimientos/:codigo` | ✅ Implementado |
| FIN-10 | Anular movimiento | Acción | Diálogo P4 | ✅ Implementado |
| INV-05 | Ajustes de existencias | Vista |`/inventario/movimientos/registrar?tipo=ajuste` | ✅ Reutiliza registrar-movimiento |
| INV-06/07 | Transferencias | Vista | `/inventario/movimientos/registrar?tipo=transferencia` | ✅ Reutiliza registrar-movimiento |
| SUC-01..07 | Sucursales | Vista | `/sucursales`, `/sucursales/:id` | ✅ Implementado sobre mocks |
| INV-09..12 | Existencias por sucursal, etc. | Vista/Dato | Por definir | Requiere backend real |
| POS-05 | Historial de ventas | Vista | `/pos/historial` | ✅ Implementado |
| POS-06 | Detalle de venta | Vista | `/pos/ventas/:folio` | ✅ Implementado |
| POS-07..10 | Cancelación, devoluciones, reembolsos, pendientes | Acción | Diálogos sobre el detalle | ✅ Implementado |
| CAJ-06 | Resumen de cierre | Vista | `/reportes/caja/:codigo` | ✅ Implementado |
| CAJ-08 | Detalle de sesión | Vista | `/caja/sesiones/:codigo` | ✅ Implementado |
| CONF-02 | Negocio | — | `/inicio/configurar` | **Implementado**, enlace verificado |
| CONF-03 | Métodos de pago | Vista | `/dashboard/configuracion/metodos-pago` | ✅ Implementado |
| CONF-04 | Seguridad | Vista | `/dashboard/configuracion/seguridad` | ✅ Implementado |
| CONF-05/07 | Auditoría, sesiones activas | Vista | `/dashboard/configuracion/auditoria`, `/.../sesiones` | ✅ Implementado |
| CONF-09 | Cambiar modo de operación | Acción | Diálogo P4 | Sin implementar (no aplica en Solo) |
| CONF-11 | Comprobantes e impresión | Vista | `/dashboard/configuracion/comprobantes` | ✅ Implementado |
| NOT-01/02/03 | Notificaciones, detalle, preferencias | Vista | `/notificaciones`, `/notificaciones/:id`, `/dashboard/configuracion/notificaciones` | ✅ Implementado |
| EMP-01..12 | Gestión de empleados | Vista | `/empleados`, `/empleados/:codigo` | ✅ Implementado sobre mocks |
| REP-07 | Descarga real de exportación | Dato | Modal existente | ✅ Implementado (CSV / tabla `.xls`) |
| — | Backend API | Dato | `http://localhost:3000/api` | `Backend/` vacío (AGENTS.md) |

---

## 3. Roadmap propuesto

### Fase 0 — Saneamiento ✅ (completada)
- Verificar rutas y enlaces (27 rutas, 11 clics reales).
- Corregir comentarios ToDo obsoletos.
- Cerrar deuda visual/arquitectónica del DS (ver informe anterior).

### Fase 1 — Cerrar ciclos ya abiertos ✅ (completada)
1. **PROD-04 / PROD-05a / PROD-06** ✅: rutas `/productos/:codigo/editar` y
   `/productos/categorias/nueva`; archivado con `sgfidm-dialog` destructivo.
2. **FIN-03** ✅: `/finanzas/gastos` con `sgfidm-p3-tabla-administrativa` y
   paginación; botón a FIN-08.
3. **CAJ-06 / CAJ-08** ✅: `/caja/sesiones/:codigo` y `/reportes/caja/:codigo`,
   enlazados entre sí y desde el listado de reporte de caja.
4. **REP-07** ✅: `descargarExportacion` genera CSV (separador elegido) o tabla
   HTML `.xls` compatible con Excel; se mantiene `registrarExportacion` para REP-06.

Verificación de la fase: 5 rutas nuevas cargadas y 5 clics reales comprobados
en navegador, más el diálogo de archivado. Suite: 103 archivos / 548 tests.

### Fase 2 — Finanzas completa ✅ (completada)
FIN-02 `/finanzas/ingresos`, FIN-04 `/finanzas/categorias`,
FIN-05 `/finanzas/movimientos`, FIN-06 `/finanzas/analisis`,
FIN-07 `/finanzas/ingresos/registrar`, FIN-09 `/finanzas/movimientos/:codigo`
y FIN-10 (anulación con `sgfidm-dialog`). Los botones del organismo FIN-01 ya
navegan a estas vistas. Los cálculos siguen siendo estimados sobre datos mock;
la API real es habilitador para la Fase 6.

Verificación: 6 rutas nuevas cargadas y 7 clics reales comprobados en
navegador, más el diálogo de anulación. Suite: 106 archivos / 554 tests.

### Fase 3 — Inventario operativo ✅ (completada)
`registrar-movimiento` acepta cuatro tipos (`Entrada`, `Salida`, `Ajuste`,
`Transferencia`) y motivos por tipo. Se abre con `?tipo=ajuste|transferencia`
desde el detalle de existencias, desde el botón *Ajustar* del organismo INV-01
y desde *Nuevo movimiento* en el historial. INV-09..12 quedan para modos con
sucursales.

Verificación: 4 clics reales con destino correcto y selección inicial/motivos
correctos para ajuste y transferencia. Suite: 106 archivos / 557 tests.

### Fase 4 — POS post-venta ✅ (completada)
POS-05 `/pos/historial` (P3) y POS-06 `/pos/ventas/:folio`. POS-07..10 se
resuelven como acciones con `sgfidm-dialog` sobre el detalle: cancelar,
devolución, reembolso y marcar pendiente. El botón *Historial* del organismo
POS apunta a la nueva vista. POS-03/04 ya existían como modales.

Verificación: 2 rutas nuevas, 2 clics reales y el diálogo de cancelación con
aviso POS-07. Suite: 108 archivos / 563 tests.

### Fase 5 — Configuración y notificaciones ✅ (completada)
CONF-03/04/05/07/11 y NOT-01/02/03. El hub `configuracion` pasó de 8 a 10 filas
y todas tienen `ruta` real. El icono de notificaciones del sidebar abre el
centro NOT-01. Queda CONF-09 (confirmar cambio de modo) como aviso ToDo porque
el cambio de modo aún no existe en modo Solo.

Verificación: 8 rutas nuevas, 7 clics en el hub y 3 clics en notificaciones
comprobados en navegador. Suite: 112 archivos / 571 tests.

### Fase 6 — Empleados y sucursales ✅ (completada sobre mocks)
EMP-01/02/03/05/06/07/08/09/10/11/12 y SUC-01/02/03/04/05/06/07 implementados
con datos mock, sin cliente API (Backend sigue siendo placeholder):
`/empleados`, `/empleados/registrar`, `/empleados/roles`, `/empleados/:codigo`,
`/sucursales`, `/sucursales/registrar`, `/sucursales/:id`.
El sidebar muestra *Empleados* con modo `empleados` y *Sucursales* con modo
`sucursales`; en modo Solo siguen ocultos.

Verificación: 7 rutas nuevas, 6 clics reales, 2 ítems del sidebar por modo y
el modal EMP-12 comprobados en navegador. Suite: 116 archivos / 581 tests.

### Fase 7 — Correcciones de auditoría ✅ (completada)
Cuatro hallazgos P0/P1 de `auditoria-navegacion-figma-documentacion-2026-11.md`:
1. **Responsive móvil** ✅: sidebar como rail fijo de 80 px que se expande a drawer
   con backdrop; tablas con scroll dentro del panel; cabeceras de PROD-01, INV-01 y
   FIN-01 envueltas. `scrollWidth` del documento = 390 px en dashboard, productos,
   inventario, finanzas, reportes y caja.
2. **Guard de `select-branch`** ✅: `soloModeGuard` redirige a `/dashboard/configuracion`
   en modo Solo; los modos *Con empleados* y *Con sucursales* siguen accediendo.
3. **REP-05 → detalle** ✅: las filas `VTA-*` navegan a POS-06 y el resto a FIN-09.
4. **INV-04 → exportación** ✅: *Exportar* reutiliza REP-07 (CSV local + registro REP-06).

Verificación en navegador: rail 80 → drawer 248 → rail 80, guard en ambos modos,
dos filas de REP-05 con destino correcto y descarga `historial-de-movimientos.csv`.
Suite: 117 archivos / 585 tests. Build de desarrollo ✅.

### Fase 8 — Cierre de hallazgos P1/P2 ✅ (completada)
1. **Identidad mock** ✅: `AuthMockRepository` usa Ana López / EMP-003 en sesión y
   usuario, alineado con la ficha de sidebar y el fallback de `app.ts`.
2. **Inventario Figma vs Specs** ✅: §§1, 3.1, 4–6 actualizados a 71 rutas / 12 módulos
   y 14/14 frames Solo implementados.
3. **Comentarios ToDo y archivo muerto** ✅: comentarios obsoletos de sidebar, FIN-08,
   PROD-01, INV-01, REP-02..06, exportaciones y CONF-01 corregidos; se eliminó el
   `auth.routes.ts` duplicado y no referenciado.
4. **P2 de UI** ✅: tooltips/títulos en el pie del sidebar, etiquetas visibles en los
   select de filtros, atajos POS F2/F4/F9/Esc implementados, alerta de caja coherente
   con el estado de la sesión y meta de *Negocio* dinámica según el modo.
5. **Canon REP-01 y tipografía** ✅: tarjetas de 360 px con CTA al pie y rótulo
   «Lleva a REP-06»; texto de 9/10 px elevado a 11 px en reportes y caja.
6. Se verificó contra el canon Figma (`1130:78296`) que **AUTH-01 no lleva wordmark**:
   el hallazgo P2-5 anterior era un falso positivo, sin cambio de código.

Verificación: login mock → EMP-003 / Ana López; *2 alertas* con caja cerrada; meta
«Mi negocio · Solo»; etiquetas Rango/Método/Estado/Producto visibles; F9 abre POS-02.
Suite: 117 archivos / 586 tests. Build de desarrollo ✅.

### Fase 9 — Fuente única de mocks ✅ (completada)
`core/services/data/mock/catalogo.fixture.ts` centraliza nombres, códigos, barras,
existencias y mínimos de PROD-018/019/022/031/067. La consumen catálogo, detalle
de producto, detalle de existencias, inventario, alertas de stock, movimientos,
POS y reportes de ventas/inventario. Se eliminaron las divergencias detectadas:
PROD-018 = 18 uds en todas las vistas, PROD-022 = 0/Agotado, PROD-019 = 3 uds y
nombre canónico «Grano de café», PROD-067 = «Cold brew 1 L».

Suite: 118 archivos / 591 tests (5 tests nuevos de la fixture). Build ✅.

### Habilitador transversal — Backend
`Backend/` es un placeholder. La Fase 1 puede avanzar con mocks; a partir de la
Fase 2 conviene tener la API (`environment.useMockData` → `false` y bindings en
`app.config.ts`) para no duplicar lógica de negocio en el frontend.

---

## 4. Criterios de aceptación por vista nueva

1. Ruta declarada en el `*.routes.ts` del módulo, con `loadComponent` lazy.
2. Misma semántica de los ToDo: si la acción sigue sin implementar, mostrar
   aviso `ToDo <ID>`; **nunca** dejar un enlace que caiga al wildcard.
3. Consumir los componentes del DS (`sgfidm-panel-card`, `sgfidm-form-field`,
   `sgfidm-select`, `sgfidm-button`, `sgfidm-dialog`, etc.); no copiar estilos.
4. Incluir test de navegación con `provideRouter` (o `RouterTestingModule`) y verificar el destino.
5. Actualizar el comentario ToDo del componente de origen al implementar la vista.
