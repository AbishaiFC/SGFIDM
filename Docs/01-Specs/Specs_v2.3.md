# SGFIDM — Especificación consolidada de los 12 módulos

**Versión 2.3 · Categoría B completa y hallazgos estructurales E1, E2, E9, E10, E20**

**Estado:** borrador funcional consolidado. La versión 1.0 identificó los pendientes; la versión 2.0 cerró los relacionados con autenticación, sesiones, cajas huérfanas, operaciones interrumpidas y bloqueo de terminales POS. La versión 2.1 incorporó las decisiones del dashboard operativo, el tour de primer uso y la celebración de la primera venta. La versión 2.2 cerró las decisiones de la **Categoría G** (dashboard del Usuario común, widgets, tour, accesibilidad y extensión a módulos 02 a 11). Esta versión cierra las decisiones restantes de la **Categoría B** (B1 a B15) y los hallazgos estructurales **E1, E2, E9, E10 y E20** de la Categoría E.

---

## §0. Cambios de esta versión

### 0.1. Versión 2.3 — Categoría B completa y hallazgos estructurales

Esta versión adopta como decisiones los pendientes de la Categoría B y los hallazgos estructurales indicados. Se cierra la Categoría B completa (B1 a B15).

| Pendiente | Decisión adoptada | Dónde se documenta |
|---|---|---|
| B1 | Comprobante POS en **ticket térmico de 80 mm** por defecto (adaptativo a 58 mm); el formato **A4** queda únicamente como opción configurable en `CONF-02` / `CONF-11` para exportaciones e historial. | §8.2, POS-04, §13.1, §15.1 |
| B2 | Auto-cierre de **POS-03 a los 3 segundos**, con redirección a la terminal limpia (POS-01); omisión inmediata con tap/clic o al presionar "Imprimir comprobante". | §8.2, §8.4 |
| B3 | Cajero: **filtro fijo e inamovible** por su propio código `EMP-XXX` en la sucursal activa (POS-05). | §8.2, §8.4, §12.2 |
| B4 | Supervisor y Administrador: vista global de la sucursal activa con **selector por empleado o consolidado** (REP-02). | §12.2, §8.2, §8.4 |
| B8 | El **historial de accesos se excluye de AUTH-06** para el Usuario común (solo datos de identificación, PIN, teléfono y accesibilidad); el historial de sesiones permanece exclusivo en EMP-05 (EMP-11). | §2.1, §2.10 |
| B12 | **Empty State estándar y bloqueante** en POS, Caja e Inventario: leyenda "Sin sucursal asignada. Contacta al Administrador para que configure tu acceso operativo" con botón de contacto. | §14 (T39) |
| B13 | Auditoría exportable: columnas **Valor Anterior** y **Valor Nuevo** únicamente en eventos de modificación sensible (precio de producto, ajuste de inventario, cambio de permisos). | §13.2 |
| B14 | La edición de la **sucursal única** se centraliza en **Configuración → Negocio (CONF-02)**; SUC-04 se usa únicamente con `sucursalesMultiples` activo. | §4.2, §13.2, SUC-04 |
| B15 | El **cambio manual de modo hacia arriba** (hacia "Con sucursales" o "Con empleados") se habilita en `CONF-09` mediante modal de confirmación que advierte que habilita los módulos correspondientes y no se revierte al archivar. | §13.2, CONF-09 |
| E1 y E2 | **Cliente y Proveedor** quedan como **texto libre opcional** en esta fase ("Nombre de cliente" en POS; "Proveedor / Concepto" en Gastos); las entidades se posponen formalmente a la fase Post-MVP/Fiscal. | §16.5 |
| E9 | La **sucursal única** no recibe pantalla nueva: **CONF-02** absorbe los campos operativos de la sucursal (dirección y teléfono del comprobante) mientras el negocio opere en modo sucursal única. | §4.2, §13.2 |
| E10 | En modo Con empleados sin sucursales se asigna **`SUC-001` implícita** a todos los módulos operativos y de caja; los selectores de sucursal quedan ocultos. | §4.2 |
| E20 | Si se archivan sucursales hasta quedar una activa, el flag `sucursalesMultiples` **permanece en Sí**; `SUC-01` sigue visible con etiqueta de estado informando de la única sucursal activa. | §4.2 |

**Criterio de esta versión:** las decisiones se abordan como decisiones arquitectónicas conectadas y no como pendientes aislados; la separación Administrador / Usuario común de §1.8 se mantiene.

### 0.2. Versión 2.2 — Categoría G: decisiones de la etapa del Usuario común

Esta versión adopta como decisiones las propuestas de resolución de la Categoría G. Se cierra el dashboard del Usuario común, se completa el gobierno de widgets, se define la secuencia del tour y se extienden las reglas a los módulos 02 a 11.

| Pendiente | Decisión adoptada | Dónde se documenta |
|---|---|---|
| G1 / B7 | El dashboard del Usuario común adopta **vistas fijas por rol** (Cajero, Almacenista, Supervisor): layout estandarizado no modificable, con encabezado contextual, cuadrante de indicadores y acceso rápido. | §3.1, §3.2, §3.9, §14 (T36) |
| G3 | Los filtros temporales se acotan a la **sucursal activa** y, para el Cajero, al **acumulado propio (EMP-XXX)** salvo permiso de supervisión de sucursal. | §3.6, §3.9 (UC7, UC8) |
| G4 | Widgets críticos (**Estado de Caja Activa** y **Requiere tu Atención / Alertas Altas**) solo se pueden **ocultar**; los opcionales se ocultan o eliminan, con **restauración** desde INICIO-08. | §3.5, W7 |
| G5 | La preferencia persiste en la **base de datos asociada a la cuenta**; al iniciar sesión en otra terminal o navegador se recupera el layout. Disposición inicial por **preset según modo de negocio**. | §3.5, W4, W8, W9 |
| G6 | Rango por defecto: **Hoy**. "Semana" = Lunes 00:00 → consulta; "Mes" = día 1 00:00 → consulta (periodos calendario; se descartan últimos 7/30 días). | §3.6, RF6–RF9, §14 (T38) |
| G7 | Secuencia del tour **por rol** (Administrador y Usuario común); botón "Saltar tour" visible; reinicio desde AUTH-06 o el centro de ayuda ("Reiniciar tour de bienvenida"). | §3.7, ON9–ON12 |
| G9 | Bajo `prefers-reduced-motion`: sin partículas; **toast/card estático**. Omisión antes de los 5 s por tap fuera, tecla Escape o botón (X). | §3.8, CE6, CE7 |
| G10 | Módulos 02–11 para el Usuario común: formularios simplificados (sin costos ni márgenes), acciones destructivas ocultas salvo autorización, estados vacíos con contacto al Administrador. | §1.8 |
| G11 | Reportes: consulta y exportación **acotadas a la sucursal activa**; XLSX/CSV exige permiso explícito `report.export`. | §1.8, §12 |
| G12 | Perfil propio AUTH-06: datos de identificación en lectura, gestión de PIN (AUTH-15), teléfono vinculado (OTP) y preferencias de accesibilidad + reinicio del tour. | §1.8 |

**Criterio de esta versión:** las decisiones del Administrador no se reinterpretan; las capacidades del Usuario común quedan especificadas en este documento. Las reglas de alcance de §1.8 siguen vigentes.

### 0.3. Versión 2.1 — Decisiones del dashboard, onboarding y cambio de alcance

Esta versión cierra las decisiones abiertas de la versión 2.0, fija el alcance de la personalización de la interfaz, del tour de primer uso y de la celebración de la primera venta, y documenta el inicio de una nueva etapa de especificación centrada en el Usuario común.

| Pendiente | Decisión adoptada | Dónde se documenta |
|---|---|---|
| B6 | El dashboard operativo permite **personalizar la disposición de los widgets** de indicadores. No se crean indicadores nuevos: solo se reorganizan los existentes. | §3.2, §3.5, §14 (T31) |
| B5 | El dashboard operativo incorpora **vistas por rango temporal**: Hoy, Semana y Mes. | §3.2, §3.6, §14 (T32) |
| Tour de primer uso | Se implementa un **recorrido guiado interactivo** de incorporación (*onboarding*) orientado a completar las primeras acciones reales del Usuario. | §3.2, §3.7, §14 (T33) |
| B11 | La celebración de la primera venta se cierra automáticamente a los **5 segundos**. | §3.2, §3.8 |
| G2 | Se resuelve la tensión con §11.2: solo el **Administrador** puede modificar la interfaz (disposición y visibilidad de widgets); el Usuario común no puede modificarla en este MVP. | §3.5, §14 (T35) |
| G4 | Se permite **ocultar y eliminar** widgets, además de reordenarlos. | §3.2, §3.5, W1 |
| G9 | La celebración **puede omitirse** antes de los 5 segundos; la **primera venta es por Usuario**, no por negocio. | §3.8, CE4, CE5 |
| G7 / G8 | El tour es **opcional**, aplica a **todo tipo de Usuario** y se asocia al **Usuario**, no al dispositivo. | §3.7, ON1, ON6–ON8 |
| Alcance | Las secciones §2 a §13 se reconocen como especificación principalmente del **Administrador**. Se abre la etapa del **Usuario común** y se delimitan ambas responsabilidades. | §1.8, §16.7, §17 |

**Criterio de esta versión:** las decisiones anteriores del Administrador no se reinterpretan ni se adaptan al Usuario común. Cuando una capacidad del Usuario común todavía no está definida, se registra como pendiente de especificación.

### 0.4. Versión 2.0 — Consolidación del Módulo 00

La versión 1.0 dejó abiertos varios conflictos entre la sesión, la caja y la operación comercial. Esta versión los resuelve y propaga las consecuencias al resto de los módulos.

| Pendiente | Decisión adoptada | Dónde se documenta |
|---|---|---|
| E4 y E15 | La revocación de la sesión no cierra la caja ni altera su saldo. La caja pasa a estado **huérfana**, se recupera al volver a iniciar sesión y escala a **intervención requerida** por tiempo. El cierre por un tercero autorizado es posible, con arqueo y auditoría. | §2.4, §2.5, §9.2 |
| E14 | La venta sobrevive a la sesión: se preserva el estado, se bloquean las acciones comerciales y se exige reautenticación para recuperarla. | §2.6, §8.2 |
| B9 y B10 | La terminal POS se bloquea por inactividad y se desbloquea con PIN de 6 dígitos. Valor por defecto: 15 minutos; 45 minutos como configuración posible. "Recordar dispositivo" no aplica a empleados. | §2.7, §13.2 |
| C1 | Contraseña de mínimo 8 caracteres, al menos una mayúscula y un número. Los símbolos especiales no son obligatorios. | §2.9 |
| C2 | Verificación de correo: 24 h. Recuperación de contraseña: 2 h. Invitación de empleado: 72 h. OTP: 5 min. | §1.4, §2.9 |
| C3 | La sesión anterior se invalida de inmediato; la caja y la operación en curso no se cancelan. | §2.4, §2.6 |
| C4 | Tras 5 intentos fallidos la cuenta queda bloqueada administrativamente, sin desbloqueo automático. EMP-05 amplía su alcance. | §2.8, §5.1 |
| A9 | Se define el registro de terminales POS y se descarta "recordar dispositivo" para empleados. El historial de sesiones sigue pendiente. | §2.7, §13.5 |

**Regla de lectura:** cuando esta versión contradiga a una versión anterior, prevalece esta versión (2.3). Los pendientes cerrados se marcan como tales en §16 y se conservan en el registro para mantener la trazabilidad de las decisiones.

---

## §1. Alcance, convenciones y correcciones transversales

### 1.1. Catálogo completo de módulos

| Módulo | Nombre                               | Sección en este documento |
| ------ | ------------------------------------ | ------------------------- |
| 00     | Autenticación y acceso               | §2                        |
| 01     | Inicio                               | §3                        |
| 02     | Sucursales                           | §4                        |
| 03     | Empleados y Usuarios                 | §5                        |
| 04     | Productos                            | §6                        |
| 05     | Inventario                           | §7                        |
| 06     | Punto de venta (POS)                 | §8                        |
| 07     | Caja                                 | §9                        |
| 08     | Finanzas                             | §10                       |
| 09     | Alertas y notificaciones             | §11                       |
| 10     | Reportes y exportaciones             | §12                       |
| 11     | Seguridad, auditoría y configuración | §13                       |

### 1.2. Roles

- **Propietario** = rol técnico **Administrador**. Permisos totales, no editable, no eliminable.
- **Cajero**, **Almacenista**, **Supervisor** = predefinidos, editables en permisos, no eliminables.
- **Roles personalizados** = creados por el Propietario, editables y eliminables si no tienen cuentas.

### 1.3. Identificadores estables

| Entidad                  | Identificador | Regla                                                                             |
| ------------------------ | ------------- | --------------------------------------------------------------------------------- |
| Sucursal                 | `SUC-XXX`     | Autogenerado, obligatorio, inmutable, secuencial por negocio.                     |
| Empleado                 | `EMP-XXX`     | Autogenerado, obligatorio, inmutable, secuencial por negocio. Nunca se reutiliza. |
| Producto                 | `PROD-XXX`    | Idem.                                                                             |
| Categoría de producto    | `CAT-XXX`     | Idem.                                                                             |
| Movimiento de inventario | `MOV-XXX`     | Idem.                                                                             |
| Transferencia            | `TRF-XXX`     | Idem.                                                                             |
| Venta                    | `VTA-XXX`     | Idem.                                                                             |
| Devolución               | `DEV-XXX`     | Idem.                                                                             |
| Sesión de caja           | `CAJ-XXX`     | Idem.                                                                             |
| Movimiento de caja       | `MOVC-XXX`    | Idem.                                                                             |
| Ingreso manual           | `ING-XXX`     | Idem.                                                                             |
| Gasto                    | `GAS-XXX`     | Idem.                                                                             |
| Categoría financiera     | `CATF-XXX`    | Idem.                                                                             |
| Método de pago           | `MP-XXX`      | Idem.                                                                             |
| Auditoría                | `AUD-XXX`     | Idem.                                                                             |
| Notificación             | `NOT-XXX`     | Interno, no visible en listado.                                                   |
| Exportación              | `EXP-XXX`     | Idem.                                                                             |

**Regla general:** el nombre es dato de presentación; el código es el identificador real. En selectores, reportes, auditoría y comprobantes siempre se incluye el código.

### 1.4. Tokens y sesiones

| Token                                  | Uso                                   | Regla                                                                                          | Tiempo |
| -------------------------------------- | ------------------------------------- | ---------------------------------------------------------------------------------------------- | ------ |
| Verificación de correo                 | Confirmar control del correo          | Un solo uso, expiración propia.                                                                | 24 h   |
| Recuperación de contraseña             | Restablecer contraseña                | Un solo uso, expiración propia. Independiente del de verificación.                             | 2 h    |
| Invitación de empleado                 | Aceptar invitación y crear contraseña | Un solo uso, expiración propia. Independiente de los demás.                                    | 72 h   |
| OTP de login / vinculación de teléfono | Acceso sin contraseña o vinculación   | Un solo uso, expiración propia.                                                                | 5 min  |
| Contraseña temporal                    | Primer acceso de empleado             | Expira en 7 días o al primer inicio de sesión, lo que ocurra primero. Se muestra una sola vez. | 7 días |

**Reglas comunes:**

- Los enlaces de verificación, recuperación e invitación **no comparten tokens**.

- Tras restablecer contraseña se invalidan enlaces anteriores y se revocan sesiones activas.

- Mensajes de recuperación siempre genéricos.

- **Una cuenta tiene una sola sesión activa.** Un segundo inicio de sesión revoca el anterior. La revocación invalida el acceso, pero **no cierra la caja** ni cancela la operación en curso (ver §2.4 y §2.6).

- **Límite de 5 intentos fallidos** de login u OTP. Al quinto intento la cuenta se bloquea y requiere **desbloqueo administrativo**; no existe desbloqueo automático por tiempo (ver §2.8).

- **Política de contraseña:** mínimo 8 caracteres, al menos 1 mayúscula y 1 número. No se exigen símbolos especiales (ver §2.9).

### 1.5. Sucursal activa y caja

- Empleado con **1 sucursal asignada**: sucursal implícita.

- Empleado con **2+ sucursales asignadas**: debe seleccionar **sucursal activa** al iniciar sesión (AUTH-13).

- Empleado con **0 sucursales asignadas** en negocio multisucursal: puede consultar, pero no operar POS / Caja / Inventario.

- **Una sola caja abierta por empleado**, en cualquier sucursal.

- Cambio de sucursal activa permitido **solo sin caja abierta y sin operaciones en curso**.

- Propietario: acceso a todas las sucursales; su selector es **filtro de consulta**, no contexto operativo.

### 1.6. Modo del negocio — dos flags persistentes

| `sucursalesMultiples` | `empleadosRegistrados` | Etiqueta visible           |
| --------------------- | ---------------------- | -------------------------- |
| No                    | No                     | Independiente              |
| Sí                    | No                     | Con sucursales             |
| No                    | Sí                     | Con empleados              |
| Sí                    | Sí                     | Con sucursales y empleados |

**Transiciones cerradas:**

- Crear la **segunda sucursal** activa `sucursalesMultiples` y muestra toast.
- Crear el **primer empleado** activa `empleadosRegistrados` y muestra toast.
- Los flags **no se revierten automáticamente** al archivar. El cambio manual desde Configuración solo se permite si las condiciones lo admiten.
- Con 2+ sucursales no se puede volver a "Independiente" sin archivar sucursales primero.
- Todo negocio nace con una **sucursal implícita (`SUC-001`)** —creada al configurar la cuenta (INICIO-01)—, también en modo Independiente (trabajo solo): POS, Caja e Inventario siempre operan sobre una sucursal.

### 1.7. Distinción ingreso comercial vs. flujo de efectivo

Regla transversal que atraviesa POS, Caja, Finanzas y Reportes:

- **Ingreso comercial**: venta confirmada. Afecta resultado (ingresos, CMV, utilidad).
- **Flujo de efectivo**: movimiento de caja. Afecta efectivo físico.
- Una venta con tarjeta genera **ingreso comercial** pero **no** flujo de efectivo.
- Una venta en efectivo genera **ambos**.
- **Nunca se suman** en indicadores ni reportes.

### 1.8. Alcance por tipo de usuario: Administrador y Usuario común

**Punto de partida.** Las secciones §2 a §13 describen el sistema desde el contexto del **Administrador** (Propietario): configuración, supervisión, reglas transversales y operación con permisos totales. Esa es su especificación vigente y no se modifica en esta versión.

**Nueva etapa.** Esta versión abre la especificación del **Usuario común**: el usuario que no es el Propietario del negocio y que opera el sistema con las capacidades que le asignen su rol y sus permisos. En el modelo actual corresponde a empleados con cuenta (Cajero, Almacenista, Supervisor o roles personalizados). El sistema de roles no se redefine aquí: sigue rigiéndose por §1.2 y EMP-06. La versión 2.2 cierra las decisiones de esta etapa (Categoría G), sin cambiar la separación conceptual entre perfiles.

**Reglas de alcance:**

- Las vistas, permisos y experiencias del Administrador y del Usuario común se especifican por separado.
- Ninguna capacidad del Administrador se presume disponible para el Usuario común, ni al contrario.
- Las secciones del Administrador no se adaptan retrospectivamente al Usuario común.
- Cada vista del Usuario común debe declarar su rol, sus permisos y sus límites antes de considerarse especificada.
- Lo que aún no esté definido se registra como pendiente de especificación (§16.7); no se resuelve por analogía.

**Diferencias de contexto entre perfiles:**

| Aspecto | Administrador (Propietario) | Usuario común |
|---|---|---|
| Configuración del negocio | Definido en §13 (CONF-01 a CONF-11). | Pendiente de especificación; no se presume acceso. |
| Gestión de empleados, roles y cuentas | Definido en §5 (EMP-01 a EMP-12). | Pendiente de especificación. |
| Operación de POS | Definido en §8. | Parcialmente definido: el cajero opera el POS con sesión y caja abierta (§8.2). Faltan vistas y límites propios. |
| Operación de caja | Definido en §9. | Parcialmente definido: apertura, movimientos y cierre de la caja propia (§9.2). Faltan flujos de consulta y restricciones por rol. |
| Inventario | Definido en §7. | Pendiente de especificación para el rol Almacenista. |
| Reportes y exportaciones | Definido en §12. | Pendiente de especificación; el alcance por rol no está cerrado. |
| Notificaciones | Definido en §11. | Parcialmente definido: cada usuario ve solo las notificaciones de sus sucursales (§11.2). |
| Personalización de widgets y filtros de fecha | Definido en §3.5 y §3.6 (solo Administrador: W6). | No disponible en este MVP: el Usuario común no puede modificar su interfaz (§3.5). Los filtros Hoy / Semana / Mes aplican acotados a la sucursal activa (§3.6, §3.9). |
| Tour de primer uso | Definido en §3.7. Aplica a todo tipo de Usuario; es opcional y se asocia al Usuario, no al dispositivo. | Igual: aplica al Usuario común; es opcional y se asocia al Usuario (§3.7, secuencia por rol). |

**Estado de especificación por módulo:**

| Módulo | Vistas del Usuario común | Estado |
|---|---|---|
| 00 Autenticación y acceso | Login de empleado, OTP, primer acceso, PIN de desbloqueo, perfil propio (AUTH-06) | Parcial (§2). Perfil propio definido en v2.2 (G12); faltan flujos de recuperación propios del Usuario común. |
| 01 Inicio | Dashboard del Usuario común | Definido en v2.2: vistas fijas por rol (§3.9, INICIO-09). |
| 02 Sucursales | Consulta de sucursales asignadas | Lineamientos v2.2; diseño por módulo pendiente. |
| 03 Empleados | Perfil propio y datos de contacto | Definido en v2.2 (G12): identificación en lectura (AUTH-06). |
| 04 Productos | Consulta del catálogo | Lineamientos v2.2; diseño por módulo pendiente. |
| 05 Inventario | Movimientos y transferencias del Almacenista | Lineamientos v2.2; diseño por módulo pendiente. |
| 06 POS | Terminal de venta y operaciones del cajero | Parcial (§8). |
| 07 Caja | Apertura, movimientos y cierre de la caja propia | Parcial (§9). |
| 08 Finanzas | Acceso y límites por rol | Lineamientos v2.2; diseño por módulo pendiente. |
| 09 Notificaciones | Centro y preferencias del Usuario común | Parcial (§11). |
| 10 Reportes | Consulta y exportación por rol | Definido en v2.2 (G11): acotado a la sucursal activa; `report.export` para XLSX/CSV. |
| 11 Configuración | Acceso del Usuario común | Pendiente; se presume restringido salvo definición expresa. |

**Decisiones G10–G12 (v2.2):**

1. **Simplificación de formularios:** en las pantallas asignadas a cajeros y operadores se excluyen los campos de costo de adquisición, márgenes de utilidad y parámetros de configuración global.
2. **Acciones contextuales restringidas:** eliminar registros, anular gastos o modificar precios permanecen ocultos salvo que la cuenta posea clave de autorización o rol de supervisión.
3. **Estados vacíos claros:** sin sucursales o cajas asignadas, las pantallas muestran estados informativos con instrucciones explícitas para contactar al Administrador del negocio.
4. **Exportación restringida por sucursal:** el Usuario común solo consulta y exporta movimientos de su sucursal activa; XLSX y CSV exigen el permiso explícito `report.export` (G11, Módulo 10).
5. **Perfil propio (AUTH-06):** identificación en lectura (nombre, código inmutable `EMP-XXX`, rol, sucursales autorizadas); gestión del PIN de 6 dígitos (AUTH-15); teléfono vinculado para OTP; preferencias de accesibilidad (movimiento reducido) y acceso directo al reinicio del tour (G12).

**Criterios para las próximas especificaciones:**

1. Cada vista declara el rol que la utiliza y los permisos que exige.
2. No se reutilizan pantallas del Administrador por analogía: se especifican o se declaran equivalentes de forma explícita.
3. Se documentan estados vacíos, errores, restricciones y acciones no permitidas.
4. Lo que no esté definido se registra en §16.7 en lugar de resolverse por inferencia.
5. Se conserva la terminología del documento: identificadores estables y referenciación por código + nombre.

**Orden propuesto para la nueva etapa:**

1. Dashboard del Usuario común (resuelve B7).
2. Consolidación del POS del cajero sobre lo ya definido en §8.
3. Consolidación de Caja del cajero sobre lo ya definido en §9.
4. Inventario del Almacenista.
5. Perfil, notificaciones y consultas del Usuario común.

El orden es una recomendación de trabajo, no una dependencia funcional aprobada.

---

## §2. Módulo 00 — Autenticación y acceso

### 2.1. Catálogo de pantallas

| ID       | Pantalla                                 | Tipo                           | Propósito                                                                                             |
| -------- | ---------------------------------------- | ------------------------------ | ----------------------------------------------------------------------------------------------------- |
| AUTH-R01 | Creación de cuenta                       | Pantalla                       | Registro del Propietario/negocio.                                                                     |
| AUTH-R02 | Verificación de cuenta                   | Pantalla                       | Confirmar correo mediante enlace.                                                                     |
| AUTH-01  | Inicio de sesión                         | Pantalla                       | Acceso del Propietario por correo. Incluye enlace **"Soy Empleado"**.                                 |
| AUTH-02  | Recuperar cuenta                         | Pantalla                       | Solicitar recuperación por correo.                                                                    |
| AUTH-03  | Recuperación enviada                     | Pantalla                       | Confirmación genérica.                                                                                |
| AUTH-04  | Restablecer contraseña                   | Pantalla                       | Definir nueva contraseña desde enlace.                                                                |
| AUTH-05  | Contraseña restablecida                  | Pantalla                       | Confirmación y acceso a login.                                                                        |
| AUTH-06  | Mi perfil                                | Pantalla                       | Datos del Propietario; para empleados, **teléfono vinculado, PIN, datos de identificación y accesibilidad**. El historial de accesos no se muestra en AUTH-06: permanece en EMP-05 (EMP-11). |
| AUTH-07  | Soy Empleado — Inicio de sesión          | Pantalla                       | Login con código `EMP-XXX` + contraseña; derivación a OTP.                                            |
| AUTH-08  | Soy Empleado — Verificación por teléfono | Pantalla                       | Ingreso de OTP.                                                                                       |
| AUTH-09  | Soy Empleado — Configuración de acceso   | Pantalla                       | Primer acceso: vincular teléfono o crear contraseña.                                                  |
| AUTH-10  | Soy Empleado — Vincular teléfono         | Pantalla                       | Verificación de teléfono con OTP.                                                                     |
| AUTH-11  | Soy Empleado — Establecer contraseña     | Pantalla                       | Definir contraseña personal.                                                                          |
| AUTH-12  | Soy Empleado — Aceptar invitación        | Pantalla                       | Aceptar invitación por correo y establecer contraseña.                                                |
| AUTH-13  | Selección de sucursal activa             | Pantalla / paso                | Obligatorio para empleados con 2+ sucursales.                                                         |
| AUTH-14  | Recuperación de caja pendiente           | Pantalla / paso                | Detecta una caja huérfana al iniciar sesión y ofrece recuperarla, arquearla o solicitar intervención. |
| AUTH-15  | PIN de acceso rápido                     | Sección dentro de AUTH-06      | Alta, cambio y estado del PIN personal para desbloquear terminales POS.                               |
| AUTH-16  | Terminal POS bloqueada                   | Pantalla de bloqueo            | Sustituye la interfaz del POS tras el tiempo de inactividad; se desbloquea con PIN.                   |
| AUTH-17  | Sesión revocada durante una operación    | Pantalla de bloqueo contextual | Informa que la sesión terminó, confirma que la venta está protegida y solicita reautenticación.       |

### 2.2. Decisiones cerradas clave

- Login del Propietario: correo + contraseña.
- Login del empleado: **siempre código `EMP-XXX` + contraseña o OTP**. El correo no es identificador de login.
- Dos vías de creación de cuenta para empleado: **invitación por correo** y **credenciales en persona**. SMS de invitación pospuesto.
- La contraseña temporal nunca sobrevive al primer inicio de sesión: se reemplaza por vinculación de teléfono o contraseña personal.
- Recuperación sin teléfono vinculado **siempre requiere al administrador**.
- El administrador puede reasignar el teléfono vinculado sin OTP, con advertencia y auditoría.
- Teléfono compartido entre empleados: bloqueado en flujo autónomo; permitido solo por el administrador con auditoría.
- El Propietario no usa "Soy Empleado".
- Una sola sesión activa por empleado (revoca la anterior). La revocación afecta al acceso, no a la caja ni a la venta en curso.
- AUTH-13 se ejecuta tras el login si el empleado tiene 2+ sucursales.
- **La caja pertenece al empleado, no a la sesión.** Una caja puede sobrevivir a la sesión que la abrió.
- Al iniciar sesión, si el empleado tiene una caja abierta sin sesión activa, el sistema interrumpe el acceso normal y presenta AUTH-14.
- El bloqueo de una terminal POS por inactividad **no cierra la sesión** ni la caja: solo bloquea la interfaz.
- El PIN de acceso rápido **no sirve para iniciar sesión** ni para recuperar una sesión revocada; solo desbloquea una sesión vigente en una terminal registrada.
- "Recordar dispositivo" no está disponible para cuentas de empleados en terminales POS compartidas. El registro de la terminal sí está permitido.
- El desbloqueo de una cuenta bloqueada es **siempre administrativo** y queda auditado.

### 2.3. Dependencias con otros módulos

| Módulo            | Dependencia                                                                                                                                 |
| ----------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| 01 Inicio         | Tras login, redirige al dashboard según estado (`pending_config`, `pending_first_sale`, `operational`).                                     |
| 03 Empleados      | AUTH-07 a AUTH-14 son dependencia directa del módulo. El estado de cuenta se administra desde EMP-05.                                       |
| 06 POS            | Requiere sesión autenticada, sucursal activa y caja abierta. Si la sesión se revoca, el POS entra en el modo de operación protegida (§2.6). |
| 07 Caja           | Requiere sesión y sucursal activa. Una caja puede quedar huérfana y sigue el ciclo de §2.5.                                                 |
| 09 Notificaciones | Emite eventos de cuenta bloqueada, caja huérfana, intervención requerida y operación pendiente de recuperación.                             |
| 11 Configuración  | Los parámetros de seguridad (longitud, bloqueo, expiración, inactividad de POS, PIN) se aplican aquí.                                       |

### 2.4. Sesión única y revocación

Una cuenta tiene una sola sesión activa. Un segundo inicio de sesión invalida el anterior. Esta regla es de **acceso**, no de **operación**: la sesión puede terminar sin que la caja ni la venta en curso terminen con ella.

**Qué invalida una sesión**

| Situación | Efecto sobre la sesión | Efecto sobre la caja | Efecto sobre la operación |
|---|---|---|---|
| Cierre de sesión voluntario | Termina | Se bloquea si hay caja abierta: el empleado debe cerrarla o solicitar intervención | Se preserva como operación pendiente si hay una venta en curso |
| Inicio de sesión en otro dispositivo | Se revoca de inmediato | Pasa a **huérfana** | Se preserva y se bloquea (§2.6) |
| Cierre forzado por el Propietario | Se revoca de inmediato | Pasa a **huérfana** | Se preserva y se bloquea (§2.6) |
| Restablecimiento de contraseña | Se revocan todas las sesiones | Pasa a **huérfana** | Se preserva y se bloquea (§2.6) |
| Cuenta deshabilitada por el Administrador | Se revocan todas las sesiones | Pasa a **huérfana** | Se preserva y se bloquea (§2.6) |
| Cuenta bloqueada por 5 intentos fallidos | La sesión vigente continúa; se impiden nuevos accesos y el PIN | Sin cambio | Sin cambio |

**Reglas de la sesión**

| ID | Regla |
|---|---|
| S1 | Una cuenta no puede mantener dos sesiones activas al mismo tiempo. |
| S2 | La revocación invalida todos los tokens de la sesión anterior de forma inmediata. |
| S3 | La revocación no elimina, cierra ni modifica la caja abierta. |
| S4 | La revocación no borra la operación comercial en curso; la deja en estado recuperable. |
| S5 | El cierre de sesión voluntario con caja abierta se bloquea y ofrece cerrar la caja o solicitar intervención. |
| S6 | Toda revocación forzada queda auditada con responsable, fecha, hora y motivo. |

La distinción que sostiene este diseño es simple: la sesión representa **quién puede operar ahora**; la caja y la venta representan **el trabajo que ya está en marcha**. Hacer que el trabajo dependa de la sesión convierte una decisión técnica —revocar un acceso— en una consecuencia contable —cerrar una caja— sin intervención humana.

### 2.5. Caja huérfana: recuperación, vencimiento e intervención

**Estados de la caja**

| Estado | Significado |
|---|---|
| Abierta | La caja opera normalmente con una sesión activa. |
| Huérfana | La sesión terminó, pero la caja sigue abierta. No se permiten nuevas operaciones comerciales desde esa sesión. |
| Requiere intervención | Superó el tiempo máximo de recuperación sin que el empleado volviera. Se notifica al Propietario y se restringen las operaciones hasta su resolución. |
| Pendiente de arqueo | Se inició el procedimiento de cierre, pero falta completar el conteo y la verificación. |
| Cerrada | El arqueo y el cierre se completaron y quedaron registrados. |

**Regla central:** el vencimiento del tiempo de recuperación **no cierra la caja ni altera su saldo**. Solo cambia su estado y dispara el escalamiento. El sistema puede calcular un saldo esperado, pero no puede asumir que ese saldo representa el efectivo físico existente.

**Ciclo temporal propuesto**

| Momento | Estado | Acción del sistema |
|---|---|---|
| La sesión se revoca | Huérfana | Conserva la caja, registra la fecha y hora de desconexión y la marca como no operativa. |
| El empleado vuelve a iniciar sesión | Huérfana | Interrumpe el login y ofrece recuperar la caja, arquearla y cerrarla, o solicitar intervención (AUTH-14). |
| Primeras 2 horas | Huérfana | Se permite recuperar sin escalamiento. |
| Después de 2 horas | Huérfana | Se notifica al Propietario. La caja sigue siendo recuperable. |
| Después de 24 horas | Requiere intervención | Se restringen las operaciones y se exige resolución de un usuario autorizado. |
| Después de 48 horas | Requiere intervención | Se escala la incidencia. **No se cierra automáticamente.** |

Los valores 2 / 24 / 48 horas son una **propuesta inicial configurable**, no una regla definitiva. El Propietario podrá ajustarlos desde Configuración según la operación del negocio. Lo que no se configura es la prohibición de cierre automático.

**Pantalla de recuperación (AUTH-14)**

Al detectar una caja pendiente, el sistema no continúa al dashboard. Presenta una pantalla bloqueante con:

- Código y estado de la caja.
- Sucursal y fecha de apertura.
- Última actividad registrada.
- Tres acciones: **Recuperar mi caja**, **Realizar arqueo y cierre**, **Solicitar intervención del propietario**.

Recuperar una caja **no significa abrir una nueva**. Se recupera la misma caja, con su historial completo: fondo inicial, ventas, retiros, ingresos, cancelaciones y devoluciones. Si la caja recibió movimientos mientras el empleado estaba desconectado —por ejemplo, una operación autorizada desde otro mecanismo—, esos movimientos se conservan y se consideran en el arqueo.

**Quién puede hacer qué**

| Operación | Empleado propietario | Propietario del sistema |
|---|---|---|
| Recuperar la caja | Sí | No la recupera operativamente |
| Continuar la operación | Sí, tras reautenticarse | Según permisos |
| Realizar arqueo | Sí | Sí |
| Cerrar la caja propia | Sí | Sí |
| Cerrar la caja de otro empleado | No | Sí, con arqueo por tercero |

**Cierre por tercero**

El cierre de una caja ajena se realiza desde CAJ-10 y exige, como mínimo:

- Identificación del usuario que realiza el cierre.
- Motivo de la intervención.
- Saldo esperado de la caja.
- Conteo físico del efectivo.
- Registro de diferencias.
- Fecha y hora del arqueo.
- Referencia al empleado propietario de la caja.

Así se evita que el Propietario pueda hacer desaparecer una caja pendiente con un solo clic.

**Reglas de la caja huérfana**

| ID | Regla |
|---|---|
| R1 | La revocación o finalización de una sesión no implica el cierre automático de una caja abierta. |
| R2 | Al iniciar sesión, el sistema debe verificar si el empleado tiene una caja abierta sin sesión activa. |
| R3 | Si existe una caja pendiente, el sistema debe ofrecer su recuperación o el procedimiento de cierre correspondiente. |
| R4 | Una caja que supere el tiempo máximo de recuperación pasa a estado de intervención requerida. |
| R5 | El Propietario o un usuario autorizado podrá realizar el arqueo y cierre de una caja perteneciente a otro empleado. |
| R6 | Todo cierre realizado por un tercero debe registrar responsable, motivo y resultado del arqueo. |
| R7 | El vencimiento del tiempo de recuperación no debe cerrar automáticamente la caja ni alterar su saldo. |

**Por qué no se cierra automáticamente**

Un ejemplo lo deja claro: un empleado abre una caja con $2,000, vende $5,000 y pierde la sesión. Si el sistema cerrara la caja 24 horas después, ¿con qué saldo la cierra? ¿Quién verificó el efectivo? ¿Qué ocurre si hay diferencias? El sistema puede calcular un saldo esperado, pero no puede certificar el dinero físico. Cerrar sin conteo sería registrar una verdad contable que nadie comprobó.

### 2.6. Revocación de sesión durante una operación en POS

Cuando un segundo inicio de sesión revoca al cajero mientras está construyendo una venta, la prioridad es **no perder el trabajo** y **no permitir que la sesión revocada siga operando**.

**Tres conceptos separados**

1. **Autenticación:** ¿el empleado sigue autorizado?
2. **Estado de la operación:** ¿qué estaba haciendo antes de perder la sesión?
3. **Estado de la transacción:** ¿la venta llegó a registrarse o todavía estaba en proceso?

**Comportamiento según el momento de la venta**

| Escenario | Estado del cajero | Comportamiento |
|---|---|---|
| A | Construyendo el carrito | Se guarda automáticamente la operación pendiente, se conservan productos, cantidades, descuentos y observaciones, se bloquean nuevas modificaciones y se solicita autenticación para continuar. |
| B | Preparando el pago | Se conserva el carrito y los datos del pago aún no ejecutado, se bloquean modificaciones y se solicita autenticación. No se asume que el pago se realizó. |
| C | Pago en procesamiento | Se impiden nuevas operaciones, no se cancela a ciegas la solicitud enviada, se espera o consulta el resultado y, si es incierto, la venta queda pendiente de conciliación. |

La distinción del escenario C es técnica, no cosmética: revocar una sesión no debe cancelar una transacción que el proveedor de pagos ya aceptó. Si el banco autorizó un cobro y el POS no recibió la respuesta, no se puede asumir que falló. Hay que consultar el resultado con el identificador de la operación y evitar reenviarla como si fuera una venta nueva.

**Experiencia en la terminal**

La terminal muestra una pantalla de bloqueo contextual (AUTH-17), no un modal que pueda cerrarse por accidente. Debe comunicar tres cosas:

1. La sesión dejó de ser válida.
2. La venta está protegida.
3. El cajero puede recuperarla autenticándose de nuevo, si sigue autorizado.

La terminal permanece bloqueada hasta completar una autenticación válida. Tampoco se muestra información sensible si el equipo puede quedar accesible físicamente a otra persona.

**Flujo de recuperación**

1. El servidor invalida la sesión anterior y comunica el evento a la terminal.
2. El POS bloquea las interacciones comerciales y conserva el estado de la venta en el servidor.
3. El cajero se autentica de nuevo.
4. El sistema recupera la venta pendiente y comprueba que no haya sido finalizada, modificada o procesada por otro flujo.
5. Si todo es válido, el cajero continúa desde el punto en que quedó interrumpido.

No basta con que el usuario vuelva a iniciar sesión: también hay que verificar que la operación siga siendo recuperable. Si el empleado inició sesión en otro dispositivo y desde allí ya completó la venta, la terminal anterior no debe permitir finalizarla otra vez.

**Garantías técnicas**

- **Guardado automático:** la operación se persiste durante todo el proceso, no solo al detectar la revocación. Se conservan identificador, empleado propietario, terminal de origen, productos, cantidades, precios, descuentos, impuestos, total, método de pago, estado y fecha de última modificación.
- **Validación en servidor:** precios, descuentos y total se recalculan y validan desde el servidor al recuperar. No se confía en los datos del navegador o de la terminal.
- **Idempotencia:** identificadores únicos de transacción y operaciones idempotentes evitan que un reintento del cobro produzca un segundo cobro.
- **Validación de estado:** antes de finalizar, se comprueba que la venta no esté cerrada, cancelada o conciliada por otro flujo.
- **Separación sesión/operación:** la operación sobrevive a la sesión, pero no hereda sus permisos ni reutiliza tokens revocados.

**Reglas de la operación interrumpida**

| ID | Regla |
|---|---|
| O1 | La revocación de una sesión debe bloquear inmediatamente las nuevas acciones comerciales en la terminal afectada. |
| O2 | El sistema debe preservar automáticamente el estado de la venta en curso. |
| O3 | Una venta no finalizada se conserva como operación pendiente y no se registra como venta completada. |
| O4 | Si existe un pago en procesamiento, el sistema debe determinar su resultado antes de permitir una nueva ejecución. |
| O5 | El POS debe solicitar una nueva autenticación para recuperar la operación. |
| O6 | La recuperación debe validar que el usuario tenga permisos y que la operación siga siendo recuperable. |
| O7 | Una operación finalizada o procesada no puede recuperarse para ejecutarse nuevamente. |
| O8 | Si la operación no puede recuperarse automáticamente, debe permanecer registrada para revisión, sin eliminar información. |

**Si el cajero no regresa**

La venta queda pendiente, pero no indefinidamente sin supervisión:

- El carrito no cobrado puede permanecer como borrador durante un tiempo configurable.
- Un pago pendiente de confirmación no se descarta por vencimiento.
- El Propietario puede consultar las operaciones pendientes de recuperación.
- Un usuario autorizado puede cancelar o resolver una operación, registrando el motivo y conservando el historial.

Este vencimiento es independiente del tiempo de intervención de una caja huérfana. Son dos ciclos de vida distintos, aunque puedan coincidir en el mismo empleado.

### 2.7. Bloqueo de terminal POS por inactividad y PIN de acceso rápido

Para una terminal compartida, obligar a escribir la contraseña completa cada vez que el cajero se ausenta genera fricción innecesaria. Mantener la terminal accesible tampoco es aceptable. La solución es **bloquear la interfaz sin cerrar la sesión ni la caja**, y desbloquear con un PIN personal.

**Ciclo de vida**

1. **Terminal activa:** el empleado trabaja con su sesión y su caja abiertas.
2. **Inactividad:** al cumplirse el tiempo configurado, la interfaz se bloquea (AUTH-16) y oculta la información visible.
3. **Desbloqueo:** el empleado introduce su PIN personal.
4. **Validación:** se comprueba el PIN, que la sesión siga vigente y que el empleado conserve permisos.
5. **Recuperación:** el empleado continúa con la misma sesión y la misma caja.

Los minutos se cuentan desde la **última actividad real del usuario**, no desde la última petición automática al servidor. El movimiento de la sesión a otra pestaña no cuenta como actividad. Una operación financiera en procesamiento debe poder terminar de forma segura aunque la interfaz quede bloqueada.

**Tiempo de inactividad**

| Contexto | Tiempo sugerido |
|---|---|
| Terminal POS compartida | 15 minutos (valor por defecto) |
| Terminal POS con condiciones de uso controladas | 45 minutos (configurable) |

El Propietario puede ajustar el tiempo según las condiciones del establecimiento. El valor conservador es el predeterminado; 45 minutos queda disponible cuando exista una razón operativa.

**PIN de acceso rápido**

El PIN se configura desde AUTH-06 (sección AUTH-15) y se almacena con hash seguro.

| Característica | Regla |
|---|---|
| Longitud | 6 dígitos |
| Personalización | Cada empleado configura el suyo. |
| Unicidad | No puede compartirse entre empleados. |
| Almacenamiento | Hash seguro, nunca texto plano. |
| Intentos fallidos | Máximo 5 intentos consecutivos. |
| Bloqueo | Bloqueo temporal y escalamiento ante intentos repetidos. |
| Recuperación | Requiere contraseña completa o procedimiento autorizado. |
| Alcance | Solo desbloquea una sesión vigente en una terminal registrada. |

Se eligen 6 dígitos porque un PIN de 4 tiene 10,000 combinaciones y uno de 6 tiene 1,000,000. En una terminal compartida, donde alguien puede observar los movimientos del empleado, conviene elevar esa barrera. El PIN **nunca permite iniciar sesión por sí solo**.

**Qué conserva el bloqueo**

| Elemento | Comportamiento |
|---|---|
| Sesión | Permanece activa. |
| Caja | Permanece abierta. |
| Carrito | Se conserva. |
| Ventas registradas | Permanecen intactas. |
| Permisos | Sujetos a la vigencia de la sesión. |
| Interfaz POS | Bloqueada. |

Si la sesión fue revocada mientras la terminal estaba bloqueada, el PIN deja de ser válido para desbloquearla. En ese caso se aplica §2.6 y se exige una nueva autenticación.

**Recordar dispositivo vs. registrar terminal**

| Concepto | Decisión |
|---|---|
| Recordar dispositivo (omitir pasos de autenticación en accesos futuros) | No permitido para cuentas de empleados en terminales POS compartidas. |
| Registrar terminal POS (identificar el equipo como autorizado del establecimiento) | Permitido. |

La terminal registrada no puede omitir los mecanismos de autenticación ni el bloqueo de los empleados. Así, la comodidad de un empleado no compromete la seguridad de quienes usan después la misma terminal.

**Reglas del bloqueo y del PIN**

| ID | Regla |
|---|---|
| B9.1 | Las terminales POS deben bloquearse automáticamente después de un periodo configurable de inactividad. |
| B9.2 | El bloqueo no debe cerrar la sesión ni modificar el estado de una caja abierta. |
| B9.3 | El desbloqueo debe permitir utilizar un PIN personal previamente configurado por el empleado. |
| B9.4 | El PIN debe estar vinculado al empleado y a una sesión vigente en la terminal. |
| B9.5 | Los intentos fallidos de desbloqueo deben estar limitados y sujetos a mecanismos de protección. |
| B9.6 | Si la sesión fue revocada durante el bloqueo, el PIN no permitirá recuperarla. |
| B10.1 | La opción "Recordar dispositivo" no estará disponible para cuentas de empleados en terminales POS compartidas. |
| B10.2 | El registro y autorización de terminales POS físicas sí están permitidos. |
| B10.3 | La terminal registrada no podrá omitir los mecanismos de autenticación y bloqueo de los empleados. |

**Tres mecanismos con responsabilidades distintas**

| Mecanismo | Protege | Se resuelve con |
|---|---|---|
| Bloqueo por inactividad | La terminal cuando el empleado se ausenta temporalmente. | PIN de acceso rápido. |
| Revocación de sesión | El sistema cuando la sesión deja de estar autorizada. | Nueva autenticación. |
| Caja huérfana | La integridad de la operación comercial cuando el empleado deja de tener sesión. | Recuperación, arqueo e intervención. |

### 2.8. Estado de cuenta del empleado y desbloqueo administrativo

El Administrador no solo gestiona empleados como entidades del negocio: también supervisa el estado de acceso de sus cuentas. Conviene separar dos dimensiones que suelen confundirse:

- **Gestión del empleado:** datos personales, puesto, permisos, asignación y estado laboral.
- **Gestión de la cuenta:** autenticación, bloqueos, sesiones, credenciales y disponibilidad de acceso.

Un empleado puede seguir activo en el negocio mientras su cuenta está bloqueada por seguridad.

**Comportamiento tras 5 intentos fallidos**

1. El sistema contabiliza los intentos consecutivos.
2. Al quinto intento fallido, la cuenta se bloquea y se genera un evento de seguridad.
3. Se notifica al Administrador indicando qué cuenta se bloqueó y cuándo.
4. El Administrador consulta el estado de la cuenta y puede ejecutar el desbloqueo manual.
5. El desbloqueo queda registrado con responsable, fecha y hora.

**Decisión sobre los 15 minutos:** el bloqueo es **administrativo**, no temporal. La cuenta no se desbloquea sola al cumplirse 15 minutos; permanece bloqueada hasta que un Administrador autorizado intervenga. El Administrador puede desbloquear de inmediato una vez verificada la situación. La espera de 15 minutos no protege nada: un atacante podría simplemente esperar y volver a intentar. Lo que protege es la intervención humana registrada.

**Contenido de EMP-05 — Gestión del empleado**

| Pestaña | Contenido |
|---|---|
| Información del empleado | Datos personales, puesto, asignación y estado laboral. |
| Estado de cuenta | Estado de acceso, intentos fallidos, último acceso exitoso, sesiones activas y estado del PIN. |
| Gestión de sesiones | Sesiones activas, terminales asociadas y revocaciones. |
| Historial de seguridad | Bloqueos, desbloqueos, cambios de contraseña, cambios de PIN y eventos relevantes. |

**Acciones administrativas**

| Acción | Propósito |
|---|---|
| Desbloquear cuenta | Restablecer el acceso después de verificar el incidente. |
| Deshabilitar cuenta | Impedir nuevos accesos por motivos administrativos. |
| Habilitar cuenta | Recuperar una cuenta previamente deshabilitada. |
| Revocar sesiones | Finalizar las sesiones activas del empleado. |
| Solicitar cambio de contraseña | Exigir nuevas credenciales en el siguiente acceso. |
| Restablecer PIN rápido | Permitir configurar de nuevo el mecanismo de desbloqueo POS. |
| Consultar historial | Revisar los eventos de seguridad de la cuenta. |

No todas las acciones tienen que existir en la primera versión, pero sí conviene reconocerlas como parte de la capacidad de administración de cuentas.

**Precauciones**

- Desbloquear una cuenta no restaura sesiones revocadas.
- Desbloquear una cuenta no modifica cajas abiertas ni operaciones pendientes.
- Deshabilitar una cuenta revoca sus sesiones y deja su caja en estado huérfano, sujeto a §2.5.
- Ningún empleado puede desbloquear su propia cuenta.

**Reglas del bloqueo administrativo**

| ID | Regla |
|---|---|
| C4.1 | Después de cinco intentos fallidos consecutivos, la cuenta del empleado será bloqueada. |
| C4.2 | El bloqueo generará una notificación dirigida al Administrador. |
| C4.3 | Una cuenta bloqueada no podrá iniciar nuevas sesiones ni autenticarse mediante PIN rápido. |
| C4.4 | El desbloqueo requerirá una acción explícita de un Administrador autorizado. |
| C4.5 | El desbloqueo deberá quedar registrado en el historial de seguridad, incluyendo responsable, fecha y hora. |
| C4.6 | El Administrador deberá disponer de una vista del estado de cuenta de cada empleado. |
| C4.7 | La gestión del estado de cuenta será independiente del estado laboral del empleado. |
| C4.8 | El desbloqueo no restaurará sesiones previamente revocadas ni alterará operaciones comerciales pendientes. |

**Cuatro entidades con responsabilidades independientes**

| Entidad | Representa |
|---|---|
| Empleado | La persona dentro del negocio. |
| Cuenta | Su identidad y capacidad de acceso al sistema. |
| Sesión | Una autorización temporal para operar. |
| Terminal | El dispositivo desde el que se opera. |

Esta separación evita conclusiones erróneas: un empleado no está inactivo porque su cuenta esté bloqueada, y desbloquear una cuenta no debe recuperar automáticamente sesiones anteriores.

### 2.9. Política de contraseñas y expiración de tokens

**Contraseñas (C1)**

| Requisito | Regla |
|---|---|
| Longitud mínima | 8 caracteres |
| Mayúsculas | Al menos 1 |
| Números | Al menos 1 |
| Símbolos especiales | No obligatorios |
| Validación | En el servidor; la interfaz muestra los requisitos antes de enviar |

No se exigen símbolos especiales para facilitar el ingreso rápido en POS. La política se aplica tanto al Propietario como a los empleados y se configura en CONF-04.

**Expiración de tokens (C2)**

| Token | Vigencia |
|---|---|
| Verificación de correo | 24 horas |
| Recuperación de contraseña | 2 horas |
| Invitación de empleado | 72 horas |
| OTP de login o vinculación | 5 minutos |
| Contraseña temporal | 7 días o primer inicio de sesión |

**Reglas de vigencia**

- Cada token es de un solo uso y de vigencia independiente.
- Un token vencido no se reutiliza: se solicita uno nuevo.
- Al restablecer la contraseña se invalidan los enlaces anteriores y se revocan las sesiones activas.
- Los mensajes de recuperación son siempre genéricos para no revelar si un correo existe.

### 2.10. Pendientes específicos del módulo

Los conflictos E4, E14, E15 y los pendientes B9, B10, C1, C2, C3, C4 y B8 quedan cerrados (v2.0 a v2.3). Permanecen abiertos:

- Decidir si se implementa **biometría** en aplicación móvil (futuro).
- Definir la **contingencia cuando no hay Administrador disponible** para desbloquear una cuenta bloqueada.
- Definir si el desbloqueo de cuentas puede **delegarse** temporalmente a otro rol.
- Validar con operación real los **tiempos de caja huérfana** (2 / 24 / 48 horas) antes de fijarlos como definitivos.
- Definir la **rotación o expiración del PIN** de acceso rápido.
- Definir la **conciliación de pagos inciertos** cuando la pasarela no responde (depende de la integración de pagos).
- Definir a quién **escala** una caja en intervención cuando el negocio tiene un solo Propietario.
- Definir si el Propietario puede **reasignar una caja huérfana** a otro empleado o solo cerrarla por tercero.
- Definir el **tiempo máximo de una venta pendiente de recuperación** antes de requerir resolución administrativa.

---

## §3. Módulo 01 — Inicio

### 3.1. Catálogo de pantallas

| ID | Pantalla | Tipo | Experiencia |
|---|---|---|---|
| INICIO-01 | Bienvenida y configuración | Pantalla | Bienvenida (estado `pending_config`). |
| INICIO-02 | Dashboard de primeros pasos | Pantalla | Bienvenida (estado `pending_first_sale`). |
| INICIO-03 | Dashboard operativo | Pantalla | Habitual (estado `operational`). |
| INICIO-04 | Dashboard operativo — variante multiusuario | Variante de INICIO-03 | Habitual (2+ sucursales). |
| INICIO-05 | Selector de sucursal | Overlay | Habitual (Propietario). |
| INICIO-06 | Actividad reciente | Panel expandible | Habitual. |
| INICIO-07 | Tour de primer uso | Overlay guiado | Bienvenida e incorporación (`pending_config` / `pending_first_sale`). |
| INICIO-08 | Dashboard operativo — modo edición de widgets | Variante de INICIO-03 | Habitual (personalización). |
| INICIO-09 | Dashboard del Usuario común — vistas fijas por rol | Pantalla con variantes por rol (Cajero, Almacenista, Supervisor) | Habitual (Usuario común). |

### 3.2. Decisiones cerradas clave

- **Dos experiencias**: bienvenida (INICIO-01/02/07) y habitual (INICIO-03/04/05/06/08/09).

- **El dashboard nunca se muestra vacío**: o guía de primeros pasos, o resumen operativo.

- INICIO-01 recoge nombre del negocio, moneda y modo declarado. **Decisión adoptada: «Omitir por ahora» aplica valores por defecto: nombre = «Mi negocio», moneda detectada por la zona y modo Independiente («Trabajo solo»). Al crearse el negocio —tanto al pulsar «Omitir por ahora» como «Guardar y continuar»— se asigna una sucursal implícita (`SUC-001`) como contexto operativo inicial; no se crean empleados ni sucursales adicionales en esta pantalla.**

- La transición de bienvenida a habitual ocurre al registrar la **primera venta** (o al ocultar la guía).

- El dashboard operativo prioriza **estado de caja** y **acción** sobre análisis.

- Sin gráficos en el dashboard; los gráficos viven en Reportes y Finanzas.

- El bloque "Requiere tu atención" se alimenta del motor de notificaciones (prioridad Alta).

- El modo del negocio determina qué bloques aparecen (selector de sucursal, comparativa, etc.).

- **La disposición de los widgets es personalizable** por el Administrador (Propietario): se pueden reorganizar, ocultar o eliminar los indicadores existentes, sin crear indicadores nuevos. El Usuario común no puede modificar la interfaz en este MVP (§3.5).

- El dashboard operativo incorpora **vistas de Hoy, Semana y Mes**, que recalculan los indicadores según el rango elegido (§3.6).

- El **tour de primer uso** es un recorrido guiado de incorporación que acompaña la configuración inicial y las primeras acciones reales del Usuario. El tour es **opcional**, aplica a **todo tipo de Usuario** y se asocia al **Usuario**, no al dispositivo (§3.7).

- La celebración de la primera venta **se cierra automáticamente a los 5 segundos**, puede omitirse antes y no interrumpe el flujo de trabajo (§3.8).

- El dashboard del **Usuario común** adopta **vistas fijas por rol** (Cajero, Almacenista, Supervisor): layout estandarizado, sin edición; los roles personalizados componen widgets según permisos de lectura (§3.9).

- El rango temporal por defecto es **Hoy**; "Semana" y "Mes" corresponden a **periodos calendario** (lunes en curso y día 1 en curso), no a ventanas móviles (§3.6).

### 3.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 00 AUTH | Recibe al usuario tras login y decide qué experiencia mostrar. |
| 02 Sucursales | Si hay 2+ sucursales, INICIO-03 se enriquece con selector y comparativa. |
| 03 Empleados | Si el modo es Con empleados o superior, aparece el bloque de actividad de empleados. El tour enlaza el alta del primer empleado (§3.7). |
| 04 Productos | El tour enlaza el alta del primer producto (§3.7). |
| 05 Inventario | Alimenta alertas de bajo stock y agotados. |
| 06 POS | Alimenta ventas del día y transacciones. El tour enlaza el registro de la primera venta (§3.7). |
| 07 Caja | Alimenta el estado de caja, incluidas las cajas huérfanas y las que requieren intervención. |
| 08 Finanzas | Alimenta ingresos vs. gastos y utilidad bruta. |
| 09 Notificaciones | El bloque "Requiere tu atención" consume notificaciones de prioridad Alta. |

### 3.4. Pendientes específicos del módulo

Los pendientes abiertos en la versión 2.1 quedaron cerrados en la versión 2.2 (G1 a G12): dashboard del Usuario común por rol (§3.9), sincronización y presets de widgets (§3.5), restauración de widgets eliminados (§3.5), semántica de "Semana" y "Mes" y rango por defecto (§3.6), secuencia y mecanismos del tour (§3.7) y comportamiento con movimiento reducido (§3.8).

No quedan pendientes específicos abiertos en este módulo. Los pendientes transversales se registran en §16.

### 3.5. Personalización de widgets

El dashboard operativo permite que el Administrador (Propietario) adapte la disposición de los widgets de indicadores. La personalización es de **presentación**: cambia el orden, la distribución y la visibilidad, no los datos ni los permisos.

**Alcance (MVP)**

- Solo el **Administrador (Propietario)** puede modificar la interfaz: reordenar, ocultar y eliminar widgets.
- El **Usuario común no puede modificar su interfaz en este MVP**: no puede reordenar, ocultar ni eliminar widgets.

**Qué permite**

- Reorganizar la posición de los widgets de indicadores existentes.
- Adaptar la distribución del dashboard a las preferencias del usuario.
- **Ocultar** widgets de la vista del dashboard.
- **Eliminar** widgets de la vista del dashboard (solo los widgets opcionales, §Clasificación).
- Conservar la disposición elegida para futuras sesiones, en cualquier terminal o navegador (persistencia en la base de datos asociada a la cuenta).

**Qué no permite**

- Crear indicadores nuevos.
- Cambiar el conjunto de indicadores disponible ni su origen de datos.
- Modificar filtros, permisos o reglas de negocio.
- Eliminar widgets críticos del sistema (§Clasificación).

**Clasificación de widgets (v2.2)**

*Críticos del sistema (solo ocultables):*

- **Estado de Caja Activa.**
- **Requiere tu Atención / Alertas Altas.**

Si el Administrador intenta eliminar un widget crítico en el modo de edición (INICIO-08), el sistema convierte automáticamente la acción en un **ocultamiento**: emite un aviso de confirmación y el widget permanece en los componentes recuperables. Los widgets críticos garantizan la continuidad de la supervisión operacional (cajas huérfanas e incidencias).

*Opcionales de indicadores (ocultables y eliminables):*

- **Ventas del Día.**
- **Comparativa entre Sucursales.**
- **Top Productos Más Vendidos.**
- **Acceso Rápido a Operaciones.**

**Restauración de widgets (INICIO-08)**

La pantalla de edición dispone de un **drawer lateral de administración de widgets** con dos pestañas:

- **Ocultos:** listado con conmutador (toggle) de visibilidad.
- **Eliminados:** listado con botón **"Restaurar a la vista"**; el widget reaparece en la posición inferior del cuadrante del dashboard en estado visible.

El drawer incluye el botón **"Restablecer disposición predeterminada"**, que solicita confirmación y devuelve la distribución al estado inicial de fábrica definido por el sistema.

**Reglas**

| ID | Regla |
|---|---|
| W1 | El dashboard operativo permite reorganizar, ocultar y eliminar la disposición de los widgets de indicadores existentes. |
| W2 | La personalización no crea indicadores nuevos ni altera el conjunto de datos disponible. |
| W3 | La personalización no modifica permisos, filtros ni reglas de negocio. |
| W4 | La disposición personalizada se persiste en la base de datos asociada a la cuenta del usuario y se recupera al iniciar sesión en cualquier terminal POS o navegador. |
| W5 | El dashboard mantiene una disposición predeterminada para quien no haya personalizado la vista. |
| W6 | La personalización está disponible solo para el Administrador (Propietario); el Usuario común no puede modificar su interfaz en este MVP. |
| W7 | Los widgets críticos (Estado de Caja Activa y Requiere tu Atención / Alertas Altas) son solo ocultables; toda acción de eliminar se convierte automáticamente en ocultamiento con aviso de confirmación. |
| W8 | La preferencia de disposición, orden y visibilidad es por cuenta de usuario y se sincroniza entre dispositivos (backend). |
| W9 | La disposición inicial de un negocio nuevo se asigna por **preset según el modo de negocio**: Independiente (POS, caja única, ventas del día), Con Sucursales (comparativa entre sucursales y selector superior) o Con Empleados (actividad de personal y monitor de cajas abiertas). |

La edición se realiza en un modo explícito (INICIO-08). El detalle de interacción —arrastrar y soltar, panel de configuración u otro— queda pendiente de definición.

### 3.6. Filtros de fecha del dashboard

El dashboard operativo permite consultar los indicadores según el rango temporal seleccionado.

| Rango | Uso |
|---|---|
| Hoy | Actividad del día en curso. |
| Semana | Actividad de la semana consultada. |
| Mes | Actividad del mes consultado. |

**Efecto del cambio de rango**

- Recalcula los indicadores operativos del dashboard.
- No modifica los datos de origen ni las entidades.
- No altera los reportes (§12), que conservan sus propios filtros.
- El dashboard debe indicar el rango activo.

**Reglas**

| ID | Regla |
|---|---|
| RF1 | El dashboard operativo ofrece, como mínimo, los rangos Hoy, Semana y Mes. |
| RF2 | El cambio de rango recalcula los indicadores operativos visibles. |
| RF3 | El cambio de rango no modifica datos, entidades ni reglas de negocio. |
| RF4 | El rango activo se muestra en el dashboard. |
| RF5 | Los reportes conservan sus propios filtros y no heredan el rango del dashboard. |
| RF6 | Toda sesión inicia con el rango por defecto: **Hoy**. |
| RF7 | **Hoy:** desde las 00:00:00 del día en curso hasta la hora actual de la consulta. |
| RF8 | **Semana:** semana calendario; desde el lunes a las 00:00:00 hasta la hora actual de la consulta. Se descarta la opción de "últimos 7 días móviles". |
| RF9 | **Mes:** mes calendario en curso; desde el día 1 a las 00:00:00 hasta la fecha y hora actual. Se descarta la opción de "últimos 30 días móviles". |

**Alcance en el Usuario común (v2.2)**

1. **Aislamiento por sucursal activa:** los datos recalculados corresponden de manera exclusiva a la sucursal que el usuario tiene seleccionada como activa (Regla T7; AUTH-13).
2. **Restricción de ventas e ingresos:** para el rol Cajero, los rangos "Semana" y "Mes" muestran el acumulado de las ventas procesadas por su propio código de empleado (`EMP-XXX`), salvo que su rol cuente con permiso explícito de supervisión de sucursal.
3. **Independencia de Reportes (RF5):** el cambio de filtro temporal no modifica los parámetros ni los filtros guardados en el Módulo 10; mantienen su propia configuración.

### 3.7. Tour de primer uso (onboarding)

El tour de primer uso es un recorrido guiado interactivo que acompaña al Usuario durante la configuración inicial y la creación de sus primeras entidades y acciones. El tour es **opcional**, aplica a **todo tipo de Usuario** y se asocia al **Usuario**, no al dispositivo.

**Objetivo**

No se limita a señalar dónde están los elementos de la interfaz. Busca que el Usuario **complete sus primeras acciones reales** dentro de la aplicación.

**Actividades iniciales que orienta**

- Registrar el primer producto.
- Registrar el primer empleado.
- Registrar la primera venta.
- Otras acciones iniciales relevantes para comenzar a operar.

**Relación con la guía de primeros pasos**

El tour complementa la guía de primeros pasos del dashboard (INICIO-02). No la sustituye ni cambia sus reglas de transición.

**Reglas**

| ID | Regla |
|---|---|
| ON1 | El tour se ofrece en el primer uso del Usuario; no es obligatorio. |
| ON2 | El tour orienta la configuración inicial y las primeras acciones reales del Usuario. |
| ON3 | El tour no crea entidades por sí mismo: guía al Usuario para que las cree. |
| ON4 | El tour no modifica las reglas de transición entre la experiencia de bienvenida y la habitual. |
| ON5 | El tour se documenta como mecanismo de incorporación (*onboarding*), no como ayuda contextual permanente. |
| ON6 | El tour es opcional: el Usuario puede omitirlo. |
| ON7 | El tour aplica a todo tipo de Usuario: Administrador (Propietario) y Usuario común. |
| ON8 | El tour se asocia al Usuario que lo inicia, no al dispositivo. |
| ON9 | La secuencia del tour se adapta al rol del Usuario (§Secuencia del tour). |
| ON10 | En cada paso se muestra un botón explícito **"Saltar tour"**; al seleccionarlo, se despliega un modal breve indicando que el tour puede retomarse en cualquier momento, y la preferencia queda registrada en la cuenta del Usuario sin interrumpir su navegación. |
| ON11 | El tour puede reiniciarse en cualquier momento desde **AUTH-06** (perfil) o desde el **centro de ayuda** de la barra superior ("Reiniciar tour de bienvenida"); el reinicio no duplica ni altera las entidades reales creadas anteriormente. |
| ON12 | La omisión y el reinicio persisten en la cuenta del Usuario, no en el dispositivo. |

**Secuencia del tour (v2.2)**

Secuencia para el Administrador (Propietario):

1. **Bienvenida e Interfaz:** presentación del selector de sucursal activa, barra superior y navegación.
2. **Alta del Primer Producto:** guiado paso a paso hacia la pantalla **PROD-02** (Productos — Registrar) para registrar el primer artículo del catálogo global.
3. **Alta del Primer Empleado:** guiado hacia la pantalla **EMP-02** (Empleados — Registrar) para invitar o registrar un colaborador.
4. **Registro de Primera Venta:** redirección a la terminal **POS-01** para completar una venta de prueba.

Secuencia para el Usuario común (Cajero / Almacenista):

1. **Reconocimiento de Entorno:** explicación de la sucursal asignada y de los permisos operativos habilitados.
2. **Apertura de Caja (Cajero):** guiado en **CAJ-02** (Caja — Apertura) para registrar el monto del fondo inicial.
3. **Consulta de Stock (Almacenista):** guiado en **INV-01** (Inventario — Existencias generales) para revisar existencias y alertas de bajo stock.
4. **Operación Inicial:** acompañamiento en la ejecución del primer cobro o de la primera recepción de transferencia.

### 3.8. Celebración de la primera venta

Al registrar la primera venta, el sistema muestra una microinteracción de celebración.

**Comportamiento**

La celebración se dispara con **la primera venta registrada por el Usuario**, no con la primera venta del negocio. Cada Usuario tiene su propia primera venta.

| Aspecto | Regla |
|---|---|
| Duración | Aproximadamente 5 segundos. |
| Cierre | Automático al finalizar el periodo; **puede omitirse** antes de los 5 segundos. |
| Tono | Breve, positivo y no intrusivo. |
| Efecto | Reconoce el primer logro del **Usuario** sin bloquear el flujo de trabajo. |

**Variantes de accesibilidad (v2.2)**

Conforme con WCAG 2.1 y la directiva `prefers-reduced-motion`:

| Modo visual | Comportamiento de animación | Duración y cierre |
|---|---|---|
| Estándar | Despliegue de overlay festivo con animación de confeti en física de partículas y tarjeta de felicitación con escalado dinámico. | Auto-cierre a los 5 segundos (CE1). Omisión anticipada con botón (X) o clic en pantalla. |
| Movimiento reducido | Desactivación completa de partículas y animaciones de movimiento. Despliegue de **toast/tarjeta estático** de alta legibilidad con icono de logro. | Auto-cierre a los 5 segundos (CE1). Omisión anticipada con botón de cierre o tecla Escape. |

**Mecanismo de omisión (v2.2)**

1. **Cierre inmediato por interacción:** clic/tap en cualquier área fuera de la tarjeta de celebración, la tecla Escape o el botón de cierre (X) finalizan la microinteracción de forma instantánea.
2. **Continuidad del flujo (CE2):** al cerrar, el sistema mantiene el foco en la pantalla de confirmación o en la terminal de venta (POS-01), lista para procesar la siguiente venta sin demoras.

**Reglas**

| ID | Regla |
|---|---|
| CE1 | La celebración de la primera venta se cierra automáticamente a los 5 segundos. |
| CE2 | La celebración no impide continuar utilizando la aplicación al terminar. |
| CE3 | La celebración no modifica datos, estados ni reglas de negocio. |
| CE4 | El Usuario puede omitir la celebración antes de los 5 segundos. |
| CE5 | La celebración se dispara con la primera venta registrada por el Usuario, no por la primera venta del negocio. |
| CE6 | Bajo `prefers-reduced-motion` se desactivan las partículas y las animaciones de movimiento; la celebración se muestra como toast/tarjeta estático de alta legibilidad con icono de logro. |
| CE7 | La celebración se omite con tap/clic fuera de la tarjeta, la tecla Escape o el botón (X). |

### 3.9. Dashboard del Usuario común (vistas fijas por rol)

Decisión adoptada (G1/B7): el dashboard del Usuario común adopta **vistas fijas por rol**, en contraste con el del Administrador. El Usuario común (Cajero, Almacenista, Supervisor) opera sobre un **layout estandarizado no modificable**, sin modo de edición ni reordenamiento (T35, W6).

**Arquitectura visual**

La distribución se organiza en tres bloques verticales:

1. **Encabezado contextual de turno y sucursal:** datos del turno activo y de la sucursal (T7, AUTH-13).
2. **Cuadrante principal de indicadores de trabajo en curso:** widgets de la matriz por rol (§Matriz de widgets por rol).
3. **Panel de acceso rápido a operaciones del rol:** acciones directas del turno.

Dada la prioridad operativa (T18), los indicadores priorizan el **estado de la caja y las acciones del turno** por encima de analíticas complejas; el dashboard nunca se muestra vacío.

**Matriz de widgets por rol (INICIO-09)**

| Componente / Widget | Cajero | Almacenista | Supervisor | Propósito operativo |
|---|---|---|---|---|
| Estado de Caja Activa | Obligatorio | No visible | Visible (cajas de sucursal) | Saldo en efectivo, fondo inicial y badge de sesión activa. |
| Alertas Operativas | Visible (caja propia) | Visible (stock/transferencias) | Visible (alertas de sucursal) | Notificaciones de prioridad Alta que requieren acción inmediata. |
| Acceso Rápido a POS | Botón primario | No visible | Visible | Acceso directo a la terminal de venta POS-01 con un solo toque. |
| Ventas del Turno | Métricas de su turno | No visible | Resumen de sucursal | Total acumulado en el turno actual, sin mostrar utilidad bruta. |
| Bajo Stock y Agotados | No visible | Obligatorio (panel prioritario) | Visible | Productos que alcanzaron el umbral mínimo en la sucursal. |
| Transferencias Pendientes | No visible | Obligatorio | Visible | Envíos en tránsito (INV-06) y recepciones pendientes. |
| Actividad de Empleados | No visible | No visible | Visible | Monitor de cajeros activos e inactivos en la sucursal. |

**Roles personalizados**

Para roles personalizados creados por el Propietario, la interfaz compone el dashboard seleccionando dinámicamente únicamente los widgets para los cuales la cuenta posee permisos explícitos de lectura (por ejemplo, el permiso de lectura sobre POS habilita el widget Ventas del Turno).

**Reglas**

| ID | Regla |
|---|---|
| UC1 | El dashboard del Usuario común es de **vistas fijas por rol**: layout estandarizado, sin edición. |
| UC2 | Los widgets se asignan automáticamente según el rol de la cuenta (Módulo 03). |
| UC3 | La arquitectura comprende encabezado contextual, cuadrante de indicadores y panel de acceso rápido. |
| UC4 | Los indicadores siguen la prioridad operativa (T18): estado de caja y acciones del turno antes que analítica. |
| UC5 | El dashboard del Usuario común nunca se muestra vacío. |
| UC6 | Los roles personalizados componen el dashboard solo con widgets autorizados por permisos de lectura explícitos. |
| UC7 | Para el Cajero, los rangos Semana y Mes muestran el acumulado de sus propias ventas (`EMP-XXX`), salvo permiso de supervisión de sucursal. |
| UC8 | Los filtros temporales se aíslan por sucursal activa (T7). |
| UC9 | El Usuario común no puede modificar la disposición ni la visibilidad de los widgets (T35, W6). |

---

## §4. Módulo 02 — Sucursales

### 4.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| SUC-01 | Sucursales — Listado | Pantalla |
| SUC-02 | Sucursales — Registrar sucursal | Pantalla |
| SUC-03 | Sucursales — Detalle | Pantalla con pestañas |
| SUC-04 | Sucursales — Editar (visible únicamente con `sucursalesMultiples` activo) | Drawer / modal |
| SUC-05 | Sucursales — Configuración | Pestaña dentro de SUC-03 |
| SUC-06 | Sucursales — Archivar | Modal |
| SUC-07 | Sucursales — Reactivar | Modal |

### 4.2. Decisiones cerradas clave

- Visibilidad con **2 o más** sucursales.

- Identificación: **código único autogenerado** obligatorio e inmutable + **nombre opcional** editable, único entre activas si se define.

- **Sin jerarquía**; **solo archivar** (sin eliminación).

- Catálogo de productos **global**; inventario por sucursal.

- Creación mínima: solo se confirma el código autogenerado.

- Dirección **opcional y no bloqueante**.

- Métodos de pago **heredados** de la configuración global y **personalizables por sucursal** (SUC-05).

- Comprobante de venta simple **sin validez fiscal**. Dirección no obligatoria.

- Al crear la 2.ª sucursal se activa `sucursalesMultiples`.

- **Sucursal única sin pantalla propia (E9, B14):** `CONF-02` absorbe los campos operativos de la sucursal (dirección y teléfono del comprobante) mientras el negocio opere con una sola sucursal; `SUC-04` se utiliza únicamente con `sucursalesMultiples` activo.

- **Modo Con empleados sin sucursales (E10):** se asigna implícitamente la sucursal `SUC-001` a todos los módulos operativos y de caja; los selectores de sucursal quedan ocultos en la barra superior y en las cabeceras. La sucursal `SUC-001` existe desde el nacimiento del negocio (al configurar INICIO-01), también en modo Independiente.

- **Archivado de sucursales (E20):** si un negocio archiva sucursales hasta quedar una activa, el flag `sucursalesMultiples` permanece en `Sí`; `SUC-01` seguirá visible en el menú principal, con etiqueta de estado informando de la única sucursal activa, para permitir reactivaciones.

### 4.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 01 Inicio | Con 2+ sucursales, el dashboard enriquece. |
| 03 Empleados | Empleados se asignan a sucursales. |
| 04 Productos | Catálogo global compartido por todas las sucursales. |
| 05 Inventario | Existencias por sucursal. |
| 06 POS | Sucursal activa determina comprobante y existencias. |
| 07 Caja | Sesiones por sucursal. |
| 08 Finanzas | Ingresos y gastos asociados a sucursal activa. |
| 10 Reportes | Filtros por sucursal. |
| 11 Configuración | La sucursal única se gestiona desde Configuración → Negocio. |

### 4.4. Pendientes específicos del módulo

- **Jerarquía de sucursales** (matriz / principal): no jerárquica en esta fase.

- **Límite de sucursales por plan**: nota reservada.

- **Datos fiscales por sucursal**: dependen del módulo fiscal.

- **Horarios por sucursal**: informativos en esta fase.

- **Precios personalizados por sucursal**: viven en SUC-05 pero su alcance completo depende de decisiones de Productos y POS.

- **Transferencia inicial de inventario guiada**: iniciada desde SUC-03, flujo completo en Inventario.

- **Asignación masiva de empleados a una sucursal**: iniciada desde SUC-03, flujo completo en Empleados.

- Definir si la **dirección del negocio** y la de la sucursal única son siempre la misma o pueden divergir.

---

## §5. Módulo 03 — Empleados y Usuarios

### 5.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| EMP-01 | Empleados — Listado | Pantalla |
| EMP-02 | Empleados — Registrar | Pantalla |
| EMP-03 | Empleados — Detalle | Pantalla con pestañas |
| EMP-04 | Empleados — Editar | Drawer |
| EMP-05 | Empleados — Gestión del empleado | Pantalla con pestañas |
| EMP-06 | Empleados — Roles y permisos | Pantalla |
| EMP-07 | Empleados — Detalle de rol | Drawer |
| EMP-08 | Empleados — Archivar / Reactivar | Modal |
| EMP-09 | Empleados — Modal de credenciales | Modal |
| EMP-10 | Empleados — Estado de cuenta | Pestaña dentro de EMP-05 |
| EMP-11 | Empleados — Historial de seguridad | Pestaña dentro de EMP-05 |
| EMP-12 | Empleados — Acción administrativa de cuenta | Modal con variantes (desbloquear, deshabilitar, revocar sesiones, restablecer PIN) |

### 5.2. Decisiones cerradas clave

- Empleado identificado por `EMP-XXX`. **Nunca se reutiliza**.

- **Nombre completo obligatorio**; **teléfono de contacto obligatorio**; **correo opcional** (obligatorio solo si se elige invitación por correo).

- Empleado puede existir **sin cuenta**.

- Empleado puede pertenecer a **múltiples sucursales**.

- **Sucursal predeterminada** opcional implementada.

- **Una caja abierta por empleado**; **una sesión activa por empleado**.

- Reactivar empleado **no reactiva su cuenta** automáticamente.

- Roles: Propietario no editable/eliminable; predefinidos editables en permisos, no eliminables; personalizados editables y eliminables si no tienen cuentas.

- Visibilidad del módulo con **1+ empleados**.

- `EMP-XXX` se conserva aunque cambien nombre, teléfono o correo.

- **Empleado y cuenta son entidades distintas.** Un empleado activo puede tener la cuenta bloqueada o deshabilitada.

- **EMP-05 deja de ser un drawer de datos de cuenta** y pasa a ser una pantalla con pestañas: información del empleado, estado de cuenta, sesiones e historial de seguridad.

- El **desbloqueo de cuenta es administrativo**, no automático. Tras 5 intentos fallidos la cuenta permanece bloqueada hasta que un Administrador autorizado intervenga.

- Desbloquear una cuenta **no restaura sesiones revocadas** ni modifica cajas abiertas u operaciones pendientes.

- El historial de seguridad de la cuenta registra bloqueos, desbloqueos, revocaciones, cambios de contraseña y cambios de PIN.

### 5.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 00 AUTH | AUTH-07 a AUTH-14; teléfono vinculado y PIN de acceso rápido en AUTH-06. |
| 09 Notificaciones | Cuenta bloqueada, desbloqueo y revocación de sesiones emiten eventos. |
| 02 Sucursales | Asignación de empleados a sucursales. |
| 06 POS | Login del cajero, asociación de ventas a `EMP-XXX`. |
| 07 Caja | Apertura, cierre y movimientos asociados a `EMP-XXX`. |
| 05 Inventario | Movimientos y ajustes asociados a `EMP-XXX`. |
| 10 Reportes | Filtros por empleado. |
| 11 Configuración | Roles y permisos enlazados desde Configuración. |

### 5.4. Pendientes específicos del módulo

- **Invitación por SMS**: pospuesta.

- **2FA obligatorio para roles sensibles**: pendiente.

- **Delegación de administración de roles**: pendiente.

- **Permisos granulares por acción específica**: pendiente.

- **Historial de cambios de rol y permisos**: pendiente.

- **Restricciones de horario de acceso por empleado**: pendiente.

- **Rol u horario distinto por sucursal**: fuera de alcance en esta fase.

- **Transferencia de propiedad / múltiples Propietarios**: pendiente.

- **Límite de empleados por plan**: nota reservada.

- **Múltiples teléfonos vinculados por empleado**: pendiente.

- ~~**Historial de accesos visible para el empleado**: pendiente~~ **Cerrado en v2.3 (B8):** no se muestra en AUTH-06; permanece en EMP-05 (EMP-11).

- Definir el comportamiento de **empleado con 0 sucursales** en módulos operativos (mensaje consistente en POS, Caja, Inventario).

- Definir si un **empleado puede tener roles distintos en distintas sucursales** (fuera de alcance, pero debe quedar como decisión explícita).

- Definir la **contingencia cuando no hay Administrador disponible** para desbloquear una cuenta.

- Definir si el **desbloqueo de cuentas puede delegarse** a un Supervisor u otro rol autorizado.

- Definir el **historial de sesiones** (no solo las activas) visible desde EMP-05.

- Definir si el Administrador puede **cerrar la caja de un empleado** desde EMP-05 o solo desde Caja.

---

## §6. Módulo 04 — Productos

### 6.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| PROD-01 | Productos — Catálogo | Pantalla |
| PROD-02 | Productos — Registrar | Pantalla |
| PROD-03 | Productos — Detalle (5 pestañas) | Pantalla |
| PROD-04 | Productos — Editar | Drawer |
| PROD-05 | Productos — Categorías | Pantalla |
| PROD-06 | Productos — Archivar / Reactivar | Modal |

### 6.2. Decisiones cerradas clave

- Producto identificado por `PROD-XXX`; **nunca se reutiliza**.

- **Nombre y precio de venta obligatorios**; costo, código de barras, categoría, descripción, imagen, unidad de medida y stock mínimo **opcionales**.

- **Catálogo global**; **inventario por sucursal**. Un producto nuevo tiene stock 0 en todas las sucursales.

- **No se elimina: se archiva.** Archivado reversible.

- Cada cambio de **precio o costo** se registra en **historial inmutable** con fecha, usuario, campo, valor anterior y valor nuevo.

- **Categorías opcionales**; no se crean por defecto; no se eliminan, se archivan; **no se pueden archivar con productos activos asignados** — primero hay que reasignarlos. Reglas y flujos completos en **§6.4**.

- La sección **Productos siempre está visible** (función base).

- El **primer producto** completa el ítem correspondiente de INICIO-02.

- **Precios por sucursal** se gestionan en **SUC-05**, no en el detalle del producto.

- **Variantes** fuera de alcance: cada variante es un producto separado.

- **Stock mínimo global por producto** (no por sucursal).

- Si no hay costo, margen bruto y utilidad se marcan como **"Sin costo registrado"**.

### 6.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 01 Inicio | Primer producto completa ítem del checklist. |
| 02 Sucursales | Precios personalizados por sucursal (SUC-05). |
| 05 Inventario | Existencias por sucursal y movimientos. |
| 06 POS | Búsqueda, selección, congelamiento de precio en línea. |
| 08 Finanzas | Costo alimenta CMV y utilidad. |
| 09 Notificaciones | Productos sin costo generan notificación (prioridad Baja). |
| 10 Reportes | Productos por código + nombre en reportes de ventas e inventario. |

### 6.4. Categorías — reglas, flujos y pantallas (PROD-05)

**Propósito:** las categorías agrupan productos para buscarlos en el catálogo y en los selectores (filtros, registro, edición). Son opcionales: el negocio puede registrar productos sin categoría indefinidamente.

**Catálogo de pantallas del flujo**

| ID | Pantalla | Tipo |
|---|---|---|
| PROD-05 | Productos — Categorías (lista) | Pantalla |
| PROD-05a | Productos — Categoría (crear / editar) | Drawer |

**Reglas de negocio**

- Código `CAT-XXX` autogenerado secuencial; **nunca se reutiliza** ni se reasigna.
- **Nombre obligatorio**, máximo 60 caracteres; **único entre categorías activas** (comparación sin distinguir mayúsculas/minúsculas y con espacios normalizados).
- **Descripción opcional**, máximo 200 caracteres.
- Ninguna categoría se crea por defecto; toda categoría nueva se crea **activa**.
- **No se elimina: se archiva.** El archivado es reversible — se reactiva desde la pestaña **Archivadas** de PROD-05.
- **No se puede archivar una categoría con productos activos asignados.** El sistema muestra el contador de productos activos asignados y bloquea el archivado mientras sea mayor que cero; primero hay que reasignarlos a otra categoría o dejarlos sin categoría (p. ej. vía PROD-04 Editar producto).
- El **historial no desaparece con el archivado**: las categorías archivadas conservan las referencias históricas pero dejan de aparecer en selectores nuevos (registrar, editar, filtros).
- **Nombre y descripción son editables**; el código nunca cambia.
- **La auditoría registra** crear/editar/archivar/reactivar categorías como edición de entidad PROD (§13.3).
- **Toast de éxito** tras toda operación de categoría (crear, editar, archivar, reactivar).

**Entry points**

| Origen | Acción |
|---|---|
| PROD-01 (Catálogo) | Botón **Categorías** en el encabezado → PROD-05. |
| PROD-02 (Registrar) | El selector de categoría incluye **«Gestionar categorías →»** (abre PROD-05) y **«Crear categoría…»** (crear inline: abre el drawer sobre el formulario sin perder los valores; al guardar, la categoría queda seleccionada). |
| Configuración | **Sin entrada a PROD-05.** La administración de categorías vive exclusivamente en Productos (no es función del hub de Configuración). |

**Lista (PROD-05)**

- Columnas: **Categoría** (nombre + código `CAT-XXX` debajo) · **Descripción** · **N.º de productos activos**.
- Pestañas: **Activas** (seleccionada por defecto) · **Archivadas** (misma estructura; reactivables desde el menú contextual de la fila).
- Orden **alfabético fijo (A → Z)**; no existe reordenamiento manual.
- Encabezado con contador: «N categorías · opcionales · sin categorías predefinidas».
- El conteo muestra solo categorías activas; las archivadas aparecen bajo la pestaña Archivadas.
- **Estado vacío:** cuando no hay categorías, la tabla muestra ícono, título «Aún no hay categorías», orientación ("Crea tu primera categoría para organizar el catálogo; el registro de productos no la exige") y CTA **Crear categoría**.
- **Duplicado de nombre o campo vacío ⇒ error inline bajo el campo** (triada INKO: qué pasó + qué hacer, sin señalar culpable).

**Crear / editar (PROD-05a)**

- Campo **Código de categoría** deshabilitado con helper «El código es inmutable y nunca se reutiliza.»
- Campo **Nombre** con helper «Obligatorio · máximo 60 caracteres · único entre categorías activas.» — el error (vacío o duplicado) se muestra como supporting text en rojo bajo el campo.
- Campo **Descripción** (textarea) con contador `N / 200`.
- Badge **Activa** + nota «Las nuevas categorías se crean activas.» (solo al crear).
- Aviso warning **ARCHIVADO** con la regla de bloqueo por productos activos asignados.
- Al guardar: toast de éxito y regreso al contexto (lista o formulario de producto).
- **Crear inline desde PROD-02:** el dropdown incluye «Crear categoría…»; al confirmar, la categoría queda seleccionada y el formulario conserva sus valores sin pérdida.

### 6.5. Pendientes específicos del módulo

- **Importación masiva de productos** (CSV/Excel): pendiente.

- **Variantes de producto** (talla, color, presentación): fuera de alcance.

- **Kits / combos / productos compuestos**: fuera de alcance.

- **Múltiples imágenes por producto**: pendiente.

- **Códigos de barras múltiples por producto**: pendiente.

- **Unidades de medida con fracciones** (venta por peso/volumen): pendiente.

- **Atributos personalizados por producto**: pendiente.

- **Etiquetas / tags libres**: pendiente.

- **Productos con receta / insumos**: fuera de alcance.

- **Historial de cambios de nombre** (no solo precio/costo): pendiente.

- **Comparativa de márgenes entre productos**: pendiente (vive en reportes).

- **Umbral de stock mínimo por sucursal**: fuera de alcance.

- **Impuestos por producto**: fuera de alcance (depende de módulo fiscal).

- **Límite de productos por plan**: nota reservada.

- Definir el **alcance de la personalización de precios por sucursal** (¿todos los productos o solo algunos?).

---

## §7. Módulo 05 — Inventario

### 7.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| INV-01 | Inventario — Existencias generales | Pantalla |
| INV-02 | Inventario — Detalle de existencias | Pantalla |
| INV-03 | Inventario — Registrar movimiento | Pantalla |
| INV-04 | Inventario — Historial de movimientos | Pantalla |
| INV-05 | Inventario — Ajustes de existencias | Pantalla |
| INV-06 | Inventario — Transferencias (listado) | Pantalla |
| INV-07 | Inventario — Crear transferencia | Pantalla |
| INV-08 | Inventario — Alertas de stock | Pantalla |
| INV-09 | Inventario — Detalle de transferencia | Pantalla |
| INV-10 | Inventario — Enviar transferencia | Modal |
| INV-11 | Inventario — Recibir transferencia | Modal |
| INV-12 | Inventario — Cancelar / Rechazar | Modal |

### 7.2. Decisiones cerradas clave

- **Las existencias nunca se editan directamente**; se modifican solo mediante movimientos inmutables.

- **Todo ocurre en la sucursal activa** del usuario.

- **Una caja abierta bloquea el cambio de sucursal activa**, pero no bloquea las operaciones de inventario.

- **Salidas no pueden exceder existencias**; no se permiten negativos.

- **Productos y sucursales archivados** no admiten movimientos ni transferencias.

- **Transferencias**: origen y destino distintos y activos; stock de origen se deduce **al enviar**, no al crear; stock de destino se aumenta **al recibir**.

- **Cancelar (Pendiente) no modifica stock**; **Rechazar (En tránsito) devuelve stock al origen**.

- **Los ajustes registran la diferencia**, no el valor absoluto.

- **La recepción con diferencias** genera ajustes automáticos con motivo "Conteo físico".

- **Los movimientos automáticos** (venta, transferencia) no se registran manualmente.

- **Las alertas se calculan por sucursal** y se consolidan en el catálogo y el dashboard.

### 7.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 04 Productos | Catálogo global, existencias por sucursal. |
| 06 POS | Cada venta genera salida automática. |
| 07 Caja | Comparte sucursal activa; caja abierta bloquea cambio de sucursal. |
| 08 Finanzas | CMV se calcula a partir de salidas y costos. |
| 09 Notificaciones | Bajo stock, agotado, ajuste, transferencia pendiente, transferencia en tránsito. |
| 10 Reportes | Reporte de inventario por sucursal y producto. |

### 7.4. Pendientes específicos del módulo

- **Edición de transferencias Pendientes** (ajustar cantidades): fuera de alcance.

- **Recepción parcial de transferencias** (dejar abierta): fuera de alcance.

- **Transferencias con múltiples orígenes o destinos**: fuera de alcance.

- **Umbral de stock mínimo por sucursal**: fuera de alcance.

- **Reorden automático / sugerencia de compra**: pendiente.

- **Conteo cíclico programado**: pendiente.

- **Historial de ajustes con aprobación (workflow)**: pendiente.

- **Inventario por lote / fecha de vencimiento**: pendiente.

- **Transferencias con costo de envío**: pendiente.

- **Recepción con escaneo de código de barras**: pendiente.

- **Integración con proveedores para reposición**: pendiente.

- **Límite de movimientos por plan**: nota reservada.

- Definir el **tratamiento de existencias de productos archivados** (¿congeladas? ¿reactivables? ¿se pueden transferir?).

---

## §8. Módulo 06 — Punto de venta (POS)

### 8.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| POS-01 | POS — Terminal de venta | Pantalla (modo terminal) |
| POS-02 | POS — Procesar pago | Modal |
| POS-03 | POS — Confirmación de venta (auto-cierre a los 3 segundos) | Modal |
| POS-04 | POS — Comprobante de venta (80 mm por defecto) | Overlay |
| POS-05 | POS — Historial de ventas (filtro por empleado, sucursal activa) | Pantalla |
| POS-06 | POS — Detalle de venta | Drawer / pantalla |
| POS-07 | POS — Cancelar venta | Modal |
| POS-08 | POS — Devoluciones (listado) | Pantalla |
| POS-09 | POS — Registrar devolución | Pantalla / drawer |
| POS-10 | POS — Reembolso | Modal |
| POS-11 | POS — Operaciones pendientes de recuperación | Pantalla |

### 8.2. Decisiones cerradas clave

- **POS requiere caja abierta y sucursal activa**.

- **Comprobante estándar (B1):** ticket térmico de **80 mm** (adaptativo a 58 mm). El formato A4 queda únicamente como opción configurable en `CONF-02` / `CONF-11` para exportaciones e historial; no es el comprobante ordinario del POS.

- **POS-03 (B2):** la confirmación de venta se auto-cierra a los **3 segundos** y redirige a la terminal limpia (POS-01); el usuario puede omitirla en cualquier momento con tap/clic o al presionar **"Imprimir comprobante"**.

- **Visibilidad del historial de ventas (B3, B4):** el **Cajero** opera con un filtro fijo e inamovible por su propio código `EMP-XXX` en la sucursal activa. **Supervisor y Administrador** ven el consolidado de la sucursal activa, con selector para filtrar por cualquier empleado.

- **Terminal única**: búsqueda, escáner, carrito, totales y pago en POS-01.

- **Un solo método de pago por venta** y **un solo descuento global por venta** en esta fase.

- **Precio y descuento se congelan** al confirmar la venta.

- **Cada venta genera movimientos automáticos**: salida de inventario, ingreso a caja (si efectivo), ingreso financiero.

- **Las ventas no se eliminan**: se cancelan o se devuelven.

- **Cancelar y devolver son excluyentes**: venta cancelada no se devuelve; venta devuelta no se cancela.

- **Comprobante opcional y no fiscal**, con leyenda obligatoria *"No válido como factura"*.

- Comprobante incluye datos del emisor (negocio + sucursal + dirección/teléfono si existen).

- **Sucursal emisora = sucursal activa**.

- **Devolución reintegra al inventario por defecto**, con opción de no reintegrar por línea.

- **Reembolso usa el método original por defecto**; Propietario/Supervisor puede cambiarlo con auditoría.

- **Cancelación de venta de caja cerrada** requiere Propietario y genera ajuste de caja explícito.

- **Una sesión por empleado**: el POS no permite doble sesión.

- **La venta sobrevive a la sesión**: si la sesión se revoca durante una venta, la operación se guarda como pendiente, la terminal se bloquea y se exige reautenticación para recuperarla (§2.6).

- **La venta se persiste durante todo el proceso**, no solo al detectar la revocación.

- **La terminal se bloquea por inactividad** sin cerrar la sesión ni la caja; se desbloquea con PIN de 6 dígitos (§2.7).

- **Una operación finalizada no se recupera**: si la venta ya se completó desde otro dispositivo, la terminal anterior no permite finalizarla de nuevo.

- **Los cobros son idempotentes**: reintentar una solicitud no produce un segundo cobro.

### 8.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 00 AUTH | Sesión autenticada, PIN de desbloqueo y recuperación tras revocación. |
| 02 Sucursales | Dirección de sucursal para comprobante. |
| 03 Empleados | Login del cajero; `EMP-XXX` en cada venta. |
| 04 Productos | Búsqueda, selección, precio congelado. |
| 05 Inventario | Salidas automáticas; consulta de existencias. |
| 07 Caja | Requiere caja abierta; ventas en efectivo generan ingreso; una venta interrumpida convive con una caja huérfana. |
| 08 Finanzas | Cada venta genera ingreso; cancelaciones y devoluciones generan reversos. |
| 09 Notificaciones | Cancelación de venta, devolución registrada y operación pendiente de recuperación emiten eventos. |
| 10 Reportes | Reporte de ventas. |
| 11 Configuración | Métodos de pago activos, formato de comprobante. |

### 8.4. Pendientes específicos del módulo

- **Pago dividido (split payment)**: fuera de alcance.

- **Descuentos por línea**: fuera de alcance.

- **Impuestos por producto**: fuera de alcance.

- **Comprobante fiscal**: fuera de alcance.

- **Envío del comprobante por correo**: fuera de alcance.

- **Comprobante de devolución imprimible**: pendiente.

- **Folio por sucursal**: pendiente (para fase fiscal).

- **Venta libre (monto manual sin producto)**: fuera de alcance.

- **Integración con pasarela de pago (tarjeta)**: pendiente.

- **Devolución parcial con reembolso dividido**: fuera de alcance.

- **Reembolso a tarjeta mediante pasarela**: pendiente.

- **Cliente registrado / historial de compras por cliente**: fuera de alcance (solo nombre libre).

- ~~**Impresión en formatos A4 configurables**: pendiente~~ **Cerrado en v2.3 (B1):** ticket térmico 80 mm por defecto (adaptativo 58 mm); A4 solo opción de `CONF-02` / `CONF-11`.

- ~~**Auto-cierre configurable de POS-03**: pendiente~~ **Cerrado en v2.3 (B2):** 3 segundos, omisión inmediata por tap/clic o "Imprimir comprobante".

- **Modo offline con sincronización**: fuera de alcance.

- **Sesión compartida en POS con cambio rápido de cajero**: pendiente (depende de AUTH).

- **Rotación o expiración del PIN** de acceso rápido: pendiente de definición.

- **Tiempo máximo de una venta pendiente de recuperación** antes de requerir resolución administrativa: pendiente.

- **Conciliación automática de pagos inciertos** cuando la pasarela no responde: pendiente (depende de la integración de pagos).

- ~~**Restricción de visibilidad de ventas por empleado**: pendiente de decisión~~ **Cerrado en v2.3 (B3, B4):** Cajero con filtro fijo `EMP-XXX`; Supervisor y Administrador con selector por empleado o consolidado.

- **Límite de ventas por plan**: nota reservada.

- **Búsqueda de ventas por cliente**: pendiente (requiere cliente registrado).

- ~~Definir el **formato y tipo de impresora** del comprobante (térmica 58/80 mm vs. A4)~~ **Cerrado en v2.3 (B1):** 80 mm por defecto con adaptación a 58 mm; A4 limitado a configuración para exportaciones e historial (`CONF-02` / `CONF-11`).

- Definir si la **cancelación de venta de caja cerrada** requiere también aprobación de Supervisor.

_El bloqueo de POS por inactividad quedó resuelto en §2.7 y ya no figura como pendiente._

---

## §9. Módulo 07 — Caja

### 9.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| CAJ-01 | Caja — Estado de cajas (hub) | Pantalla |
| CAJ-02 | Caja — Apertura | Pantalla |
| CAJ-03 | Caja — Sesión activa | Pantalla |
| CAJ-04 | Caja — Registrar movimiento | Modal |
| CAJ-05 | Caja — Cierre | Pantalla |
| CAJ-06 | Caja — Resumen de cierre | Pantalla |
| CAJ-07 | Caja — Historial de sesiones | Pantalla |
| CAJ-08 | Caja — Detalle de sesión | Drawer / pantalla |
| CAJ-09 | Caja — Cajas huérfanas e intervenciones | Pantalla |
| CAJ-10 | Caja — Arqueo y cierre por tercero | Pantalla |

### 9.2. Decisiones cerradas clave

- **Una sola sesión de caja abierta por empleado**, en cualquier sucursal.

- **Sesión asociada a un empleado y a una sucursal**.

- **POS requiere caja abierta**; Caja no requiere POS.

- **Fondo inicial lo ingresa el cajero al abrir**; default 0; sugerencia del último cierre si existe.

- **Ventas en efectivo** generan entradas automáticas; **cancelaciones y devoluciones en efectivo** generan salidas automáticas; **ventas con tarjeta/transferencia** no afectan caja física.

- **Movimientos manuales con motivo del catálogo**; "Otro" requiere nota.

- **Movimientos inmutables**; corrección mediante movimiento contrario con referencia.

- **El cierre calcula efectivo esperado, contado y diferencia**. Diferencia ≠ 0 requiere motivo.

- **Sesión cerrada es inmutable**: no se reabre.

- **Cierre por tercero requiere nota obligatoria** y queda en auditoría.

- **Pagos a proveedores y gastos en efectivo** se registran en Finanzas, no en Caja (en esta fase).

- **Fórmula oficial**: `Efectivo esperado = Fondo inicial + Ventas efectivo + Entradas manuales − Cancelaciones efectivo − Reembolsos efectivo − Salidas manuales`; `Diferencia = Contado − Esperado`.

- **La caja pertenece al empleado, no a la sesión.** Puede quedar abierta sin sesión activa y pasar a estado **huérfana**.

- **La revocación de la sesión no cierra la caja ni altera su saldo.**

- **Una caja huérfana se recupera al iniciar sesión**, conservando historial, fondo, ventas, movimientos y operaciones recibidas durante la desconexión.

- **El vencimiento del tiempo de recuperación no cierra la caja**: la pasa a **requiere intervención** y notifica al Propietario.

- **El cierre por tercero exige arqueo completo**: responsable, motivo, saldo esperado, conteo físico, diferencias, fecha y hora, y referencia al empleado propietario.

- **El Propietario no "recupera" la caja de otro empleado**: solo puede arqueársela y cerrarla, o encargar la intervención.

- **Los estados de la caja son**: Abierta, Huérfana, Requiere intervención, Pendiente de arqueo y Cerrada.

### 9.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 01 Inicio | Estado de caja en el dashboard. |
| 00 AUTH | La caja sobrevive a la sesión; la recuperación al iniciar sesión y la revocación forzada la dejan huérfana. |
| 03 Empleados | Una caja por empleado; una sesión por empleado; el cierre por tercero se registra contra ambos. |
| 05 Inventario | Comparte sucursal activa; caja abierta bloquea cambio de sucursal. |
| 06 POS | Requiere caja abierta; ventas en efectivo generan entradas; una venta interrumpida puede quedar pendiente con la caja huérfana. |
| 08 Finanzas | Gastos e ingresos en efectivo generan movimientos de caja (con caja abierta). |
| 09 Notificaciones | Diferencia de caja, caja huérfana, intervención requerida y escalamiento por tiempo emiten eventos. |
| 10 Reportes | Reporte de caja, incluidas intervenciones y cierres por tercero. |
| 11 Configuración | El cierre de sesión voluntario se bloquea si hay caja abierta; el cierre forzado no la cierra, la deja huérfana. |

### 9.4. Pendientes específicos del módulo

- **Registro de pagos a proveedores y gastos en efectivo desde Caja**: fuera de alcance; se registran en Finanzas.

- **Vinculación automática entre movimientos de Caja y Finanzas**: pendiente.

- **Reapertura de sesión cerrada**: no prevista.

- **Edición o cancelación de movimientos manuales**: no prevista; se corrigen con movimiento contrario.

- **Arqueo parcial** (conteo intermedio sin cerrar): pendiente.

- **Sesiones con múltiples cajeros en la misma caja física**: fuera de alcance.

- **Impresión de resumen de cierre**: pendiente.

- **Envío de resumen de cierre por correo**: pendiente.

- **Conciliación con extractos bancarios**: pendiente.

- **Integración con básculas / lectores de billetes**: pendiente.

- **Alertas automáticas al Propietario por diferencias recurrentes**: pendiente.

- **Fondo inicial configurable por sucursal (política)**: pendiente.

- **Límite de monto en caja antes de requerir depósito**: pendiente.

- **Registro de horas de apertura/cierre programadas**: pendiente.

- **Notificación push al Propietario cuando hay diferencia**: pendiente.

- **Límite de sesiones por plan**: nota reservada.

- Definir la **resolución manual de la notificación de diferencia de caja** (marcar diferencia como "revisada" para resolver la notificación).

- Definir la **vinculación retroactiva de gastos "no vinculados"** a una caja abierta.

- Validar los **tiempos de caja huérfana** (2 / 24 / 48 horas) y su configuración por sucursal.

- Definir la **atribución de la diferencia de caja** en un cierre por tercero: ¿al cajero ausente, al usuario que cierra o como diferencia sin responsable? (E13).

- Definir si una caja huérfana puede **reasignarse a otro empleado** o solo cerrarse por tercero.

- Definir qué **movimientos autorizados** puede recibir una caja huérfana mientras no tiene sesión activa.

- Definir el **escalamiento** cuando el Propietario no atiende una caja en intervención y el negocio tiene un solo propietario.

---

## §10. Módulo 08 — Finanzas

### 10.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| FIN-01 | Finanzas — Resumen financiero | Pantalla |
| FIN-02 | Finanzas — Ingresos | Pantalla |
| FIN-03 | Finanzas — Gastos | Pantalla |
| FIN-04 | Finanzas — Categorías financieras | Pantalla |
| FIN-05 | Finanzas — Movimientos financieros | Pantalla |
| FIN-06 | Finanzas — Análisis de rentabilidad | Pantalla |
| FIN-07 | Finanzas — Registrar ingreso manual | Drawer |
| FIN-08 | Finanzas — Registrar gasto | Drawer |
| FIN-09 | Finanzas — Detalle de gasto / ingreso | Drawer |
| FIN-10 | Finanzas — Anular gasto / ingreso | Modal |

### 10.2. Decisiones cerradas clave

- **Distinción estricta entre ingreso comercial y flujo de efectivo.**

- **Las ventas no se registran manualmente**; se generan desde el POS.

- **Ingresos manuales son excepcionales** (ingresos extraordinarios).

- **Gastos son manuales** y requieren concepto, monto, método y sucursal activa.

- **Categoría opcional** en gastos e ingresos manuales.

- **Categorías globales** divididas en ingresos y gastos; opcionales; no se crean por defecto.

- **Categoría "Ventas" es implícita** y no editable.

- **Gastos e ingresos son inmutables**: se anulan con motivo.

- **Gastos e ingresos en efectivo con caja abierta** generan movimientos de caja automáticos.

- **Gastos e ingresos en efectivo sin caja abierta** se registran con badge **"No vinculado"** (no bloquean).

- **La anulación genera reverso de caja** solo si el movimiento original estaba vinculado.

- **Utilidad bruta y neta se marcan "Estimada"** si hay productos sin costo.

- **CMV se calcula con el costo congelado en la línea de venta**.

- **Flujo de efectivo se calcula desde caja**, no desde ventas.

### 10.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 01 Inicio | Indicadores de ingresos, gastos, utilidad bruta. |
| 04 Productos | Costo de adquisición para CMV. |
| 05 Inventario | Salidas por venta para CMV. |
| 06 POS | Cada venta genera ingreso; cancelaciones y devoluciones generan reversos. |
| 07 Caja | Gastos e ingresos en efectivo con caja abierta generan movimientos. |
| 09 Notificaciones | Gastos en efectivo sin caja vinculada emiten evento. |
| 10 Reportes | Reporte de finanzas. |

### 10.4. Pendientes específicos del módulo

- **Vinculación retroactiva de gastos "no vinculados"** a caja: pendiente de mejora.

- **Cuentas por pagar / cuentas por cobrar**: fuera de alcance.

- **Gastos recurrentes / programados**: pendiente.

- **Presupuestos por categoría**: pendiente.

- **Impuestos y retenciones**: fuera de alcance (depende de módulo fiscal).

- **Multimoneda**: fuera de alcance.

- **Conciliación bancaria**: pendiente.

- **Adjuntar comprobantes (imagen/PDF) a gastos**: pendiente.

- **Aprobación de gastos por rol (workflow)**: pendiente.

- **Centro de costo por sucursal más allá del filtro**: pendiente.

- **Proyecciones financieras**: pendiente.

- **Comparación con periodos anteriores como gráfico**: pendiente (MVP solo tabla).

- **Exportación de análisis de rentabilidad**: cubierto por REP-06.

- **Notificaciones al Propietario por gastos anómalos**: pendiente.

- **Límite de movimientos por plan**: nota reservada.

- **Categorías por sucursal**: fuera de alcance (globales por negocio).

- **Cierre contable mensual / anual**: pendiente.

- **Integración con contabilidad externa**: pendiente.

- Definir si **"gastos no vinculados"** deben bloquear el cierre de mes o solo advertir.

---

## §11. Módulo 09 — Alertas y notificaciones

### 11.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| NOT-01 | Notificaciones — Centro | Drawer global |
| NOT-02 | Notificaciones — Detalle | Drawer |
| NOT-03 | Notificaciones — Preferencias | Pantalla |

**Componente global:** campana con badge en la barra superior.

### 11.2. Decisiones cerradas clave

- **Una notificación es un puntero, no la fuente de verdad.**

- **Solo se notifica lo accionable.**

- **La resolución es automática**, derivada del estado de la entidad de origen.

- **El usuario solo puede leer o descartar**; no puede marcar como resuelta manualmente (con excepción pendiente para diferencias de caja).

- **Notificaciones del mismo tipo + sucursal en 24h se agregan.** Las de prioridad Alta sobre entidades únicas no se agregan.

- **Notificaciones descartadas se regeneran a los 7 días si persisten.**

- **Prioridades Altas no se pueden desactivar.**

- **Solo el Propietario configura preferencias.**

- **Cada usuario ve solo notificaciones de sus sucursales asignadas.**

- **Canal solo in-app en MVP.** Correo y push son futuros.

- **Retención de 90 días** para resueltas y descartadas.

- **No existe entrada "Notificaciones" en el menú principal.**

- **El motor es transversal**: los módulos emiten eventos; el motor aplica catálogo, agregación, deduplicación y prioridad.

### 11.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 01 Inicio | El dashboard consume notificaciones de prioridad Alta. |
| 04 Productos | Productos sin costo emiten evento agregado. |
| 05 Inventario | Bajo stock, agotado, ajuste, transferencia pendiente, en tránsito. |
| 06 POS | Cancelación de venta, devolución registrada y operación pendiente de recuperación. |
| 07 Caja | Diferencia de caja, caja huérfana, intervención requerida y escalamiento por tiempo. |
| 08 Finanzas | Gastos en efectivo sin caja vinculada. |
| 02 Sucursales | Sucursal sin dirección (agregado). |
| 03 Empleados | Invitación por expirar, contraseña temporal por expirar, empleado sin sucursales, cuenta bloqueada y desbloqueo administrativo. |
| 11 Configuración | Preferencias de notificaciones enlazadas desde Configuración. |

### 11.4. Pendientes específicos del módulo

- **Canal de correo electrónico**: futuro.

- **Canal push (PWA / móvil)**: futuro.

- **Resumen diario o semanal por correo**: futuro.

- **Notificaciones por usuario** (cada empleado configura las suyas): futuro.

- **Marcar diferencia de caja como "revisada"** para resolver la notificación: pendiente.

- **Centro de notificaciones con búsqueda avanzada**: futuro.

- **Notificaciones de actualizaciones del sistema**: futuro.

- **Plantillas personalizables de notificación**: fuera de alcance.

- **Notificaciones de cumpleaños / eventos de RH**: fuera de alcance.

- **Integración con Slack / Teams / WhatsApp**: fuera de alcance.

- **Historial exportable de notificaciones**: pendiente.

- **Retención configurable**: pendiente.

- **Supresión temporal ("no molestar")**: futuro.

- **Reconocimiento de patrones (alertas inteligentes)**: fuera de alcance.

- **Motor de reglas configurable por el usuario**: fuera de alcance.

- **Límite de notificaciones por plan**: nota reservada.

- **Notificaciones de éxito (positivas)**: fuera de alcance.

- **Modo "solo críticas"**: futuro; MVP cubierto por filtro de prioridad.

---

## §12. Módulo 10 — Reportes y exportaciones

### 12.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| REP-01 | Reportes — Centro de reportes | Pantalla |
| REP-02 | Reportes — Ventas | Pantalla |
| REP-03 | Reportes — Inventario | Pantalla |
| REP-04 | Reportes — Caja | Pantalla |
| REP-05 | Reportes — Finanzas | Pantalla |
| REP-06 | Reportes — Exportaciones (historial + configuración) | Pantalla |
| REP-07 | Reportes — Exportar (modal) | Modal |

### 12.2. Decisiones cerradas clave

- **Los reportes son de solo consulta.**

- **Todos comparten estructura**: filtros, encabezado contextual, indicadores, detalle, exportación.

- **Encabezado contextual obligatorio**: periodo, sucursal(es), filtros, fecha y hora, usuario, moneda.

- **La exportación es un modal (REP-07) invocable desde cualquier reporte.**

- **REP-06 es historial + configuración**, no exportación en sí.

- **Formatos MVP: CSV y Excel (XLSX).**

- **Límite de 50,000 filas por exportación.**

- **La exportación incluye el encabezado contextual** en las primeras filas.

- **Los archivos exportados no se almacenan**; solo metadatos por 90 días.

- **Se mantiene la distinción ingreso comercial vs. flujo de efectivo** en REP-05.

- **Inventario por sucursal**, no consolidado (salvo filtro "Todas").

- **Reporte de caja muestra diferencia por sesión**, no la suma.

- **Los reportes de ventas no se presentan como documento fiscal.**

- **Referenciación por código + nombre** en todos los reportes.

- **Alcance del Usuario común (v2.2, G11):** solo consulta y exporta movimientos de su **sucursal activa**; la exportación en **CSV y XLSX** exige el permiso explícito `report.export`.

- **Alcance por empleado (B3, B4):** en REP-02 el **Cajero** opera con el mismo filtro fijo e inamovible por su propio `EMP-XXX` en la sucursal activa; **Supervisor y Administrador** ven el consolidado de la sucursal activa, con selector por empleado o consolidado.

### 12.3. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| 05 Inventario | Datos de movimientos y existencias. |
| 06 POS | Datos de ventas. |
| 07 Caja | Datos de sesiones, movimientos, cajas huérfanas e intervenciones. |
| 08 Finanzas | Datos de ingresos, gastos, categorías, CMV. |
| 09 Notificaciones | Reporte de auditoría incluido en CONF-05; enlaces desde notificaciones. |
| 11 Configuración | Exportación de auditoría usa REP-07. |

### 12.4. Pendientes específicos del módulo

- **Exportación en PDF**: pendiente.

- **Exportación programada por correo**: futuro.

- **Reportes con gráficos avanzados**: pendiente.

- **Reportes personalizados por el usuario (constructor)**: fuera de alcance.

- **Comparación entre periodos con variación porcentual**: parcial.

- **Exportación multi-hoja en Excel**: pendiente.

- **Exportación en segundo plano con notificación**: pendiente.

- **Programación de reportes recurrentes**: futuro.

- **Reporte consolidado multi-sucursal de inventario**: pendiente de decisión.

- **Reporte de márgenes por producto con gráficos**: pendiente.

- **Reportes de tendencia por categoría**: pendiente.

- **Reportes por rango horario**: pendiente.

- **Filtros por etiquetas / clientes**: pendiente (requiere cliente registrado).

- **Exportación con nombre de archivo configurable**: pendiente.

- **Marca de agua en exportaciones**: pendiente.

- **Firma digital de exportaciones**: fuera de alcance.

- **Retención configurable de exportaciones**: pendiente.

- **Límite de exportaciones por plan**: nota reservada.

- Definir el **contenido exacto del reporte de auditoría** exportable.

- Definir un **reporte de cajas con intervención y cierres por tercero** (incluido en el reporte de caja o como reporte propio).

---

## §13. Módulo 11 — Seguridad, auditoría y configuración

### 13.1. Catálogo de pantallas

| ID | Pantalla | Tipo |
|---|---|---|
| CONF-01 | Configuración — General (hub) | Pantalla |
| CONF-02 | Configuración — Negocio (absorbe la edición de la sucursal única) | Pantalla |
| CONF-03 | Configuración — Métodos de pago | Pantalla |
| CONF-04 | Configuración — Seguridad | Pantalla |
| CONF-05 | Auditoría — Historial de operaciones | Pantalla |
| CONF-06 | Auditoría — Detalle de operación | Drawer / pantalla |
| CONF-07 | Configuración — Sesiones activas | Pantalla / pestaña |
| CONF-08 | Configuración — Método de pago (crear / editar) | Drawer |
| CONF-09 | Configuración — Confirmar cambio de modo (hacia arriba habilitado con aviso) | Modal |
| CONF-11 | Configuración — Comprobantes e impresión (A4 opcional, impresora térmica) | Pantalla (prevista) |

### 13.2. Decisiones cerradas clave

- **Configuración es un hub**: no duplica funcionalidad, la enlaza.

- **La moneda es fija una vez que existen movimientos.**

- **El modo de operación** (dos flags) se actualiza automáticamente al crear entidades; el cambio manual hacia abajo se bloquea.

- **El método Efectivo no se puede archivar.**

- **Los métodos de pago archivados se conservan en ventas históricas.**

- **Los métodos de pago globales se pueden desactivar por sucursal** desde SUC-05.

- **Los parámetros de seguridad tienen valores por defecto sensatos.**

- **Cambiar seguridad no afecta retroactivamente** a sesiones ni contraseñas existentes.

- **2FA está fuera de alcance** en el MVP.

- **El Propietario puede cerrar cualquier sesión** de su negocio, con registro de responsable y motivo.

- **El cierre de sesión voluntario se bloquea si hay caja abierta**; el empleado debe cerrar la caja o solicitar intervención.

- **El cierre forzado o la revocación de sesión no cierra la caja**: la deja en estado huérfano y dispara el flujo de recuperación e intervención (§2.5).

- **El bloqueo de una cuenta es administrativo**: tras 5 intentos fallidos no existe desbloqueo automático por tiempo.

- **Los parámetros de inactividad de POS son configurables**: 15 minutos por defecto, 45 minutos como opción para terminales controladas.

- **El PIN de acceso rápido tiene 6 dígitos**, se almacena con hash y solo desbloquea una sesión vigente en una terminal registrada.

- **"Recordar dispositivo" no está disponible para empleados** en terminales POS compartidas; el registro de terminales sí está permitido.

- **La auditoría es inmutable** y se conserva por 12 meses.

- **Solo se auditan operaciones sensibles** (catálogo §13.3). Las ventas normales no se auditan.

- **La auditoría es consultable, filtrable y exportable.**

- **La configuración no elimina entidades**: archiva o desactiva.

- **Auditoría exportable (B13):** el reporte de auditoría exportable incluye las columnas **Valor Anterior** y **Valor Nuevo** únicamente en los registros de eventos que impliquen modificaciones operativas o financieras sensibles (por ejemplo, cambio de precio de un producto, ajuste de inventario o cambio de permisos). El resto de eventos se exportan sin esas columnas.

- **Edición de la sucursal única (B14, E9):** centraliza en **Configuración → Negocio (`CONF-02`)**, que absorbe los campos operativos de la sucursal (dirección y teléfono del comprobante) mientras el negocio opere con una sola sucursal. `SUC-04` se utiliza únicamente con `sucursalesMultiples` activo.

- **Cambio manual de modo hacia arriba (B15):** desde **`CONF-09`** se permite activar manualmente los modos "Con empleados" y "Con sucursales", mediante un modal de confirmación que advierte explícitamente que la habilitación activa los módulos correspondientes y que no se revierte automáticamente al archivar registros.

- **Comprobante (B1):** ticket térmico de **80 mm** por defecto (adaptativo a 58 mm). El formato A4 queda únicamente como opción configurable en `CONF-02` / `CONF-11` para exportaciones e historial.

### 13.3. Catálogo de operaciones auditadas

AUTH (login exitoso/fallido, bloqueo, desbloqueo, restablecimiento, regeneración, vinculación/desvinculación/reasignación de teléfono, cierre de sesión forzado, cambio de PIN, bloqueo y desbloqueo de PIN, recuperación de caja al iniciar sesión), SUC (creación, edición, archivado, reactivación, cambio de configuración), EMP (creación, edición, archivado, reactivación, creación de cuenta, cambio de rol, reasignación de teléfono, deshabilitar/habilitar cuenta, revocación de sesiones), Roles (creación, cambio de permisos, eliminación), PROD (creación, edición, archivado, reactivación, categorías, cambio de precio, cambio de costo), INV (movimiento manual, ajuste, creación/envío/recepción/cancelación de transferencia), POS (cancelación, devolución, cancelación de caja cerrada, cambio de método de reembolso, operación pendiente de recuperación, resolución de operación pendiente), CAJ (apertura, cierre, cierre por tercero, movimiento manual, diferencia ≠ 0, caja huérfana, intervención requerida, arqueo por tercero), FIN (creación de gasto/ingreso, anulación, categoría), REP (exportación), NOT (cambio de preferencias), CONF (cambio de configuración, seguridad, métodos de pago, modo).

### 13.4. Dependencias con otros módulos

| Módulo | Dependencia |
|---|---|
| Todos | La auditoría registra operaciones de todos los módulos. |
| 00 AUTH | Los parámetros de seguridad se aplican aquí: contraseñas, tokens, bloqueo de cuenta, inactividad de POS y PIN. |
| 01 Inicio | Los cambios de configuración del negocio se reflejan aquí. |
| 02 Sucursales | La sucursal única se gestiona desde Configuración → Negocio. |
| 03 Empleados | Roles y permisos se enlazan desde Configuración; el estado de cuenta se administra en EMP-05. |
| 04 Productos | Categorías viven solo en Productos; Configuración no ofrece entrada a PROD-05. |
| 08 Finanzas | Categorías financieras se enlazan desde Configuración. |
| 09 Notificaciones | Preferencias se enlazan desde Configuración. |

### 13.5. Pendientes específicos del módulo

- **2FA (autenticación de dos factores)**: futuro.

- **Expiración de sesión por inactividad en la web** (no en POS): pendiente.

- **Cierre automático de sesión inactiva en la web**: pendiente. En POS se decidió explícitamente **no cerrar la sesión**: solo se bloquea la interfaz (§2.7).

- **Historial de sesiones** (no solo activas): pendiente.

- **Contingencia de desbloqueo de cuentas sin Administrador disponible**: pendiente.

- **Delegación del desbloqueo de cuentas** a otro rol: pendiente.

- **Rotación o expiración del PIN** de acceso rápido: pendiente.

- **Política de retención de auditoría configurable**: pendiente (MVP: 12 meses).

- **Exportación de auditoría en PDF**: pendiente.

- **Notificaciones al Propietario por operaciones sensibles**: pendiente.

- **Delegación de `audit.view` a otros roles**: pendiente.

- **Delegación de `config.manage` a otros roles**: pendiente.

- **Múltiples monedas**: fuera de alcance.

- **Impuestos y datos fiscales**: fuera de alcance.

- **Configuración de comprobantes** (formato, logo, leyendas): pendiente.

- **Configuración de impresora térmica**: pendiente.

- **Idiomas de la interfaz**: pendiente.

- **Modo oscuro**: pendiente.

- **Marca blanca / personalización visual**: fuera de alcance.

- **Backup y restauración manual**: pendiente.

- **Exportación completa de datos del negocio**: pendiente.

- **Eliminación de la cuenta del negocio**: pendiente.

- **Límite de operaciones auditadas por plan**: nota reservada.

- **Auditoría de lectura de datos sensibles**: fuera de alcance.

- **Configuración de zona horaria por sucursal**: fuera de alcance.

- Definir el **alcance exacto de la auditoría** (confirmar catálogo §13.3).

---

## §14. Decisiones transversales consolidadas

Estas decisiones atraviesan varios módulos y deben respetarse en todos.

| # | Decisión | Módulos afectados |
|---|---|---|
| T1 | Identificadores estables por entidad, autogenerados, inmutables, secuenciales por negocio | 02, 03, 04, 05, 06, 07, 08, 09, 10, 11 |
| T2 | Referenciación por **código + nombre** en todos los reportes, historial y auditoría | Todos |
| T3 | **No eliminación**: solo archivar o anular | 02, 03, 04, 05, 06, 07, 08, 09 |
| T4 | **Inmutabilidad** de movimientos, ventas confirmadas, sesiones cerradas, auditoría | 05, 06, 07, 08, 11 |
| T5 | **Una sola sesión activa** por empleado; la revocación invalida el acceso pero no cierra la caja ni la operación en curso | 00, 03, 06, 07, 11 |
| T6 | **Una sola caja abierta** por empleado; la caja pertenece al empleado y puede sobrevivir a la sesión | 00, 03, 06, 07 |
| T7 | **Sucursal activa** por sesión (implícita, seleccionada o bloqueada según número de sucursales) | 03, 05, 06, 07, 08, 10 |
| T8 | **Sucursal predeterminada** opcional | 03, 00, 06 |
| T9 | **Distinción ingreso comercial vs. flujo de efectivo** | 06, 07, 08, 10 |
| T10 | **Catálogo global de productos, inventario por sucursal** | 02, 04, 05, 06 |
| T11 | **Métodos de pago globales, heredables y personalizables por sucursal** | 02, 06, 07, 11 |
| T12 | **Tokens independientes** por propósito (verificación, recuperación, invitación, OTP) | 00, 03 |
| T13 | **Modo del negocio como dos flags persistentes** | 01, 02, 03, 11 |
| T14 | **Visibilidad de secciones basada en datos**, no en intención | 01, 02, 03 |
| T15 | **Notificaciones como punteros** con resolución automática | 09, todos los módulos emisores |
| T16 | **Resolución manual de notificaciones** solo en excepciones explícitas (pendiente de definición) | 07, 09 |
| T17 | **Comprobante de venta simple sin validez fiscal** con leyenda obligatoria | 02, 06, 11 |
| T18 | **El dashboard nunca se muestra vacío** | 01 |
| T19 | **Los reportes son de solo consulta** y nunca modifican datos | 10 |
| T20 | **El encabezado contextual es obligatorio** en todo reporte | 10 |
| T21 | **La auditoría se limita a operaciones sensibles** (catálogo cerrado) | 11 |
| T22 | **Configuración es un hub**, no duplica funcionalidad | 11 |
| T23 | **Valores por defecto sensatos** en seguridad y configuración | 00, 11 |
| T24 | **Cambio hacia abajo del modo bloqueado** sin archivar entidades | 02, 03, 11 |
| T25 | **Parámetros de seguridad no retroactivos** | 00, 11 |
| T26 | **Sesión y caja tienen ciclos de vida independientes**: revocar una sesión no cierra la caja ni altera su saldo | 00, 03, 06, 07, 11 |
| T27 | **Las operaciones sobreviven a la sesión**: se preservan, se bloquean y se recuperan con reautenticación e idempotencia | 00, 06, 08, 11 |
| T28 | **Bloquear la terminal no es cerrar la sesión ni cerrar la caja**: son tres mecanismos con responsabilidades distintas | 00, 06, 07, 11 |
| T29 | **"Recordar dispositivo" no aplica a empleados en POS compartido**; el registro de terminales sí está permitido | 00, 06, 11 |
| T30 | **El bloqueo de cuenta es administrativo**: no expira solo y el desbloqueo queda auditado | 00, 03, 11 |
| T31 | **La disposición de los widgets del dashboard es personalizable** por el Administrador: se reorganizan, ocultan, eliminan y restauran; la preferencia persiste por cuenta y hay preset inicial por modo de negocio | 01 |
| T32 | **El dashboard ofrece vistas temporales Hoy, Semana y Mes** que recalculan los indicadores operativos | 01 |
| T33 | **El tour de primer uso es un mecanismo de onboarding opcional** orientado a completar acciones reales, no solo a señalar la interfaz; se asocia al Usuario, no al dispositivo | 01, 03, 04, 06 |
| T34 | **Administrador y Usuario común se especifican por separado**: ninguna capacidad se presume compartida | Todos |
| T35 | **Solo el Administrador puede modificar la interfaz** (disposición y visibilidad de widgets); el Usuario común no puede modificarla en este MVP | Todos |
| T36 | **El dashboard del Usuario común es de vistas fijas por rol** (Cajero, Almacenista, Supervisor), sin edición de layout | 01 |
| T37 | **Toda consulta y vista del Usuario común se aísla por sucursal activa** (contexto de sucursal, aplicado a T7) | Todos |
| T38 | **El rango temporal por defecto del dashboard es Hoy**; Semana y Mes son periodos calendario (lunes en curso y día 1 en curso), no ventanas móviles | 01 |
| T39 | **El empleado sin sucursales asignadas ve un estado vacío estándar y bloqueante** en POS, Caja e Inventario, con leyenda de contacto al Administrador | 03, 05, 06, 07 |
| T40 | **El comprobante POS es un ticket térmico de 80 mm por defecto** (adaptativo a 58 mm); A4 solo como opción de exportación/historial | 06, 11 |

---

## §15. Inventario global de pantallas

### 15.1. Conteo por módulo

| Módulo | Pantallas funcionales | Overlays / drawers / modales | Total de artefactos |
|---|---|---|---|
| 00 — Autenticación | 16 | 3 (pasos AUTH-13/AUTH-14, sección PIN) | 19 |
| 01 — Inicio | 4 | 5 (variantes, overlay, panel, tour) | 9 |
| 02 — Sucursales | 5 | 2 (drawer, modal) | 7 |
| 03 — Empleados | 5 | 7 (pestañas, drawers, modales) | 12 |
| 04 — Productos | 4 | 2 (drawer, modal) | 6 |
| 05 — Inventario | 9 | 3 (modales) | 12 |
| 06 — POS | 7 | 4 (modales, overlays) | 11 |
| 07 — Caja | 9 | 1 (modal) | 10 |
| 08 — Finanzas | 6 | 4 (drawers, modales) | 10 |
| 09 — Notificaciones | 2 | 1 (componente global) | 3 |
| 10 — Reportes | 6 | 1 (modal) | 7 |
| 11 — Configuración | 8 | 2 (drawer, modal) | 10 |
| **Total** | **81** | **35** | **116** |

**Nota:** las cifras son indicativas. En Figma, muchos drawers y modales serán **variantes de componentes** compartidos, no frames independientes. El número de frames a dibujar será considerablemente menor.

### 15.2. Componentes globales reutilizables

A definir en el sistema de diseño antes de dibujar pantallas:

- Barra superior (con campana, selector de sucursal, perfil).

- Navegación lateral.

- Drawer y modal.

- Tabla con filtros y paginación.

- Encabezado contextual de reporte.

- Selector de sucursal activa.

- Tarjetas de indicadores.

- Formularios con validación en línea.

- Confirmaciones destructivas.

- Badges de estado y prioridad.

- Componentes de checkout (POS).

- Componentes de caja (apertura, movimientos, cierre).

- Pantalla de bloqueo de terminal (inactividad y revocación de sesión).

- Panel de cajas huérfanas e intervenciones.

- Estado de cuenta del empleado (EMP-05).

- Selector de rango temporal (Hoy / Semana / Mes).

- Overlay de tour guiado.

- Modo edición y reordenamiento de widgets (INICIO-08).

- Drawer lateral de administración de widgets (pestañas Ocultos / Eliminados y botón "Restablecer disposición predeterminada").

- Variantes de dashboard del Usuario común por rol (Cajero, Almacenista, Supervisor).

- Comprobante POS (ticket 80 mm por defecto, adaptativo a 58 mm, A4 en opciones).

---

## §16. Registro consolidado de pendientes

**Propósito:** identificar todos los pendientes abiertos al ver el sistema completo. **No se resuelven aquí.** Se organizan por categoría para facilitar su resolución posterior.

### 16.1. Categoría A — Entidades faltantes en el modelo

Estas entidades aparecen implícitamente en varios módulos pero **no tienen módulo propio**. Su ausencia genera deudas que atraviesan 3+ módulos.

| # | Entidad faltante | Dónde aparece | Módulos afectados |
|---|---|---|---|
| A1 | ~~**Cliente**~~ **(Pospuesta a Post-MVP/Fiscal en v2.3):** el MVP mantiene "Nombre de cliente" como texto libre opcional en POS; la entidad queda para la fase posterior | POS (nombre libre), Reportes (búsqueda por cliente), Finanzas (historial) | 06, 08, 10 |
| A2 | ~~**Proveedor**~~ **(Pospuesta a Post-MVP/Fiscal en v2.3):** el MVP mantiene "Proveedor / Concepto" como texto libre opcional en Gastos; la entidad queda para la fase posterior | Finanzas (pagos), Inventario (reposición), Reportes | 05, 08, 10 |
| A3 | **Orden de compra** | Inventario (reposición), Finanzas (gastos) | 05, 08 |
| A4 | **Cuenta por pagar / cobrar** | Finanzas | 08 |
| A5 | **Impuesto / tasa** | Productos, POS, Finanzas, Reportes, Fiscal | 04, 06, 08, 10 |
| A6 | **Comprobante fiscal** | Módulo futuro | 02, 04, 06, 08, 10, 11 |
| A7 | **Datos fiscales del negocio y del cliente** | Módulo futuro | 02, 06, 11 |
| A8 | **Plan / suscripción** | Límites en todos los módulos | Todos |
| A9 | **Dispositivo recordado / sesión histórica** | AUTH, POS | 00, 06, 11 |
| A10 | **Notificación enviada por correo / push** | Módulo futuro | 09 |

**Actualización v2.0:** el registro de terminal POS quedó definido y "recordar dispositivo" quedó descartado para empleados (§2.7). El historial de sesiones (no solo activas) sigue pendiente.

### 16.2. Categoría B — Decisiones que bloquean Figma

Estas decisiones deben cerrarse **antes** de empezar a dibujar pantallas, porque afectan la estructura visual de múltiples frames.

| # | Decisión | Módulos afectados | Impacto |
|---|---|---|---|
| B1 | ~~Formato y tipo de impresora del comprobante (térmica 58/80 mm vs. A4)~~ | 06, 11 | **Cerrado en v2.3:** ticket térmico 80 mm por defecto (adaptativo 58 mm); A4 solo opción de `CONF-02` / `CONF-11` |
| B2 | ~~Auto-cierre de POS-03 (tiempo, comportamiento)~~ | 06 | **Cerrado en v2.3:** 3 segundos; omisión inmediata con tap/clic o "Imprimir comprobante"; redirige a POS-01 |
| B3 | ~~Visibilidad de ventas por empleado en POS-05~~ | 06, 10 | **Cerrado en v2.3:** Cajero con filtro fijo e inamovible `EMP-XXX` en la sucursal activa |
| B4 | ~~Visibilidad de ventas por empleado en REP-02~~ | 06, 10 | **Cerrado en v2.3:** Supervisor y Administrador con selector por empleado o consolidado de la sucursal activa (Cajero: alcance fijo `EMP-XXX`, igual que POS-05) |
| B5 | ~~Si el dashboard permite filtro de fecha (hoy / semana / mes)~~ | 01 | **Cerrado en v2.1:** se implementan Hoy, Semana y Mes (§3.6) |
| B6 | ~~Si el dashboard permite personalización de widgets~~ | 01 | **Cerrado en v2.1:** disposición personalizable, sin indicadores nuevos; también se permite ocultar y eliminar (§3.5) |
| B7 | ~~Vista de dashboard para el **Usuario común**~~ | 01, 03 | **Cerrado en v2.2:** vistas fijas por rol (Cajero, Almacenista, Supervisor), layout no modificable (§3.9, INICIO-09) |
| B8 | ~~Si el empleado puede ver su historial de accesos en AUTH-06~~ | 00, 03 | **Cerrado en v2.3:** excluido de AUTH-06; permanece en EMP-05 (EMP-11) |
| B9 | ~~Si el POS bloquea por inactividad y con qué tiempo~~ | 00, 06, 11 | **Cerrado en v2.0:** se bloquea; 15 min por defecto, 45 configurable (§2.7) |
| B10 | ~~Si el POS permite "recordar dispositivo"~~ | 00, 06, 11 | **Cerrado en v2.0:** no para empleados; registro de terminal sí (§2.7) |
| B11 | ~~Tiempo de auto-cierre de la celebración tras primera venta~~ | 01 | **Cerrado en v2.1:** 5 segundos (§3.8) |
| B12 | ~~Comportamiento visual de empleado con 0 sucursales en POS/Caja/Inventario~~ | 03, 05, 06, 07 | **Cerrado en v2.3:** empty state estándar y bloqueante con leyenda y botón de contacto (T39) |
| B13 | ~~Definir si el reporte de auditoría exportable incluye valores anteriores/nuevos~~ | 11 | **Cerrado en v2.3:** columnas Valor Anterior / Valor Nuevo solo en eventos sensibles |
| B14 | ~~Si la sucursal única se edita desde Configuración → Negocio o desde SUC-04~~ | 02, 11 | **Cerrado en v2.3:** centralizado en Configuración → Negocio (`CONF-02`); SUC-04 solo con `sucursalesMultiples` |
| B15 | ~~Si el "modo del negocio" se puede cambiar manualmente hacia arriba desde Configuración~~ | 11 | **Cerrado en v2.3:** habilitado en `CONF-09` con modal de confirmación y advertencia de que no se revierte al archivar |

### 16.3. Categoría C — Decisiones que bloquean implementación (pero no Figma)

| # | Decisión | Módulos afectados |
|---|---|---|
| C1 | ~~Política de complejidad de contraseña detallada~~ — **cerrado en v2.0:** mínimo 8, 1 mayúscula, 1 número, sin símbolos obligatorios (§2.9) | 00, 11 |
| C2 | ~~Duración exacta de los tokens~~ — **cerrado en v2.0:** 24 h / 2 h / 72 h / 5 min (§1.4, §2.9) | 00, 11 |
| C3 | ~~Comportamiento exacto de sesión única~~ — **cerrado en v2.0:** la sesión anterior se invalida; la caja y la operación no se cancelan (§2.4, §2.6) | 00, 03, 06 |
| C4 | ~~Política de desbloqueo tras intentos fallidos~~ — **cerrado en v2.0:** bloqueo administrativo, sin desbloqueo automático (§2.8) | 00, 11 |
| C5 | Vinculación retroactiva de gastos "no vinculados" a caja | 07, 08 |
| C6 | Resolución manual de notificación de diferencia de caja | 07, 09 |
| C7 | Tratamiento de existencias de productos archivados | 04, 05, 06 |
| C8 | Alcance exacto de la personalización de precios por sucursal | 02, 04, 06 |
| C9 | Si la cancelación de venta de caja cerrada requiere también aprobación de Supervisor | 06, 07 |
| C10 | Alcance de la auditoría (confirmar catálogo §13.3) | 11 |
| C11 | Política de retención de auditoría (¿12 meses fijos o configurable?) | 11 |
| C12 | Si los "gastos no vinculados" bloquean el cierre de mes | 08 |
| C13 | Si el "modo del negocio" puede cambiar manualmente hacia arriba | 11 |
| C14 | Consistencia de mensaje de "0 sucursales" en todos los módulos operativos | 03, 05, 06, 07 |
| C15 | Si el inventario de productos archivados se puede transferir | 04, 05 |

### 16.4. Categoría D — Pendientes post-MVP (documentados, no bloquean)

| # | Pendiente | Módulos afectados |
|---|---|---|
| D1 | Comprobante fiscal (factura, CFDI, DTE) | 02, 04, 06, 08, 10, 11 |
| D2 | Datos fiscales del negocio y del cliente | 02, 06, 11 |
| D3 | Integración con autoridad tributaria | 06, 11 |
| D4 | Impuestos por producto | 04, 06, 08 |
| D5 | Multimoneda | Todos |
| D6 | Jerarquía de sucursales | 02, 10 |
| D7 | Límite de sucursales/empleados/productos/movimientos/notificaciones/exportaciones por plan | 02, 03, 04, 05, 09, 10 |
| D8 | Invitación por SMS | 03 |
| D9 | 2FA obligatorio | 00, 03, 11 |
| D10 | Biometría (el "recordar dispositivo" quedó descartado para empleados) | 00, 06, 11 |
| D11 | Expiración de sesión por inactividad en la web | 00, 11 |
| D12 | Delegación de administración de roles | 03 |
| D13 | Permisos granulares por acción | 03 |
| D14 | Historial de cambios de rol/permisos | 03 |
| D15 | Restricciones de horario por empleado | 03 |
| D16 | Rol u horario distinto por sucursal | 03 |
| D17 | Transferencia de propiedad / múltiples Propietarios | 00, 03, 11 |
| D18 | Variantes de producto | 04, 05, 06 |
| D19 | Kits / combos / productos compuestos | 04, 06 |
| D20 | Importación masiva de productos | 04 |
| D21 | Múltiples imágenes por producto | 04 |
| D22 | Códigos de barras múltiples | 04 |
| D23 | Unidades de medida con fracciones | 04, 06 |
| D24 | Atributos personalizados por producto | 04 |
| D25 | Etiquetas / tags libres | 04, 10 |
| D26 | Productos con receta / insumos | 04, 05 |
| D27 | Umbral de stock mínimo por sucursal | 04, 05, 09 |
| D28 | Reorden automático / sugerencia de compra | 05 |
| D29 | Conteo cíclico programado | 05 |
| D30 | Historial de ajustes con aprobación | 05 |
| D31 | Inventario por lote / vencimiento | 05 |
| D32 | Transferencias con costo de envío | 05 |
| D33 | Recepción con escaneo de código de barras | 05 |
| D34 | Integración con proveedores para reposición | 05 |
| D35 | Edición de transferencias Pendientes | 05 |
| D36 | Recepción parcial de transferencias | 05 |
| D37 | Transferencias multi-origen / multi-destino | 05 |
| D38 | Pago dividido (split payment) | 06 |
| D39 | Descuentos por línea | 06 |
| D40 | Envío del comprobante por correo | 06 |
| D41 | Comprobante de devolución imprimible | 06 |
| D42 | Folio por sucursal | 06 |
| D43 | Venta libre (monto manual) | 06 |
| D44 | Integración con pasarela de pago | 06, 08 |
| D45 | Reembolso a tarjeta mediante pasarela | 06 |
| D46 | Cliente registrado / historial de compras | 06, 08, 10 |
| D47 | Impresión A4 configurable | 06, 11 |
| D48 | Modo offline con sincronización | 06 |
| D49 | Sesión compartida en POS con cambio rápido de cajero | 06 |
| D50 | Reapertura de sesión cerrada | 07 |
| D51 | Edición / cancelación de movimientos manuales | 07 |
| D52 | Arqueo parcial | 07 |
| D53 | Múltiples cajeros en la misma caja física | 07 |
| D54 | Impresión / envío del resumen de cierre | 07 |
| D55 | Conciliación con extractos bancarios | 07, 08 |
| D56 | Integración con básculas / lectores de billetes | 07 |
| D57 | Alertas automáticas por diferencias recurrentes | 07, 09 |
| D58 | Fondo inicial configurable por sucursal | 07 |
| D59 | Límite de monto en caja antes de depósito | 07 |
| D60 | Notificación push al Propietario por diferencia | 07, 09 |
| D61 | Cuentas por pagar / cobrar | 08 |
| D62 | Gastos recurrentes / programados | 08 |
| D63 | Presupuestos por categoría | 08 |
| D64 | Adjuntar comprobantes a gastos | 08 |
| D65 | Aprobación de gastos por rol | 08 |
| D66 | Centro de costo por sucursal | 08 |
| D67 | Proyecciones financieras | 08 |
| D68 | Comparación visual entre periodos | 08, 10 |
| D69 | Notificaciones al Propietario por gastos anómalos | 08, 09 |
| D70 | Cierre contable mensual / anual | 08 |
| D71 | Integración con contabilidad externa | 08 |
| D72 | Canal de correo en notificaciones | 09 |
| D73 | Canal push en notificaciones | 09 |
| D74 | Resumen diario / semanal por correo | 09 |
| D75 | Notificaciones por usuario (cada empleado configura las suyas) | 09 |
| D76 | Centro de notificaciones con búsqueda avanzada | 09 |
| D77 | Notificaciones de actualizaciones del sistema | 09 |
| D78 | Plantillas personalizables de notificación | 09 |
| D79 | Integración con Slack / Teams / WhatsApp | 09 |
| D80 | Historial exportable de notificaciones | 09 |
| D81 | Retención configurable de notificaciones | 09 |
| D82 | Supresión temporal ("no molestar") | 09 |
| D83 | Reconocimiento de patrones (alertas inteligentes) | 09 |
| D84 | Motor de reglas configurable por el usuario | 09 |
| D85 | Modo "solo críticas" | 09 |
| D86 | Exportación en PDF | 10 |
| D87 | Exportación programada por correo | 10 |
| D88 | Reportes con gráficos avanzados | 10 |
| D89 | Constructor de reportes por el usuario | 10 |
| D90 | Exportación multi-hoja en Excel | 10 |
| D91 | Exportación en segundo plano con notificación | 10 |
| D92 | Reporte consolidado multi-sucursal de inventario | 10 |
| D93 | Reporte de márgenes por producto con gráficos | 10 |
| D94 | Reportes de tendencia por categoría | 10 |
| D95 | Reportes por rango horario | 10 |
| D96 | Filtros por etiquetas / clientes | 10 |
| D97 | Nombre de archivo configurable | 10 |
| D98 | Marca de agua en exportaciones | 10 |
| D99 | Firma digital de exportaciones | 10 |
| D100 | Retención configurable de exportaciones | 10 |
| D101 | 2FA en Configuración | 11 |
| D102 | Historial de sesiones (no solo activas) | 11 |
| D103 | Exportación de auditoría en PDF | 11 |
| D104 | Notificaciones al Propietario por operaciones sensibles | 09, 11 |
| D105 | Delegación de `audit.view` | 11 |
| D106 | Delegación de `config.manage` | 11 |
| D107 | Configuración de comprobantes (formato, logo, leyendas) | 11 |
| D108 | Configuración de impresora térmica | 11 |
| D109 | Idiomas de la interfaz | Todos |
| D110 | Modo oscuro | Todos |
| D111 | Marca blanca / personalización visual | 11 |
| D112 | Backup y restauración manual | 11 |
| D113 | Exportación completa de datos del negocio | 11 |
| D114 | Eliminación de la cuenta del negocio | 11 |
| D115 | Auditoría de lectura de datos sensibles | 11 |
| D116 | Zona horaria por sucursal | 02, 11 |

### 16.5. Categoría E — Hallazgos nuevos del análisis global

Estos hallazgos **solo aparecen al ver el sistema completo** y no estaban identificados en ningún módulo individual.

| # | Hallazgo y descripción | Módulos afectados |
|---|---|---|
| E1 | ~~**No existe un módulo de Cliente.** POS captura "nombre libre" pero no hay entidad Cliente.~~ **Cerrado en v2.3:** POS mantiene "Nombre de cliente" como texto libre opcional; la entidad Cliente queda formalmente pospuesta a la fase Post-MVP/Fiscal. | 06, 08, 10 |
| E2 | ~~**No existe un módulo de Proveedor.**~~ **Cerrado en v2.3:** Gastos mantienen "Proveedor / Concepto" como texto libre opcional; la entidad Proveedor queda formalmente pospuesta a la fase Post-MVP/Fiscal. | 05, 08, 10 |
| E3 | **El "modo del negocio" como dos flags.** Aunque el documento base lo corrige, ningún módulo operativo (POS, Caja, Inventario) lo consulta explícitamente. Debe formalizarse en una regla transversal. | 01, 02, 03, 11 |
| E4 | ~~**El "cierre de sesión no cierra la caja" genera una asimetría:** el Propietario puede forzar el cierre de sesión de un cajero, pero el cajero debe cerrar su caja antes. **No está definido qué pasa si el cajero está ausente y hay caja abierta.**~~ **Resuelto en v2.0:** la caja queda huérfana, se recupera al iniciar sesión y escala a intervención por tiempo (§2.4, §2.5). | 07, 11 |
| E5 | **La cancelación de venta de caja cerrada** requiere Propietario, pero no está claro qué pasa si **no hay caja abierta en el momento de la cancelación** (ajuste de caja explícito ¿cómo se registra?). | 06, 07 |
| E6 | **La anulación de gasto "no vinculado"** no genera movimiento de caja. Pero si el gasto se vinculó retroactivamente (pendiente), la anulación debería generar el reverso correspondiente. **Regla no definida.** | 07, 08 |
| E7 | **La notificación de diferencia de caja** no se puede resolver manualmente en el MVP, pero la diferencia no se "corrige" retroactivamente. **La notificación podría quedar abierta indefinidamente.** | 07, 09 |
| E8 | **La notificación de "empleado sin sucursales"** se resuelve al asignar sucursal, pero no está claro si el empleado puede consultar el dashboard mientras tanto. **Regla no definida.** | 01, 03, 09 |
| E9 | ~~**La sucursal única** se gestiona desde Configuración, pero **no hay una pantalla definida** para editarla.~~ **Cerrado en v2.3:** no se crea una pantalla nueva; `CONF-02` absorbe los campos operativos de la sucursal (dirección y teléfono del comprobante) mientras exista una sola sucursal (§4.2, §13.2). | 02, 11 |
| E10 | ~~**El "modo Con empleados sin sucursales"** permite empleados sin sucursales múltiples.~~ **Cerrado en v2.3:** en modo Con empleados sin sucursales se asigna implícitamente `SUC-001` a todos los módulos operativos y de caja; los selectores de sucursal quedan ocultos (§4.2). | 01, 02, 03 |
| E11 | **Los reportes de finanzas** dependen del CMV, que depende del costo. Pero **el costo puede cambiar después de la venta**. El MVP congela el costo en la línea, pero **no está definido qué pasa si el producto no tenía costo al momento de la venta y se agrega después**. | 04, 06, 08, 10 |
| E12 | **La auditoría de 12 meses** es una decisión MVP, pero **no hay política de archivado** después de ese plazo. **Decisión pendiente.** | 11 |
| E13 | **Parcialmente resuelto en v2.0:** el cierre por tercero exige arqueo completo, motivo y auditoría (§2.5). **Sigue abierto** a quién se atribuye la diferencia de caja resultante: al cajero ausente, al usuario que cierra o como diferencia sin responsable. | 07, 11 |
| E14 | ~~**La "una sesión activa por empleado"** se formaliza en AUTH, pero **no está definido el comportamiento del POS si el empleado es revocado en medio de una venta**. ¿Se pierde el carrito? ¿Se bloquea la venta?~~ **Resuelto en v2.0:** la venta se preserva, la terminal se bloquea y se recupera con reautenticación (§2.6). | 00, 06 |
| E15 | ~~**La "una caja abierta por empleado"** y **"una sesión activa por empleado"** interactúan: si el empleado cierra sesión sin cerrar caja, ¿queda la caja abierta huérfana? ¿Quién la cierra? **Regla no definida.**~~ **Resuelto en v2.0:** existen estados huérfana, requiere intervención, pendiente de arqueo y cerrada; el Propietario puede cerrar por tercero con arqueo (§2.5, §9.2). | 00, 03, 07 |
| E16 | **La exportación de 50,000 filas** es un límite, pero **no está definido qué pasa si el usuario necesita más**. ¿Se fragmenta? ¿Se ofrece exportación en segundo plano? ¿Se bloquea? | 10 |
| E17 | **El historial de exportaciones** conserva metadatos por 90 días, pero **no está definido si se puede "regenerar" una exportación** cuyos filtros originales ya no son válidos (por ejemplo, si cambió el nombre del producto). | 10 |
| E18 | **Los métodos de pago archivados** se conservan en ventas históricas, pero **no está definido qué pasa si un método de pago se archiva y luego se reactiva**. ¿Las ventas históricas siguen mostrando el método original? | 06, 11 |
| E19 | **La "categoría Ventas" implícita** en Finanzas no tiene código `CATF-XXX`. Esto puede generar inconsistencia en reportes que muestran todas las categorías. **Decisión pendiente.** | 08, 10 |
| E20 | ~~**El "modo Con sucursales"** requiere 2+ sucursales.~~ **Cerrado en v2.3:** al archivar sucursales hasta quedar una activa, el flag `sucursalesMultiples` permanece en `Sí`; `SUC-01` sigue visible en el menú principal con etiqueta de estado (una sola sucursal activa) para permitir reactivaciones (§4.2). | 01, 02, 03, 11 |

### 16.6. Categoría F — Pendientes nuevos identificados en la versión 2.0

Al cerrar los conflictos del Módulo 00 aparecieron decisiones secundarias que conviene dejar registradas.

| # | Pendiente | Módulos afectados | Origen |
|---|---|---|---|
| F1 | Contingencia cuando no hay Administrador disponible para desbloquear una cuenta | 00, 03, 11 | C4 |
| F2 | Delegación temporal del desbloqueo de cuentas a otro rol | 00, 03 | C4 |
| F3 | Validación operativa de los tiempos de caja huérfana (2 / 24 / 48 h) y su configuración por sucursal | 00, 07, 11 | E4 / E15 |
| F4 | Atribución de la diferencia de caja en un cierre por tercero | 07, 11 | E13 |
| F5 | ¿Una caja huérfana puede reasignarse a otro empleado o solo cerrarse por tercero? | 00, 03, 07 | E15 |
| F6 | Qué movimientos autorizados puede recibir una caja huérfana sin sesión activa | 00, 07, 08 | E15 |
| F7 | Escalamiento cuando el Propietario no atiende una caja en intervención | 07, 09, 11 | E15 |
| F8 | Tiempo máximo de una operación POS pendiente de recuperación | 06, 09 | E14 |
| F9 | Conciliación de pagos inciertos cuando la pasarela no responde | 06, 08 | E14 |
| F10 | Rotación o expiración del PIN de acceso rápido | 00, 11 | B9 |
| F11 | Historial completo de sesiones (no solo activas) | 00, 11 | A9 |

### 16.7. Categoría G — Decisiones de la etapa Usuario común (cerrada en v2.2)

Estos pendientes nacieron de la transición documental de §1.8. La versión 2.2 los adopta como **decisiones tomadas** y los conserva en el registro, cerrados, para mantener la trazabilidad.

| # | Pendiente | Módulos afectados | Origen |
|---|---|---|---|
| G1 | ~~Definir la vista de dashboard del Usuario común: contenido, indicadores y permisos~~ **(Cerrado en v2.2:** vistas fijas por rol, layout no modificable, §3.9**)** | 01, 03 | B7 |
| G2 | ~~Definir si la personalización de widgets aplica al Usuario común y con qué límites~~ **(Cerrado en v2.1:** el Usuario común no puede modificar su interfaz en este MVP; la personalización aplica solo al Administrador, §3.5, W6**)** | 01, 03 | B6 |
| G3 | ~~Definir si los filtros Hoy / Semana / Mes aplican a todas las vistas del Usuario común~~ **(Cerrado en v2.2:** aplican acotados a la sucursal activa y al propio EMP-XXX del Cajero, §3.6, §3.9 UC7–UC8**)** | 01, 03 | B5 |
| G4 | ~~Definir qué widgets pueden ocultarse o eliminarse (queda permitido en general) y si un widget eliminado se puede restaurar~~ **(Cerrado en v2.2:** críticos solo ocultables; opcionales ocultables y eliminables; restauración por pestaña Eliminados y botón global, §3.5, W7**)** | 01 | W1–W9 |
| G5 | ~~Definir la sincronización entre dispositivos de la preferencia de widgets y si existe una disposición por negocio como valor inicial~~ **(Cerrado en v2.2:** persistencia en backend por cuenta; preset inicial por modo de negocio, §3.5, W4, W8, W9**)** | 01, 11 | W4 |
| G6 | ~~Definir el rango de fecha por defecto y la semántica de "Semana" y "Mes"~~ **(Cerrado en v2.2:** defecto "Hoy"; Semana = semana calendario (lunes en curso); Mes = mes calendario en curso; §3.6, RF6–RF9**)** | 01 | RF1–RF9 |
| G7 | ~~Definir la secuencia del tour y los mecanismos de omisión y reinicio~~ **(Cerrado en v2.2:** secuencia por rol (Administrador y Usuario común); botón "Saltar tour" con modal de confirmación; reinicio desde AUTH-06 o centro de ayuda; §3.7, ON9–ON12**)** | 01 | ON1–ON12 |
| G8 | ~~Definir si el tour aplica al Usuario común y en qué momento de su incorporación~~ **(Cerrado en v2.1:** aplica a todo tipo de Usuario; es opcional y se asocia al Usuario, no al dispositivo, §3.7, ON7)** | 01, 03 | ON1–ON8 |
| G9 | ~~Definir el comportamiento de la celebración con movimiento reducido (la omisión antes de los 5 segundos está permitida y la primera venta es por Usuario, §3.8, CE4–CE5)~~ **(Cerrado en v2.2:** bajo `prefers-reduced-motion` se desactiva el movimiento y se muestra toast/tarjeta estático; omisión con tap fuera, Escape o botón (X); §3.8, CE6–CE7**)** | 01 | CE1–CE7 |
| G10 | ~~Especificar las vistas propias del Usuario común en los módulos 02 a 11~~ **(Cerrado en v2.2:** formularios simplificados, acciones restringidas, estados vacíos con contacto al Administrador; §1.8**)** | Todos | §1.8 |
| G11 | ~~Definir los permisos del Usuario común sobre consulta, reportes y exportaciones~~ **(Cerrado en v2.2:** consulta y exportación acotadas a la sucursal activa; XLSX/CSV exige permiso explícito `report.export`; §1.8**)** | 10, 11 | §1.8 |
| G12 | ~~Definir el alcance del perfil propio del Usuario común (AUTH-06)~~ **(Cerrado en v2.2:** identificación en lectura, gestión de PIN (AUTH-15), teléfono vinculado y preferencias de accesibilidad + reinicio del tour; §1.8**)** | 00, 03 | §1.8 |

---

## §17. Cierre y siguiente paso

### 17.1. Estado del documento

- **12 módulos especificados** en estructura común: catálogo de pantallas, decisiones cerradas, dependencias, pendientes.

- **40 decisiones transversales consolidadas** que deben respetarse en toda la implementación.

- **116 artefactos de interfaz** inventariados (81 pantallas + 35 overlays/drawers/modales/pestañas).

- **Pendientes registrados:** 10 entidades faltantes (A1 y A2 pospuestas formalmente a la fase Post-MVP/Fiscal; A9 parcialmente resuelta), 15 decisiones que bloqueaban Figma (**B1 a B15 cerradas**), 15 que bloqueaban implementación (C1 a C4 cerradas), 116 post-MVP, 20 hallazgos globales (E1, E2, E4, E9, E10, E14, E15 y E20 cerrados; E13 parcial), 11 pendientes de la versión 2.0 (F1 a F11) y 12 de la etapa Usuario común (G1 a G12, cerradas).

- **Alcance:** §2 a §13 corresponden al Administrador. La especificación del Usuario común queda definida en §1.8, §3.6, §3.9 y §16.7 (Categoría G cerrada en v2.2).

### 17.2. Priorización recomendada para resolver pendientes

**Antes de Figma (bloqueantes):**

1. ~~Categoría B completa~~ **(Categoría B cerrada en v2.3)**.

2. ~~Categoría E, hallazgos E1, E2, E9, E10, E20~~ **(cerrados en v2.3)**.

3. ~~Decisión sobre el rol del Cliente en el MVP~~ **(resuelta en v2.3: texto libre en MVP; entidad pospuesta a Post-MVP/Fiscal)**.

**Antes de implementación (no bloquean Figma, pero sí código):**

4. Categoría C, salvo C1 a C4 (ya cerradas).

5. Categoría E, hallazgos E5, E6, E7, E11, E13, E16, E17, E18, E19.

6. Categoría F completa (F1 a F11).

7. Diseño detallado de las vistas del Usuario común por módulo (Categoría G ya cerrada en v2.2).

**Post-MVP (documentar y priorizar después):**

8. Categoría D completa.

9. Categoría A, entidades A3, A4, A5, A8, A9, A10 (dependen del crecimiento del negocio).

### 17.3. Siguiente paso recomendado

**Recomiendo resolver en este orden:**

1. **Categoría B cerrada en v2.3** (las decisiones que bloqueaban Figma quedan resueltas, incluidos E1, E2, E9, E10 y E20).

2. **Decidir el alcance del MVP** con respecto a las entidades faltantes (Cliente, Proveedor, Plan).

3. **Actualizar el catálogo de pantallas** con las pantallas que falten por las decisiones anteriores (por ejemplo, si se incluye Cliente, se agrega un módulo 12).

4. **Iniciar Figma** por el orden recomendado en el mensaje inicial: sistema de navegación y componentes globales → dashboard → catálogo de productos → terminal POS.

5. **Documentar las decisiones transversales** en un documento de arquitectura separado, para que el equipo de implementación no tenga que releer toda la especificación.

6. **Revisar la Categoría F** antes de implementar el Módulo 00, porque contiene las aristas operativas que aún no tienen respuesta (contingencia de desbloqueo, atribución de diferencias y tiempos definitivos).

7. **Desarrollar la etapa del Usuario común** por el orden propuesto en §1.8: dashboard, POS del cajero, Caja del cajero, Inventario del Almacenista y, después, perfil, notificaciones y consultas. La Categoría G quedó cerrada en v2.2; falta el diseño detallado por módulo.