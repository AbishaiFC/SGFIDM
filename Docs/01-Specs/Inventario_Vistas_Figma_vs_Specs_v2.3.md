# Inventario de vistas — Figma vs. documentación (Specs v2.3)

> Fecha: 2026-11-26 · Archivo Figma: `SGFIDM` (`aFdYIAXpAGeMysj6MFqgQI`)
> Páginas analizadas: **PWA/Wireframes** (`786:21743`) y **PWA/Prototype** (`1043:8`)
> Referencia funcional: `Docs/01-Specs/Specs_v2.3.md`
> Alcance actual del desarrollo: **vistas de Administrador en modo Solo**.

## 1. Resumen ejecutivo

| Fuente | Unidades contabilizadas | Detalle |
|---|---:|---|
| PWA/Wireframes | 102 vistas distintas (`Vista · …`) + sus variantes | Organizadas por Rol → Modo → Módulo → Vista → Variantes |
| PWA/Prototype | 198 frames de alto nivel | 14 frames `ADM - Solo`, 113 `ADM - Con Empleados`, 11 `ADM - Con Sucursales`, 31 `ADM /`, 15 `EMP /`, 6 `EMP - Cajero`, 4 `EMP - Almacenista`, 4 `EMP - Supervisor` |
| Código implementado (desarrollo actual) | 71 rutas hoja en 12 módulos | Ver §4 (actualizado tras Fase 7) |
| Specs v2.3 | ~140 IDs de pantalla/drawer/modal | Catálogo por módulos §3 a §13 |

**Conclusión (actualizada 2026-11-30):** los 14 frames prototipados para `ADM - Solo`
están implementados, incluidas la variante de dashboard vacío (`/dashboard?estado=vacio`)
y la revisión de canon de Configuración. El resto del prototipo corresponde a otros
modos/roles y se planificó en `ROADMAP_Desarrollo_Vistas_Pendientes.md` (Fases 1–7).

---

## 2. Inventario — PWA/Wireframes (`786:21743`)

Estructura jerárquica: `Rol · …` → `Modo · …` → `Módulo · …` → `Vista · …` → `Grid · Variantes`.

| Módulo (agrupación Figma) | Vistas | Nombres de vista |
|---|---:|---|
| Autenticación y onboarding | 15 | Aceptar invitación · Establecer contraseña · Inicio de sesión · Inicio empleado · Verificación por teléfono · Vincular teléfono · Bienvenida y configuración · Contraseña restablecida · Recuperación enviada · Recuperar cuenta · Registro de cuenta · Restablecer contraseña · Verificación de cuenta · Tour de primer uso · Celebración de primera venta |
| Inicio | 1 | Dashboard |
| Dashboard | 4 | Actividad reciente · Dashboard · Modo edición de widgets · Selector de sucursal (overlay) |
| Caja | 8 | Caja · Abrir caja · Cerrar caja · Detalle de cierre de caja · Historial de cierres · Reporte de caja · Resumen financiero · Sesión activa |
| Ventas y POS | 20 | Terminal de venta · Historial de ventas (filtro fijo EMP-XXX) · Historial de ventas (selector) · Aplicar descuento · Cancelar venta · Comprobante de venta · Detalle de venta · Devoluciones · Generar PDF de comprobante · Historial de ventas · Impresora térmica · POS Terminal · Procesar pago · Reembolso · Reembolso confirmado · Registrar devolución · Venta registrada · Salir del POS · POS-11 — Operaciones pendientes de recuperación · Historial de ventas (Supervisor/Administrador) |
| Inventario y existencias | 10 | Existencias generales · Alertas de stock · Transferencias entre sucursales · Ajustar existencias · Detalle de existencias · Escanear con lector · Exportar historial de movimientos · Historial de movimientos · Movimientos financieros · Registrar movimiento |
| Sucursales | 8 | Monitor de sucursales · Listado de sucursales · Registrar sucursal · Detalle de sucursal · Editar sucursal · Configuración de sucursal · Archivar sucursal · Reactivar sucursal |
| Empleados | 3 | Empleados · EMP-05 — Gestión del empleado · EMP-12 — Acción administrativa de cuenta |
| Auditoría | 2 | Auditoría · Historial de actividad |
| Configuración | 5 | Configuración · Configuración de seguridad · Configuración del negocio · Mi perfil · Métodos de pago |
| Finanzas | 7 | Anular gasto · Análisis de rentabilidad · Detalle de gasto · Gastos · Ingresos · Registrar gasto · Registrar ingreso manual |
| Notificaciones | 4 | Detalle de notificación · Detalle de notificación agregada · Centro de notificaciones · Preferencias de notificaciones |
| Productos y categorías | 10 | Archivar producto · Categorías · Categorías financieras · Detalle de producto · Editar categoría · Editar producto · Nueva categoría financiera · Productos · Registrar categoría · Registro de productos |
| Reportes | 6 | Exportaciones · Exportar reporte · Reporte de finanzas · Reporte de inventario · Reporte de ventas · Reportes |
| **Total** | **102** | Vistas únicas; cada una contiene 1..n variantes de estado (default, vacío, error, etc.) |

---

## 3. Inventario — PWA/Prototype (`1043:8`)

### 3.1. `ADM - Solo` (alcance actual) — 14 frames

| # | Frame prototipado | ID Specs | Estado en código |
|---:|---|---|---|
| 1 | Dashboard - primeros pasos · 0 pasos | INICIO-02 | ✅ Implementado |
| 2 | Dashboard - primeros pasos · 0 pasos (Proto) | INICIO-02 | ✅ Implementado (variante) |
| 3 | Dashboard - operativo | INICIO-03 | ✅ Implementado (tarjeta de caja abierta/cerrada) |
| 4 | Dashboard - operativo · estado vacío | INICIO-03 | ✅ Implementado (`/dashboard?estado=vacio`) |
| 5 | Actividad reciente | INICIO-06 | ✅ Implementado (drawer) |
| 6 | Terminal de venta | POS-01 | ✅ Implementado |
| 7 | Caja | CAJ-01 / CAJ-03 | ✅ Implementado |
| 8 | Abrir caja | CAJ-02 | ✅ Implementado |
| 9 | Cerrar caja | CAJ-03 / CAJ-05 | ✅ Implementado (arqueo) |
| 10 | Registro de productos | PROD-02 | ✅ Implementado |
| 11 | Registrar gasto | FIN-08 | ✅ Implementado (drawer) |
| 12 | Reportes | REP-01 | ✅ Implementado |
| 13 | Existencias generales | INV-01 | ✅ Implementado |
| 14 | Configuración | CONF-01 | ✅ Implementado y contrastado con el canon (`1145:86760`) |

### 3.2. Otros grupos (fuera del alcance Solo por ahora)

| Grupo | Frames | Observación |
|---|---:|---|
| `ADM - Con Empleados` | 113 | Cubre EMP, PROD, INV, POS, CAJ, FIN, NOT, CONF, auditoría y variantes de estado |
| `ADM - Con Sucursales` | 11 | Dashboard, sucursales, selector, historial de ventas |
| `ADM /` (común) | 31 | AUTH-01..12, onboarding, tour, celebración, modo edición |
| `EMP /` (común) | 15 | AUTH-07..12, invitación y vinculación |
| `EMP - Cajero` | 6 | Dashboard, Caja, Apertura, Cierre, POS, Historial |
| `EMP - Almacenista` | 4 | Dashboard, Existencias, Alertas, Transferencias |
| `EMP - Supervisor` | 4 | Dashboard, Monitor, Empleados, Historial |

Ejemplos representativos del grupo `ADM - Con Empleados`: Empleados, Auditoría (+detalle/vacía/fila
expandida/fallida), Historial de actividad, Sesión activa, Resumen financiero, Ingresos,
Gastos, Anular gasto, Categorías financieras, Detalle de producto (5 pestañas), Editar producto,
Archivar producto, Ajustar existencias, Alertas de stock, Registrar movimiento, Transferencias,
Reporte de ventas/inventario/caja/finanzas, Devoluciones, Reembolso, Centro de notificaciones,
Métodos de pago, Configuración de seguridad.

---

## 4. Estado del código (actualizado tras Fase 7)

| Módulo | Rutas implementadas | ID Specs |
|---|---|---|
| Auth | 16 rutas `/auth/*` (login, register, verificación, recuperación, 7 flujos de empleado, caja pendiente, terminal bloqueada, sesión revocada) | AUTH-01..12, AUTH-14, AUTH-16, AUTH-17 |
| Inicio | `/inicio/configurar`, `/inicio/primeros-pasos` | INICIO-01/02 |
| Dashboard | `/dashboard`, 8 rutas `/dashboard/configuracion/*`, `/dashboard/select-branch` (con guard de modo) | INICIO-03/06, CONF-01..07/11, AUTH-06, NOT-03 |
| POS | `/pos`, `/pos/historial`, `/pos/ventas/:folio` + modales POS-02..04 | POS-01..10 |
| Caja | `/caja`, `/caja/abrir`, `/caja/cerrar`, `/caja/sesiones/:codigo` | CAJ-01..03, CAJ-05/06/08 |
| Productos | `/productos`, registrar, categorias, nueva, `:codigo`, `:codigo/editar` | PROD-01..06 |
| Finanzas | `/finanzas` + gastos, ingresos, categorías, movimientos, detalle, análisis | FIN-01..10 |
| Reportes | `/reportes` + ventas, inventario, caja, caja/:codigo, finanzas, exportaciones | REP-01..07, CAJ-06 |
| Inventario | `/inventario`, alertas, movimientos, registrar (`?tipo=ajuste|transferencia`), `:codigo` | INV-01..08 |
| Empleados | `/empleados`, registrar, roles, `:codigo` | EMP-01..12 |
| Sucursales | `/sucursales`, registrar, `:id` | SUC-01..07 |
| Notificaciones | `/notificaciones`, `:id`, preferencias en el hub | NOT-01..03 |

Pendientes explícitos por falta de backend o de modo: INV-09..12, CONF-06/08/09.

---

## 5. Brechas (Specs v2.3 ↔ prototipo ↔ código)

### 5.1. Prototipado en Solo — cerrado
- `Dashboard - operativo · estado vacío` (INICIO-03): ✅ `/dashboard?estado=vacio`.
- `Configuración` (CONF-01): ✅ validada contra `1145:86760`.

### 5.2. Antes pendiente de otros modos — implementado sobre mocks (Fases 1–6)
- FIN-01..10 ✅ (resumen, ingresos, gastos, categorías, movimientos, análisis, detalle,
  anulación).
- PROD-01..06 ✅ (catálogo, registro, detalle, edición, categorías, archivado).
- POS-01..10 ✅ (terminal, pago, confirmación, comprobante, historial, detalle,
  cancelación, devoluciones, reembolsos y pendientes).
- INV-01..08 ✅ (existencias, detalle, movimientos, historial, ajustes, transferencias,
  alertas). INV-09..12 siguen pendientes (existencias por sucursal, requiere backend).
- REP-01..07 ✅ (centro, ventas, inventario, caja, finanzas, exportaciones y descarga CSV/XLS).
- CONF-01..07/11 ✅; CONF-06/08/09 siguen pendientes por depender de otros modos.
- NOT-01..03 ✅ (centro, detalle y preferencias).
- EMP-01..12 y SUC-01..07 ✅ sobre mocks; visibles solo en sus modos respectivos.

### 5.3. Documentado sin frame explícito en Wireframes (validar)
AUTH-13 (selección de sucursal como paso), AUTH-14 (recuperación de caja), AUTH-15 (PIN como
sección de AUTH-06), CONF-07 (sesiones activas), CONF-09 (confirmar cambio de modo), CONF-11
(comprobantes e impresión). El PIN sí aparece como funcionalidad en AUTH-06/Mi perfil.

### 5.4. Implementado sin prototipo propio en `ADM - Solo`
Los flujos de empleado (AUTH-07..12) y select-branch viven en prototipos de otros roles; se
mantienen como funcionalidad disponible pero **no se muestran en la navegación Solo**.

---

## 6. Orden de creación (ejecutado)

El orden propuesto se ejecutó y cerró en `ROADMAP_Desarrollo_Vistas_Pendientes.md`:

1. ✅ **Fase 0** saneamiento de rutas y comentarios ToDo.
2. ✅ **Fase 1** PROD-04/05a/06, FIN-03, CAJ-06/08, REP-07.
3. ✅ **Fase 2** FIN-02/04/05/06/07/09/10.
4. ✅ **Fase 3** INV-05/06/07 (`?tipo=ajuste|transferencia`).
5. ✅ **Fase 4** POS-05/06 y POS-07..10.
6. ✅ **Fase 5** CONF-03/04/05/07/11 y NOT-01/02/03.
7. ✅ **Fase 6** EMP-01..12 y SUC-01..07 sobre mocks.
8. ✅ **Fase 7** correcciones de auditoría (responsive, guard de modo y ToDos falsos).

Solo quedan para el habilitador backend: INV-09..12 y CONF-06/08/09.

> Regla de trabajo vigente: una vista/patrón por rama → build + tests → push → aprobación de
> GitHub Actions → merge a `develop`. Para cada vista se reutiliza el componente de mayor orden
> del Design System disponible y se dejan ToDo para funcionalidades de otros modos.

---

## 7. Trazabilidad

- PWA/Wireframes: https://www.figma.com/design/aFdYIAXpAGeMysj6MFqgQI/SGFIDM?node-id=786-21743
- PWA/Prototype: https://www.figma.com/design/aFdYIAXpAGeMysj6MFqgQI/SGFIDM?node-id=1043-8
- Ficha Sidebar: https://www.figma.com/design/aFdYIAXpAGeMysj6MFqgQI/SGFIDM?node-id=366-15636
- Catálogo funcional: `Specs_v2.3.md` §§3–13.
