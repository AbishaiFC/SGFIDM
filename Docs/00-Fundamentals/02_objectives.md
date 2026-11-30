# Objetivos

## Contexto

SGFIDM, anteriormente denominado SGFI, se encuentra en una fase 2 y **no parte de cero**. Se apoya en el backend heredado y en la aplicación Angular existente, además del conocimiento y las reglas de negocio documentadas durante la fase 1. El trabajo consiste en consolidar ese producto, revisar sus brechas y ampliarlo de acuerdo con la visión vigente de SGFIDM.

Los componentes previstos para esta fase son el backend, la PWA, la aplicación móvil y la página promocional. Su estado de partida y las decisiones de transición se describen en [Fase 2: SGFIDM y nuevo repositorio](phase-2-sgfidm.md). Los objetivos de este documento expresan resultados deseados; no afirman que ya estén implementados.

## Prioridad de validación del producto

La prioridad de validación de usuarios y capacidades será **Empleado → Administrador → Multitienda**:

1. **Empleado:** validar primero el flujo operativo mínimo de una persona que registra ventas y consulta o selecciona productos dentro de un negocio y una sucursal.
2. **Administrador:** una vez validado ese flujo, comprobar las tareas necesarias para administrar usuarios, productos, inventario, ventas y supervisión del mismo negocio.
3. **Multitienda:** después de validar la operación básica y la administración en una sucursal, ampliar la validación a la gestión de varias sucursales y a la información consolidada.

Esta secuencia establece qué flujo se valida primero; no elimina al administrador del producto ni descarta el alcance multitienda. Para probar la operación del empleado podrán ser necesarias funciones mínimas de configuración administrativa, pero la primera validación se centrará en el uso operativo del empleado y no dependerá de completar la gestión multitienda.

## Objetivo general

Consolidar y evolucionar el producto heredado de SGFI como SGFIDM, un ERP ligero con punto de venta para microempresas, pequeñas empresas y emprendedores, integrando en una experiencia coherente la administración del negocio y su operación comercial. La fase deberá aprovechar y evaluar el código existente, atender las necesidades ampliadas de la visión del producto y reducir las barreras de adopción asociadas con herramientas fragmentadas, complejidad y hardware especializado.

## Objetivos específicos

1. **Consolidar la base heredada.** Revisar el backend y la aplicación Angular existentes, conservar las capacidades y reglas de negocio útiles, corregir incompatibilidades y completar la migración al producto y repositorio de la fase 2.
2. **Integrar la operación comercial.** Definir y ofrecer un flujo coherente para gestionar sucursales, usuarios y permisos, productos, existencias, ventas, caja y movimientos financieros, preservando la trazabilidad de las operaciones.
3. **Mejorar el control del negocio.** Proporcionar reportes y consultas que ayuden a supervisar ventas, inventario, caja, ingresos y gastos por periodo, sucursal y usuario, de acuerdo con los permisos correspondientes.
4. **Reducir barreras de hardware y uso.** Permitir la búsqueda y selección de productos sin requerir un lector dedicado, y contemplar el uso de la cámara del dispositivo compatible para leer códigos de barras; presentar las tareas mediante interfaces adecuadas a los usuarios del negocio.
5. **Completar los canales previstos.** Evolucionar la aplicación Angular heredada hacia la PWA de administración y operación, desarrollar la aplicación móvil para las tareas de mostrador, y establecer la página promocional como canal público del producto.
6. **Atender la conectividad inestable.** Definir y desarrollar el comportamiento offline y la sincronización entre los clientes y el backend, con medidas que eviten duplicar o perder operaciones al recuperar la conexión.
7. **Elevar la confiabilidad y protección.** Validar la autorización por usuario y sucursal, la consistencia entre ventas, pagos, existencias y caja, y la protección de datos; acompañar los flujos principales con pruebas verificables.
8. **Preparar una entrega mantenible.** Documentar contratos, operación y estado de cada componente, y establecer validación y despliegue independientes para que los proyectos puedan evolucionar sin perder coherencia como producto.

## Resultados que orientan la fase

Los objetivos se considerarán atendidos cuando:

- el producto de la fase 2 se construya sobre una evaluación explícita de lo heredado, en vez de duplicarlo o asumir que todo está completo;
- el flujo operativo del empleado se valide primero, seguido por la administración de un negocio y, posteriormente, por la gestión multitienda;
- los flujos principales de gestión y venta estén definidos de extremo a extremo y sean coherentes entre clientes y backend;
- las cuatro piezas previstas tengan responsabilidades claras y un estado verificable, distinguiendo lo entregado de lo pendiente;
- las afirmaciones sobre seguridad, operación offline, sincronización y calidad estén respaldadas por comportamiento y evidencia, no solo por documentación;
- la documentación refleje las decisiones vigentes y permita reconocer qué pertenece al historial de la fase 1.

Estos resultados orientan el trabajo y no sustituyen los criterios de aceptación detallados de cada funcionalidad ni los hitos de la [Hoja de ruta de la fase 2](../planning/phase-2-roadmap.md).

## Continuidad con la fase 1

La fase 1 documentó objetivos de levantamiento de requerimientos, diseño de vistas, gestión básica de inventario y ventas, lectura de códigos de barras, persistencia, autenticación y evaluación de usabilidad. Estos objetivos explican el origen del producto y se conservan como antecedentes; no describen por sí solos la meta de la fase 2.

La fase 2 conserva ese núcleo donde siga siendo válido, parte del código heredado y amplía el alcance hacia una solución integrada con sucursales, usuarios y permisos, caja, control financiero, reportes, clientes web y móvil, promoción y operación con conectividad inestable. El estado real de las capacidades se documenta por separado en [Funcionalidades](00-fundamentos/features/INDEX.md) y [Estructura del repositorio](../implementation/repository-structure.md).

## Relaciones

- [Visión del producto](00_vision.md): definición y capacidades deseadas.
- [Problemática que aborda SGFIDM](01_problem.md): necesidad que motiva los objetivos.
- [Fase 2: SGFIDM y nuevo repositorio](phase-2-sgfidm.md): componentes y estado de partida.
- [Usuarios objetivo](target-users.md): personas a quienes sirven los objetivos.
- [Alcance y límites](03_alcance.md): límites funcionales vigentes e históricos.
- [Hoja de ruta de la fase 2](../planning/phase-2-roadmap.md): frentes, dependencias e hitos.
- [Registro de riesgos](../planning/risk-register.md): riesgos que pueden afectar los resultados.

## Fuentes

- [Visión del producto](00_vision.md).
- [Problemática que aborda SGFIDM](01_problem.md).
- [Fase 2: SGFIDM y nuevo repositorio](phase-2-sgfidm.md).
- [Hoja de ruta de la fase 2](../planning/phase-2-roadmap.md).
- `Proyecto SFGI Terminado.docx.md`, secciones I.I, I.II y IV.I.IV; objetivos históricos de la fase 1.
