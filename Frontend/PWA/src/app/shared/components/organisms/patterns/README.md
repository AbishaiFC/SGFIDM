# Patrones del Design System — estado de consumo

Los patrones P1–P8 son **catálogo de composiciones** del DS, no vistas de producto.
Su presencia en el proyecto es intencional: documentan cómo combinar átomos y
moléculas. Solo algunos se instancian hoy en las features.

| Patrón | Estado | Uso |
|---|---|---|
| P1 `sgfidm-p1-formulario` | Catálogo / demo | Formulario reactivo de ejemplo con `console.log`. No sustituye a los formularios reales (`registrar-producto`, `registrar-gasto`, `registrar-movimiento`). |
| P2 `sgfidm-p2-tabla-paginada` | Catálogo / demo | Tabla paginada de ejemplo con items hardcodeados. Las vistas reales usan `sgfidm-pagination` directamente. |
| P3 `sgfidm-p3-tabla-administrativa` | Consumido | Tablas administrativas. |
| P4 `sgfidm-p4-confirmacion-destructiva` | Consumido | Confirmaciones destructivas. |
| P5 `sgfidm-p5-vacio-bloqueado` | Consumido | Estados vacíos/bloqueados. |
| P6 `sgfidm-p6-terminal-pos` | Consumido | Terminal POS. |
| P7 `sgfidm-p7-tour-primer-uso` | Consumido | Tour de primer uso. |
| P8 `sgfidm-p8-encabezado-reporte` | Consumido | Encabezados de reporte. |

Lo mismo aplica a los organismos `alertas`, `empleados`, `reportes`, `seguridad` y
`sucursal`: forman parte del catálogo del DS y quedan disponibles para los modos
*Con empleados* / *Con sucursales*, hoy no implementados (el modo Activo es
*Solo*). No se retiran porque la spec del DS los declara como componentes
canónicos.
