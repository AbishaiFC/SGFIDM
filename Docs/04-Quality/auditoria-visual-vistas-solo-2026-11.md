# Auditoría visual de vistas — PWA SGFIDM (modo Solo)

> Fecha: 2026-11-28 · Alcance: 45 rutas de la PWA · Método: navegación real en navegador (1280×800 y 390×844), capturas, métricas DOM y revisión visual.
> Referencias: `frontend-design` (jerarquía, tipografía, restricción) y `ui-ux-pro-max` (accesibilidad, táctil, responsive, tipografía).
> No se modificó código en esta auditoría: es un inventario de hallazgos y recomendaciones.

## 1. Resumen ejecutivo

| Severidad | Hallazgos | Estado general |
|---|---:|---|
| P0 — bloqueante | 2 | Responsive roto en móvil y ruta de sucursales accesible en Solo |
| P1 — alto | 4 | Tipografía sub-12px masiva, filtros sin etiqueta visible, datos mock inconsistentes, contradicción de caja |
| P2 — medio | 5 | Copys obsoletos, reuso del onboarding como configuración, atajos de teclado falsos, sidebar truncada, marca ausente en Auth |
| P3 — bajo | 2 | Densidad irregular y paginación copiada del prototipo |

**Lo que está bien:** no hay errores de consola, no hay imágenes rotas, no hay desbordamiento horizontal en escritorio, la sidebar oculta correctamente Sucursales/Empleados en Solo, y Auth y POS no muestran sidebar.

---

## 2. P0 — Bloqueantes

### P0-1. La aplicación es inusable en móvil (390 px)

**Evidencia:** `mobile_dashboard.png`, `mobile_productos.png`, `mobile_inventario.png`.

- La sidebar mantiene **248 px** fijos; con 390 px de viewport queda **142 px** para el contenido, que en la práctica no se ve (pantalla gris).
- `/productos`: `scrollWidth - innerWidth = 162 px`; la tabla mide 594 px.
- `/inventario`: desbordamiento de **167 px**; la tabla mide 600 px.
- `/finanzas`: el bloque de acciones del encabezado mide 495 px dentro de un viewport de 390 px.
- `/auth/login` y `/pos` sí caben (no tienen sidebar).

**Por qué importa:** es el fallo más grave: el usuario no puede operar en un teléfono. `ui-ux-pro-max` marca *Horizontal Scroll* (Web, severidad High) y *Table Handling* (Medium) como anti-patrones.

**Recomendación**
1. Por debajo de 768 px, la sidebar pasa a **drawer/overlay** (o colapso automático a 80 px) con botón de apertura accesible.
2. Envolver todas las tablas en `overflow-x: auto` con ancho máximo del contenedor; priorizar vista de tarjetas en móvil.
3. Permitir que `.contenido` tenga `min-width: 0` y `width: 100%` para que no desaparezca tras la sidebar.

### P0-2. `/dashboard/select-branch` sigue accesible en modo Solo

**Evidencia:** `dashboard_select_branch.png`. Aunque el enlace se quitó del Inicio y la sidebar oculta “Sucursales”, la URL directa muestra **Matriz, Sucursal Norte y Sucursal Sur**, contradiciendo “en este modo no existen más sucursales” (solo `SUC-001` implícita).

**Recomendación:** añadir guard de ruta por `modo === 'solo'` con redirección a `/dashboard/configuracion`, o renderizar un estado “Sucursal única” en lugar del selector.

---

## 3. P1 — Alto

### P1-1. Tipografía de apoyo por debajo del umbral legible

Conteo de nodos de texto con `font-size < 12px` sobre el total de nodos con texto:

| Vista | < 12 px | < 10 px |
|---|---:|---:|
| `/reportes/finanzas` | 88 / 116 | 40 |
| `/reportes/caja` | 83 / 114 | 36 |
| `/reportes/inventario` | 81 / 111 | 33 |
| `/reportes/exportaciones` | 60 / 75 | 27 |
| `/caja` | 62 / 83 | 13 |
| `/finanzas` | 51 / 82 | 12 |
| `/productos` | 40 / 63 | 17 |
| `/inventario/alertas` | 24 / 44 | 14 |

En las capturas se leen etiquetas de 9 px, encabezados de tabla de 9–10 px y notas de 9 px. `ui-ux-pro-max` indica base 16 px, line-height 1.5 y **texto de cuerpo < 12 px como anti-patrón**; el resultado es fatiga visual y bajo contraste efectivo.

**Recomendación:** escala mínima real de 12 px para texto informativo, 14 px para cuerpo, 11 px solo en badges densos con peso ≥600. Aumentar `line-height` a 1.4–1.5. Revisar especialmente los cuatro reportes y Caja.

### P1-2. Filtros accesibles pero invisibles

**Evidencia:** `reportes_ventas.png`, `reportes_finanzas.png`. Los comboboxes tienen nombres accesibles (“Rango”, “Método”, “Estado”, “Producto”) según el snapshot, pero visualmente aparecen como cuatro cajas apiladas a todo el ancho con valores “Todo el periodo / Todos / Todas / Todos”. El usuario no puede saber qué filtra cada una sin inspeccionar el DOM.

**Recomendación:** mostrar la etiqueta visible (arriba o dentro del control), reducir el ancho de los filtros y alinearlos en una sola fila; conservar `aria-label`.

### P1-3. Datos mock contradictorios entre vistas del mismo producto

- Catálogo: `Café de altura (PROD-018)` existencias **12**; detalle `PROD-018` existencias **18**.
- Inventario: `Taza térmica (PROD-022)` existencias **0 / Agotado**; catálogo y POS muestran **7 / 16 / Activo**.
- Reportes de ventas e inventario usan cifras y nombres distintos (`Grano de café · Grano` vs `Grano de café`, `Cold brew · 1 L`).

**Recomendación:** una única fuente de datos mock (servicio o fixture) consumida por catálogo, detalle, inventario, POS y reportes. Hoy cada vista duplica literales.

### P1-4. Estado de caja contradictorio en el Inicio

**Evidencia:** `dashboard.png`. La tarjeta principal dice **“Caja cerrada / No hay una sesión activa”**, mientras el panel “Requiere tu atención” muestra **“Caja pendiente de cierre — La caja de ayer sigue abierta”** y los KPIs siguen mostrando “Ventas del día $6,240 · 18 transacciones”.

**Recomendación:** condicionar la alerta y los KPIs al mismo estado de caja; si no hay sesión, mostrar indicadores del último cierre o estado “sin datos del turno”.

---

## 4. P2 — Medio

| ID | Vista | Hallazgo | Recomendación |
|---|---|---|---|
| P2-1 | `/dashboard/configuracion` | Fila “Mi perfil” con meta `AUTH-06 · Destino pendiente` aunque ya navega; fila “Negocio” con meta `Mi negocio · Con empleados` en modo Solo. | Metadatos dinámicos según modo y estado real. |
| P2-2 | Configuración → Negocio | Enlaza a `/inicio/configurar`, el flujo de onboarding con “Omitir por ahora” y selector de modo; no precarga el nombre actual y permite cambiar el modo desde Configuración. | Crear `CONF-02` dedicada, precargada y sin selector de modo (o bloquear el cambio con confirmación). |
| P2-3 | `/pos` | Muestra atajos “F2 buscar · F4 escanear · F9 pagar · Esc cerrar sugerencias” pero no hay manejadores de teclado; el placeholder del buscador aparece cortado. | Implementar atajos o retirar la pista; acortar el placeholder. |
| P2-4 | Sidebar global | En 248 px el pie trunca “Administrador · …”; el control de colapso es un icono de ~24 px sin etiqueta visible. | `title`/tooltip con el rol completo, objetivo táctil ≥44 px, considerar colapso a 80 px en escritorio. |
| P2-5 | Auth (todas las pantallas) | No aparece la marca INKO sobre la tarjeta, a diferencia del resto del producto y del canon Figma AUTH-01. | Añadir wordmark/logo consistente en el encabezado de Auth. |

---

## 5. P3 — Bajo

- **P3-1.** Grandes áreas vacías en `/inventario/alertas`, `/productos/categorias` y reportes cuando hay pocas filas; la densidad no es consistente entre vistas (tablas de 9 px vs tarjetas de 14 px).
- **P3-2.** La paginación copia el texto del prototipo (“50 por página · 1–4 de 128”) aunque las páginas mock tienen 4 o 6 filas. Ajustar el copy al `pageSize` real.

---

## 6. Inventario de rutas auditadas

Se recorrieron 45 rutas: 16 de Auth, 2 de Inicio, 4 de Dashboard, 1 de POS, 3 de Caja, 4 de Productos, 2 de Finanzas, 5 de Inventario y 6 de Reportes (además de variantes de estado como `?estado=vacio` y modales POS-02/03/04 y REP-07, verificados en iteraciones anteriores).

No se detectaron errores de consola, imágenes rotas ni desbordamiento horizontal en escritorio en ninguna de ellas.

## 7. Orden sugerido de corrección

1. Responsive móvil (drawer + tablas) y guard de `select-branch`.
2. Escala tipográfica global (tokens) aplicada a reportes, Caja e Inventario.
3. Etiquetas visibles en filtros y fuente única de datos mock.
4. Estado de caja coherente en el Inicio.
5. Copys, atajos, marca de Auth y densidad.
