# Alcance y límites

> **Estado:** las tablas de requerimientos de esta nota describen la **fase 1** y se conservan como historial. El alcance vigente de la fase 2 se resume a continuación.

## Alcance (fase 2)

| Proyecto | Incluido | Estado |
|---|---|---|
| Backend FastAPI | API REST, autenticación, inventario, ventas, reportes, WebSocket y persistencia | Heredado; migración y endurecimiento pendientes |
| PWA Angular | Operación y administración desde el navegador | Existente como SPA en `SGFI-DESKTOP/`; capacidades PWA pendientes |
| Página promocional | Presentación, captación y enlaces de descarga; tecnología por definir | Planificado |
| App móvil Flutter | Escaneo, venta, operación offline y sincronización | Planificado |

**Fuera del alcance de la fase 2:** empaquetado de escritorio con Electron o instaladores nativos, repositorios anteriores, facturación electrónica CFDI/NF-e, pasarelas de pago, comercio electrónico e IA predictiva. La app Angular existente se conserva y se migra a PWA; no se convierte en app de escritorio. La lista completa de la fase 1 se mantiene más abajo.

> **Cómo leer los estados de la fase 1:** las tablas siguientes evalúan el backend heredado. La app Desktop se evalúa por separado en [App Desktop Angular y migración a PWA](../implementation/desktop-angular-app.md).

## Alcance de la fase 1 (histórico)

El MVP abarca el diseño, desarrollo, pruebas y lanzamiento inicial de tres componentes:

1. **App móvil (Flutter):** escaneo de códigos, lista de compra, confirmación de ventas, operación offline y sincronización.
2. **Dashboard (Angular, convertible a Electron):** inventario, ventas, reportes gráficos y tabulares, exportación.
3. **Backend (FastAPI):** APIs de inventario, ventas, productos, sincronización y notificaciones.

## Requerimientos funcionales

| Módulo | Requerimiento | Estado |
|---|---|---|
| Autenticación | Inicio de sesión con correo y contraseña | Implementado |
| Autenticación | Autenticación biométrica en móvil | Solo documentado |
| Autenticación | Bloqueo tras 5 intentos fallidos | No implementado |
| Autenticación | Registro con nombre, correo y contraseña | Implementado |
| Autenticación | Verificación de correo mediante enlace | No implementado (solo correo de bienvenida) |
| Autenticación | Cambio de contraseña con contraseña actual | Implementado |
| Autenticación | Cambio de nombre de usuario | Parcial: existe cambio de correo, no de nombre |
| Inventario | Alta manual o por escaneo | Implementado (API) |
| Inventario | Edición y eliminación | Implementado |
| Inventario | Lista con alertas de stock mínimo (8 unidades) | Parcial: el backend expone stock; la alerta es de cliente |
| Ventas | Nueva venta con lista de productos | Implementado |
| Ventas | Edición antes de confirmar | Implementado |
| Ventas | Confirmación con descuento automático de stock | Implementado |
| Ventas | Prohibición de modificar o eliminar ventas confirmadas | Implementado por diseño: no hay endpoint de edición de ventas confirmadas |
| Reportes | Ventas semanales y productos más vendidos | Implementado (agregaciones) |
| Reportes | Días de mayor venta | No implementado (stub) |
| Reportes | Exportación a Excel/PDF | No implementado (stub) |
| Código de barras | Escaneo por cámara | Solo documentado (cliente) |
| Código de barras | Búsqueda y venta por código | Implementado (API) |
| Sincronización | Tiempo real entre app, dashboard y backend | Parcial: WebSocket y endpoint stub |
| Notificaciones | Alertas push/web de bajo stock o venta confirmada | Parcial: WebSocket genérico; no hay reglas de bajo stock |

## Requerimientos no funcionales

| Categoría | Requisito declarado | Observación |
|---|---|---|
| Rendimiento | Respuesta < 2 s en operaciones básicas | No hay medición reproducible en el repositorio. |
| Capacidad | Hasta 10,000 productos | No hay prueba de carga en el repositorio. |
| Compatibilidad | Android 10+, iOS 14+, web y escritorio | Web parcial: SPA Angular verificable; móvil y escritorio no verificables. |
| Seguridad | Sesión inactiva de 5 minutos | El backend usa access token de 30 minutos; no hay temporizador de inactividad. |
| Seguridad | Autenticación biométrica o PIN | Solo documentado. |
| Seguridad | Cifrado de datos sensibles | Parcial: contraseñas con bcrypt y TLS en transporte; no hay cifrado de campos en reposo. |
| Usabilidad | WCAG 2.1 AA | Declarado; no hay auditoría en el repositorio. |
| Usabilidad | Español inicial | Implementado en mensajes del backend. |
| Diseño | Guía de estilo y componentes reutilizables | Parcial: Angular Material y componentes compartidos en Desktop; no hay guía formal en el repositorio. |
| Escalabilidad | Diseño modular | Parcial: capas definidas; sin roles, multi-tienda ni colas. |

## Fuera de alcance

- Integraciones con ERP de terceros, ban# Sistema de Gestión Comercial, Inventario y Finanzas para Microempresas

## Módulo 1. Administración de sucursales

**Objetivo:** permitir que el administrador gestione uno o varios establecimientos comerciales desde una misma cuenta.

### Funcionalidades

- Registrar, consultar, editar y desactivar sucursales.
- Asociar empleados a una o varias sucursales, según sus permisos.
- Consultar las ventas y existencias de cada establecimiento.
- Comparar el desempeño comercial y financiero entre sucursales.
- Consultar un resumen consolidado de todas las sucursales.
- Consultar el historial de operaciones de cada sucursal.
- Configurar los parámetros operativos de cada establecimiento.

**Regla de negocio:** el sistema deberá permitir que un negocio opere con una sola sucursal y pueda incorporar nuevas sucursales sin necesidad de crear cuentas administrativas independientes.

## Módulo 2. Gestión de empleados y usuarios

**Objetivo:** administrar los usuarios del sistema, sus funciones y sus permisos de acceso.

### Funcionalidades

- Registrar, consultar, editar y desactivar empleados.
- Asignar empleados a las sucursales correspondientes.
- Crear y administrar cuentas de acceso para los empleados autorizados.
- Definir roles y permisos para controlar el acceso a las funcionalidades.
- Consultar el historial de operaciones realizadas por cada usuario.
- Identificar al usuario responsable de cada venta, devolución, cancelación, ajuste de inventario y movimiento de caja.
- Restringir el acceso a la información según el rol y la sucursal autorizada.

### Roles iniciales

| Rol | Permisos principales |
|---|---|
| Administrador | Acceso global, configuración, gestión de usuarios y supervisión de todas las sucursales. |
| Encargado de sucursal | Supervisión de ventas, inventario, empleados y operaciones de caja de su sucursal. |
| Cajero | Registro de ventas, consulta de productos y operaciones de caja autorizadas. |

Los permisos deberán diseñarse de manera que las operaciones sensibles, como modificar precios, cancelar ventas o autorizar ajustes de efectivo, solo puedan ejecutarse por usuarios autorizados.

## Módulo 3. Gestión de productos e inventario

**Objetivo:** controlar el catálogo de productos, las existencias y los movimientos de mercancía de cada sucursal.

### Funcionalidades

- Registrar, consultar, actualizar y desactivar productos mediante operaciones CRUD.
- Asignar nombre, descripción, código de barras, categoría, precio de venta y costo de adquisición.
- Registrar productos que no dispongan de código de barras.
- Permitir la búsqueda de productos por nombre, código o categoría.
- Consultar las existencias disponibles por sucursal.
- Establecer niveles mínimos de existencias para cada producto y sucursal.
- Identificar productos con stock bajo o agotado.
- Registrar entradas y salidas de mercancía.
- Consultar el historial de movimientos del inventario.
- Realizar ajustes de existencias mediante operaciones autorizadas.
- Transferir mercancía entre sucursales, conservando el registro de origen, destino, cantidad y responsable.
- Consultar el historial de cambios en los precios de venta y costos de adquisición.
- Registrar la fecha, el valor anterior, el valor nuevo y el usuario responsable de cada cambio de precio o costo.

### Historial de costos y precios

El sistema deberá conservar los cambios realizados en los precios de venta y costos de adquisición de los productos.

Este historial permitirá:

- Identificar incrementos y reducciones de precios.
- Consultar la evolución del costo de adquisición.
- Analizar los cambios en el margen bruto de los productos.
- Identificar quién realizó cada modificación y cuándo.
- Comparar el precio y costo actuales con los valores anteriores.

El sistema no deberá sobrescribir el historial de cambios al actualizar el precio o costo actual de un producto.

### Regla de negocio: separación entre productos y existencias

La información general del producto deberá mantenerse separada de las existencias de cada sucursal.

Por ejemplo, un producto puede tener un mismo nombre y código de barras en dos sucursales, pero disponer de cantidades diferentes en cada establecimiento. El sistema deberá controlar estas existencias de manera independiente.

Asimismo, deberá distinguirse entre el precio de venta actual, el costo de adquisición y el historial de sus modificaciones.

## Módulo 4. Punto de venta y operaciones comerciales

**Objetivo:** registrar y controlar las ventas de productos de manera precisa, conservando el historial de las operaciones realizadas.

### Funcionalidades

- Buscar productos por nombre, código de barras o categoría.
- Leer códigos de barras mediante un dispositivo compatible.
- Agregar productos a una venta.
- Modificar las cantidades de los productos antes de confirmar la venta.
- Eliminar productos de una venta que todavía no haya sido confirmada.
- Calcular automáticamente subtotales, descuentos y total de la operación.
- Aplicar descuentos de acuerdo con los permisos establecidos.
- Registrar el método de pago y el importe recibido.
- Confirmar y registrar ventas.
- Generar comprobantes de venta.
- Consultar el historial de ventas por fecha, empleado, sucursal y método de pago.
- Cancelar ventas mediante un procedimiento autorizado.
- Gestionar devoluciones y reembolsos.
- Asociar cada venta con la sucursal, el usuario y la sesión de caja correspondientes.
- Actualizar las existencias de inventario de acuerdo con las reglas de confirmación de la venta.

### Cancelación de ventas

Las ventas confirmadas no deberán eliminarse físicamente de la base de datos.

El procedimiento de cancelación deberá:

1. Registrar la cancelación y su motivo.
2. Identificar al usuario que la realizó o autorizó.
3. Conservar los datos de la venta original.
4. Revertir las existencias cuando corresponda.
5. Registrar el reembolso cuando se haya devuelto dinero al cliente.
6. Actualizar los reportes y movimientos financieros relacionados.

El sistema deberá distinguir entre modificar una venta que todavía está en preparación y cancelar una operación que ya fue confirmada.

## Módulo 5. Apertura y cierre de caja

**Objetivo:** controlar el efectivo de cada turno, registrar los movimientos de caja y detectar diferencias entre el saldo esperado y el efectivo contado.

### Funcionalidades

- Registrar la apertura de caja por empleado, sucursal y turno.
- Establecer el fondo inicial de efectivo.
- Registrar entradas y salidas de efectivo ajenas a las ventas, indicando su motivo y responsable.
- Registrar los cobros y reembolsos asociados con las ventas.
- Calcular el saldo de efectivo esperado durante el turno.
- Registrar el efectivo contado al realizar el cierre.
- Calcular automáticamente la diferencia entre el efectivo esperado y el efectivo contado.
- Generar un resumen de cierre con las ventas, entradas, salidas, reembolsos y diferencias.
- Conservar el historial de aperturas, cierres y movimientos de caja.
- Restringir las operaciones de apertura, cierre y autorización de diferencias según los permisos del usuario.

### Reglas de negocio

- Una sesión de caja deberá estar asociada con una sucursal y un usuario responsable.
- El fondo inicial no deberá contabilizarse como ingreso por ventas.
- Los cobros en efectivo deberán incrementar el saldo esperado de caja.
- Las ventas cobradas con tarjeta u otros medios no deberán incrementar el efectivo físico.
- Las salidas de efectivo y los reembolsos en efectivo deberán disminuir el saldo esperado.
- El cierre deberá registrar el saldo esperado, el efectivo contado y la diferencia resultante.
- Una sesión cerrada no deberá modificarse sin un procedimiento autorizado y auditable.

La diferencia de caja se calculará mediante la siguiente fórmula:

**Diferencia de caja = Efectivo contado − Efectivo esperado**

Un resultado positivo indicará un sobrante y uno negativo indicará un faltante.

## Módulo 6. Control financiero

**Objetivo:** proporcionar información organizada sobre los ingresos, gastos y resultados económicos del negocio.

### Funcionalidades

- Registrar ingresos y gastos.
- Clasificar los movimientos financieros por categoría.
- Registrar los métodos de pago asociados con las operaciones.
- Consultar ingresos y gastos por periodo.
- Consultar los resultados financieros por sucursal.
- Calcular el costo de los productos vendidos.
- Estimar la utilidad bruta.
- Consultar ventas totales, descuentos, devoluciones y cancelaciones.
- Comparar resultados entre periodos.
- Consultar el historial de movimientos financieros.
- Relacionar las ventas, los reembolsos y los movimientos de caja con sus registros correspondientes.
- Generar reportes financieros exportables.

### Indicadores financieros iniciales

El sistema podrá presentar indicadores como:

- Ingresos por ventas.
- Gastos registrados.
- Costo de la mercancía vendida.
- Utilidad bruta estimada.
- Margen bruto.
- Total de devoluciones y descuentos.
- Flujo de efectivo registrado.

Los indicadores deberán diferenciar los ingresos por ventas, los movimientos de efectivo y los resultados de rentabilidad. Estos conceptos no son equivalentes.

## Módulo 7. Alertas y notificaciones

**Objetivo:** informar oportunamente a los usuarios sobre acontecimientos relevantes en las operaciones del negocio.

### Funcionalidades

- Notificar cuando un producto alcance su nivel mínimo de existencias.
- Notificar cuando un producto se agote.
- Informar sobre las ventas realizadas en cada sucursal.
- Permitir activar o desactivar las notificaciones de ventas por sucursal.
- Configurar qué usuarios reciben cada tipo de notificación.
- Consultar el historial de alertas generadas.
- Evitar notificaciones duplicadas mientras una misma condición de alerta permanezca activa.
- Permitir incorporar nuevos tipos de notificaciones en futuras versiones.

Las preferencias de notificación deberán ser independientes de los permisos de acceso. Desactivar una notificación no deberá impedir que el usuario consulte la información para la que tenga autorización.

## Módulo 8. Panel principal, reportes y exportaciones

**Objetivo:** centralizar la información operativa y financiera del negocio, facilitando su consulta, análisis y exportación.

### Panel principal

El panel deberá presentar información resumida y actualizada de acuerdo con los permisos del usuario.

### Indicadores principales

- Ventas del día, semana y mes.
- Número de transacciones realizadas.
- Productos más vendidos.
- Productos con bajo stock o agotados.
- Ingresos y gastos registrados.
- Utilidad bruta estimada.
- Estado de las cajas y cierres pendientes.
- Diferencias de caja registradas.
- Comparación de resultados entre sucursales.
- Actividad reciente de los empleados.

### Reportes de ventas

- Ventas por periodo.
- Ventas por sucursal.
- Ventas por empleado.
- Ventas por producto.
- Ventas por método de pago.
- Descuentos, cancelaciones y devoluciones.

### Reportes de inventario

- Existencias actuales por sucursal.
- Productos con bajo stock o agotados.
- Historial de entradas y salidas.
- Transferencias entre sucursales.
- Ajustes de inventario.
- Historial de costos y precios.

### Reportes financieros y de caja

- Resumen de ingresos y gastos.
- Utilidad bruta estimada.
- Movimientos de caja.
- Aperturas y cierres por empleado.
- Diferencias entre el efectivo esperado y el contado.
- Comparaciones financieras entre periodos y sucursales.

### Exportación de información

- Exportar reportes de ventas, inventario, caja y finanzas.
- Permitir la exportación en formatos CSV y Excel.
- Aplicar filtros por fecha, sucursal, empleado y categoría, según el tipo de reporte.
- Respetar los permisos de acceso al generar archivos.
- Incluir encabezados claros, fechas, cantidades y totales correspondientes.

Los reportes deberán mostrar el periodo consultado, la sucursal seleccionada y la fecha de generación para facilitar su interpretación.

## Consideraciones generales del sistema

### Seguridad y auditoría

- Autenticar a los usuarios antes de permitir el acceso a las funciones protegidas.
- Aplicar permisos por rol y sucursal.
- Conservar un registro de las operaciones sensibles.
- Registrar quién realizó cada operación y cuándo.
- Evitar la eliminación directa de registros históricos de ventas, caja y movimientos de inventario.

### Integridad de los datos

- Evitar que una venta confirmada descuente existencias más de una vez.
- Validar la disponibilidad de inventario antes de confirmar una venta.
- Mantener la consistencia entre las ventas, los pagos, el inventario y los movimientos de caja.
- Registrar las cancelaciones, devoluciones y ajustes mediante operaciones controladas.
- Conservar un historial verificable de los cambios de precios y costos.

### Escalabilidad

La arquitectura deberá permitir incorporar nuevas sucursales y empleados sin tener que rediseñar los módulos principales. También deberá facilitar la incorporación futura de proveedores, compras, gestión de clientes y otras funcionalidades comerciales.

## Objetivo general del producto

- Facturación electrónica CFDI/NF-e en la versión inicial.
- IA predictiva o recomendaciones avanzadas.
- E-commerce.
- Escalabilidad para grandes corporaciones.
- Marketing, soporte post-lanzamiento y comercialización durante la fase académica.
- Adquisición de hardware.

## Entregables declarados

| Entregable | Estado |
|---|---|
| Prototipo funcional (app, dashboard, backend) | Backend y SPA Angular verificables; app móvil no presente |
| Código fuente | Backend y Desktop presentes; móvil y promoción no presentes |
| Documentación técnica | Esta base de conocimiento |
| Manual de usuario | Declarado, no incluido en el repositorio |
| Pruebas de usabilidad | Reportadas, sin evidencia reproducible |

## Relaciones

- [Fase 2: SGFIDM](phase-2-sgfidm.md): alcance y componentes vigentes.
- [Hoja de ruta de la fase 2](../planning/phase-2-roadmap.md)
- [Visión general](project-overview.md)
- [Objetivos de la fase 2](02_objectives.md)
- [Funcionalidades](00-fundamentos/features/INDEX.md)
- [App Desktop Angular y migración a PWA](../implementation/desktop-angular-app.md)
- [Estructura del repositorio](../implementation/repository-structure.md): qué parte del alcance es verificable.
- [Registro de riesgos](../planning/risk-register.md): riesgos asociados a estos límites.

## Fuentes

- `Proyecto SFGI Terminado.docx.md`, secciones I.III, I.IV, IV.I.V y X.I.V.
- `SGFIDM.md`, criterios de aceptación de las tres épicas.
- Código de `SGFI-BACKEND/app/`.
- Código y configuración de `SGFI-DESKTOP/`.
