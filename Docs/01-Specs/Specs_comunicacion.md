# Guía de Voz, Tono y UX Writing para INKO: Manual de Microcopy y Comunicación con el Usuario

## 1. Filosofía de Comunicación y Voz de Marca

El sistema **INKO** es una plataforma ERP y punto de venta transaccional de alta densidad, diseñada para acompañar a los microempresarios en la gestión y formalización de sus negocios. Su arquitectura visual adopta un lenguaje monocromático y funcional donde la claridad del dato prima sobre la ornamentación. Por ello, la redacción de los textos dentro de la aplicación (_microcopy_) constituye el eje vertebrador de la experiencia de usuario y garantiza que la alta densidad de información no genere fatiga cognitiva.

### El Tono Formal-Amigable de INKO

Para construir una relación de confianza, serenidad y alta eficiencia operativa con el usuario, la comunicación en INKO se rige por un tono **formal pero amigable**:

- **Formalidad y Respeto Profesional**: Se dirigen las instrucciones de forma clara, directa y rigurosa. Se utiliza un tratamiento respetuoso y profesional, descartando modismos regionales, infantilizaciones o un exceso de coloquialismos.
- **Cercanía y Empatía (Amigable)**: El sistema se expresa con calidez constructiva. Cuando ocurre una falla o un bloqueo operativo, INKO explica la situación sin culpar al usuario y ofrece de inmediato una ruta de solución clara.
- **Alineación con la Interfaz Monocromática**: En INKO, el color no compite con el dato y se reserva exclusivamente para transmitir estados semánticos de retroalimentación. En este entorno, el texto sostiene la jerarquía visual mediante la familia tipográfica Inter y una escala limpia que va desde títulos hasta etiquetas tabulares.

## 2. Principios Transversales de Redacción UI

### 2.1. Regla de Oro: "Un color, un significado · Siempre con texto o icono"

Ningún mensaje, estado o advertencia dentro de INKO debe depender únicamente del color para transmitir su significado, garantizando la conformidad con los estándares de accesibilidad WCAG 2.1. Todo elemento de retroalimentación (como tarjetas de notificación, insignias o bordes de campos) debe estar acompañado obligatoriamente por un texto explícito o un icono representativo de la iconografía estándar del sistema (_Material Symbols Outlined_).

### 2.2. Identificación Transaccional Rigurosa (`Código + Nombre`)

En un entorno comercial de alta rotación, la imprecisión genera errores en inventario y descuadres de caja. Toda referencia a una entidad en diálogos, avisos, reportes e historiales debe incluir el código autogenerado e inmutable seguido del nombre de la entidad:

- **Sucursales**: `SUC-001 · Centro`
- **Empleados / Usuarios**: `EMP-003 · Carlos Mendoza`
- **Productos**: `PROD-014 · Harina de Trigo 1kg`
- **Ventas**: `VTA-0282`
- **Cajas**: `CAJ-010`
- **Transferencias**: `TRF-0018`

### 2.3. Acciones Claras en Verbos Infinitivos Directos

Los botones y enlaces de acción deben declarar con absoluta precisión qué sucederá al interactuar con ellos. Se descartan términos genéricos como "OK", "Siguiente" o "Continuar" cuando la acción tiene un propósito específico.

- **Acciones recomendadas**: `Imprimir comprobante`, `Aceptar e iniciar sesión`, `Guardar cambios`, `Realizar arqueo y cierre`, `Reintentar cobro`.
- **Acciones desaconsejadas**: `Ok`, `Continuar`, `Haz clic aquí`, `Procesar`.

## 3. Guía de Redacción por Componentes y Mensajes del Sistema

### 3.1. Mensajes de Error y Validaciones (`#A9442E` / `error-container`)

Los mensajes de error en INKO comunican el incidente con sobriedad. El sistema adopta un tono terracota desaturado (`#A9442E`) para evitar generar sensaciones de alarma injustificada.

#### Estructura Tríadica del Mensaje de Error

1. **Qué ocurrió**: Descripción directa del inconveniente.
2. **Por qué ocurrió** (cuando aporte contexto útil): Causa inmediata de la interrupción.
3. **Cómo solucionarlo**: Instrucción explícita de la acción de recuperación.

#### Formularios e Insumos (`Text Field`)

El texto de ayuda (_helper text_) en estado de error se ubica debajo del campo con un borde de 1.5 px en terracota:

**Campo obligatorio**: _Este campo es obligatorio._

**Contraseña no conforme**: _La contraseña debe incluir al menos 8 caracteres, 1 letra mayúscula y 1 número._

**Stock insuficiente**: _No hay suficientes existencias en la sucursal activa. Disponibles: 4 unidades._

#### Errores Críticos y Bloqueos de Cuenta

Tras 5 intentos fallidos de acceso, la cuenta se bloquea de forma administrativa sin temporizador automático:

**Bloqueo administrativo**: _Has alcanzado el límite de 5 intentos fallidos. Por seguridad, la cuenta ha sido bloqueada. Contacta al Administrador del negocio para solicitar el desbloqueo._

### 3.2. Advertencias y Mensajes Informativos (`#8A6414` / `#33566E`)

#### Advertencias Operativas (`#8A6414` / Prioridad Media)

Anticipan situaciones que requieren atención antes de convertirse en un bloqueo transaccional.

**Invitación por expirar**: _La invitación para el empleado EMP-005 expira en 24 horas. Puedes reenviarla desde el módulo de empleados._

**Caja huérfana detectada**: _Existe una sesión de caja (CAJ-004) abierta sin sesión activa. Elige si deseas recuperar tu caja o realizar el arqueo y cierre._

#### Notas Informativas (`#33566E` / Prioridad Baja)

Brindan contexto operativo para mantener la consistencia de los datos del negocio.

**Productos sin costo registrado**: _Tienes 2 productos en el catálogo sin costo de adquisición registrado. La utilidad bruta se calculará como estimada._

**Sucursal sin dirección**: _La sucursal SUC-001 no tiene dirección registrada. Se recomienda completarla para la emisión de comprobantes._

### 3.3. Mensajes de Éxito, Confirmación y Celebración (`#3E6B4F`)

En INKO se aplica el principio: **"El éxito confirma, no celebra en exceso"**. Las acciones cotidianas requieren confirmaciones sobrias que no interrumpan el flujo de trabajo.

#### Confirmaciones de Operación

**Transferencia recibida**: _La transferencia TRF-0018 ha sido recibida e ingresada al inventario de la sucursal._

**Ajuste registrado**: _El ajuste de existencias para PROD-089 se guardó correctamente._

#### Modal de Confirmación de Venta (POS-03)

Tras completar un cobro en el punto de venta, la pantalla POS-03 presenta la confirmación durante **3 segundos** con redirección automática a la terminal limpia (POS-01).

**Encabezado**: _¡Venta completada!_

**Detalle**: _Venta VTA-0301 por $ 450.00 en efectivo._

**Leyenda de auto-cierre**: _Volviendo a la terminal en 3 segundos..._

**Acciones inmediatas**: `[Imprimir comprobante (80 mm)]` | `[Nueva venta]`

#### Celebración de la Primera Venta (Microinteracción Especial)

Se dispara **una sola vez por usuario** al registrar su primera venta personal en la plataforma.

- **Duración**: Cierre automático a los 5 segundos (o mediante clic fuera, tecla `ESC` o botón `(X)`).
- **Modo estándar**: Tarjeta festiva con animación sutil.
- **Modo Movimiento Reducido (**`**prefers-reduced-motion**`**)**: Tarjeta estática de alta legibilidad con icono de logro.
- **Texto**: _¡Felicitaciones! Has registrado tu primera venta en INKO. Tu negocio ya está operando._

### 3.4. Diálogos y Modales de Confirmación (`Dialog`)

Los diálogos emergentes se organizan de acuerdo con el nivel de riesgo de la acción.

#### Diálogo de Confirmación Estándar (`Variant=confirm`)

- **Icono**: `?` sobre fondo neutro.
- **Título**: _¿Confirmar cierre de caja?_
- **Cuerpo**: _Se registrará el conteo físico de $ 2,400.00 con una diferencia de $ 0.00 en la sesión CAJ-012._
- **Acciones**: `[Cancelar]` (Foco predeterminado) | `[Confirmar cierre]`

#### Diálogo Destructivo o Irreversible (`Variant=destructive`)

- **Icono**: `!` sobre contenedor terracota (`#F3E2DB`).
- **Título**: _¿Anular el gasto GAS-014?_
- **Cuerpo**: _Esta acción registrará un reverso inmutable en la contabilidad y no se podrá deshacer. Especifica el motivo de la anulación._
- **Acciones**: `[Cancelar]` (**Foco inicial obligatorio para evitar eliminaciones accidentales**) | `[Anular gasto]` (Botón en terracota `#A9442E`)

### 3.5. Estados Vacíos (_Empty States_ - Regla T18/T39)

De acuerdo con las decisiones del proyecto, **ninguna pantalla debe mostrarse vacía sin una vía de acción**. Cuando no existen registros o el usuario carece de permisos o sucursales asignadas, se utiliza un contenedor estructurado.

#### Estructura del Empty State

1. **Icono**: Ilustración simétrica de 56 × 56 px sobre fondo neutro.
2. **Título informativo**: Estado real de la sección.
3. **Mensaje orientador**: Razón por la cual se presenta el estado y qué paso sigue.
4. **Acción primaria**: Botón directo para resolver o iniciar la actividad.

#### Ejemplos de Microcopy para Estados Vacíos

##### Catálogo de productos sin registros

**Título**: _Sin productos registrados todavía_

**Mensaje**: _Agrega tu primer producto para comenzar a vender en el punto de venta e ingresar existencias._

**Acción primaria**: `[Registrar primer producto]`

##### Empleado sin sucursal asignada (Estado bloqueante - Regla T39)

**Título**: _Sin sucursal asignada_

**Mensaje**: _Tu cuenta no tiene una sucursal operativa asignada. Contacta al Administrador del negocio para configurar tu acceso a caja e inventario._

**Acción primaria**: `[Contactar al Administrador]`

##### Historial de ventas sin coincidencias en filtros

**Título**: _No se encontraron ventas_

**Mensaje**: _No hay ventas registradas para la sucursal activa en el periodo o filtro de empleado seleccionado._

**Acción primaria**: `[Restablecer filtros]`

### 3.6. Notificaciones In-App (`NOT-01` / `Notification`)

Las notificaciones del sistema actúan como punteros hacia tareas accionables. Cada tarjeta cuenta con un acento lateral de 4 px según su prioridad, manteniendo el fondo neutro de la interfaz.

#### Formato Estándar de Redacción

- **Etiqueta superior (CAPS)**: `PRIORIDAD ALTA` | `PRIORIDAD MEDIA` | `PRIORIDAD BAJA` | `ÉXITO`
- **Mensaje**: Texto directo de 1 a 2 líneas incorporando los identificadores de entidad.
- **Acción contextual**: Enlace de derivación (`Ver detalle →`).

```
┌─┐
│ │ PRIORIDAD ALTA
│ │ Caja con diferencia en el cierre (-$120.00) en sucursal Centro.
│ │ Ver detalle →                                           [Cerrar]
└─┘
```

## 4. Taxonomía y Glosario de Términos Estándar

Para mantener una voz coherente en todos los módulos de INKO, se establece el uso obligatorio de los siguientes términos normalizados:

|   |   |   |
|---|---|---|
|Término Aprobado|Término No Aprobado / Evitar|Definición y Contexto Operativo|
|**Administrador / Propietario**|Admin, Jefe, Owner|Usuario con permisos totales sobre la configuración y administración del negocio.|
|**Usuario común**|Empleado básico, User|Colaborador con rol de Cajero, Almacenista, Supervisor o rol personalizado.|
|**Sucursal activa**|Local actual, Tienda|Sucursal sobre la cual se ejecutan las operaciones del turno presente.|
|**Caja huérfana**|Caja abandonada, Caja abierta|Caja que permanece abierta sin una sesión de usuario activa asociada.|
|**Arqueo y cierre por tercero**|Cierre forzado, Cierre admin|Procedimiento de cierre ejecutado por un usuario autorizado sobre la caja de otro colaborador.|
|**Comprobante de venta**|Factura, Ticket fiscal, Recibo|Comprobante emitido en ticket térmico de 80 mm con la leyenda obligatorio _"No válido como factura"_.|
|**Fondo inicial**|Caja chica, Base|Monto en efectivo ingresado por el cajero al momento de abrir la sesión de caja.|
|**Ingreso comercial**|Venta, Flujo de dinero|Registro contable del resultado de la venta confirmada (distinto del efectivo físico).|
|**Flujo de efectivo**|Dinero de ventas, Movimiento|Entrada o salida real de dinero físico en la caja de la sucursal.|

## 5. Matriz Comparativa de Redacción (Do's & Don'ts)

|   |   |   |   |
|---|---|---|---|
|Escenario UI|Redacción Correcta (INKO Style)|Redacción Incorrecta (A Evitar)|Motivo de la Norma|
|**Error en formulario**|_Este campo es obligatorio._|_¡Error! Olvidaste llenar esto._|Mantiene el respeto y elimina exclamaciones innecesarias.|
|**Eliminar entidad**|_¿Eliminar el rol Supervisor? Los empleados asignados deberán ser reubicados._|_¿Estás seguro? Esta acción borrará todo._|Otorga contexto operativo y especifica la entidad.|
|**Cierre de sesión con caja**|_No puedes cerrar sesión con una caja abierta. Realiza el cierre o solicita intervención._|_Error de sistema. Cierra tu caja primero._|Orienta sobre la ruta de solución de forma empática.|
|**Confirmación de cobro**|_Venta VTA-0149 cobrada con éxito._|_¡Felicidades! Cobro realizado perfectamente._|Evita felicitaciones innecesarias en operaciones repetitivas.|
|**Error de autenticación**|_Código de empleado o contraseña incorrectos._|_El usuario no existe o la clave está mal._|Proporciona seguridad y neutralidad en el acceso.|
|**Sin coincidencias**|_No se encontraron productos que coincidan con "Harina"._|_Sin resultados._|Otorga claridad sobre el término buscado.|

## 6. Lista de Verificación de Calidad para Redacción UI

Antes de integrar un texto en los prototipos de diseño o en el código de producción de INKO, debe verificarse el cumplimiento de los siguientes puntos:

1. ¿El texto incluye el código de entidad (`SUC-XXX`, `EMP-XXX`, `VTA-XXX`) cuando corresponde?
2. ¿Se respeta el principio _"Un color, un significado · Siempre con texto o icono"_?
3. ¿Los botones emplean verbos en infinitivo que describen la acción exacta?
4. ¿El mensaje de error indica qué ocurrió y cómo resolverlo sin culpar al usuario?
5. ¿El tratamiento es profesional, claro y amigable sin recurrir a tecnicismos oscuros ni coloquialismos?