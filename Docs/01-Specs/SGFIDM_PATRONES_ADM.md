# SGFIDM — Patrones y correspondencia ADM Solo / ADM Con Empleados

## 1. Patrones estructurales (PWA/Prototype)

- Frame raíz de vista: `1440×1024`, `layoutMode = HORIZONTAL`, `itemSpacing 0`, padding 0.
- Hijos raíz: instancia `SGFIDM/Sidebar — Wireframe` (w 248 fijo, h 1024) + frame `Contenido`.
- `Contenido`: `VERTICAL`, `itemSpacing = Spacing/18`, padding L/R `Spacing/56`, T `Spacing/28`, `counterAxis MIN`.
- Hijos de `Contenido`: `FILL` horizontal, `HUG` vertical.
- Encabezado: `HORIZONTAL`, `SPACE_BETWEEN`, `counterAxis CENTER`.
- Textos: `VERTICAL`, `itemSpacing = Spacing/6`.
- Filtros/acciones: `HORIZONTAL`, `itemSpacing = Spacing/10`.
- Tablas: instancia `SGFIDM/Table`, `FILL·HUG`.
- Modales/overlays: capa flotante en raíz con `layoutMode = NONE` (excepción documentada), contenido interno Auto Layout.

## 2. Patrones funcionales

- Navegación principal mediante sidebar instanciado; cada ítem `Nav · …` tiene reacción `ON_CLICK` hacia su vista destino.
- Estados de tabla: poblado + estado vacío (frame separado `… - estado vacío`), accesible mediante reacción `ON_CLICK` sobre `Contenido`.
- Modales: frame overlay con sidebar + contenido + capa de atenuación + modal; botones de confirmación/cancelación con reacciones `NODE` o `BACK`.
- Formularios: variantes de error, validación y éxito representadas como frames separados.
- Vacío: frame `Estado vacío` dentro de `Contenido`, con icono, titular, detalle y CTA.

## 3. Componentes canónicos

- Biblioteca: `Library Component`.
- Sidebar: `SGFIDM/Sidebar — Wireframe`.
- Campos: `SGFIDM/Text Field`.
- Tablas: `SGFIDM/Table` → implementado como `sgfidm-table` en
  `shared/components/molecules/table/`, con densidades `compact` (44 px) y
  `comfortable` (64 px, celda con título y secundario). P3 delega en él y P2
  se eliminó por falta de consumidores.
- Botones: `Button - elevated`, `Button - outline`, `Button - text`.
- Avisos: `SGFIDM/Contextual — Aviso`.
- Badges: `SGFIDM/StatusBadge`.

## 4. Correspondencia ADM Solo → ADM Con Empleados

Se creó una copia baseline de todas las vistas `ADM - Solo / …` con nomenclatura `ADM - Con Empleados / …`, conservando estructura, componentes y la mayoría de las interacciones (reacciones remapeadas a los frames Con Empleados).

Diferencias funcionales esperadas a adaptar (según sketches):
- Dashboard: selector de sucursal y modo con sucursales.
- Configuración: gestión de modo (Solo/Con Empleados), empleados y sucursales.
- Empleados y Sucursales: módulos adicionales (EMP-*, SUC-*).
- Reportes/POS/Inventario: filtros por empleado/sucursal.

## 5. Criterios mantenidos

- Auto Layout estricto en nuevas vistas.
- Sin duplicados de nombres en `PWA/Prototype`.
- Vistas existentes de `ADM - Solo` no modificadas (salvo limpieza de duplicados documentada).
- Biblioteca `Library Component` como referencia canónica.
">