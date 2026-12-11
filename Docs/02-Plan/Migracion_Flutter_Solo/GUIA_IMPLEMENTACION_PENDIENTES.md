# Guía paso a paso para terminar SGFIDM Mobile

Guía práctica para completar el MVP Flutter del modo **Solo**, partiendo del estado actual del repositorio. Está escrita para que una persona que empieza a programar pueda seguir el trabajo en pasos pequeños, comprobar cada resultado y saber qué significa el código que escribe.

Esta guía complementa, pero no sustituye, los tickets. El ticket define el alcance obligatorio; esta guía explica cómo convertirlo en código y cómo comprobarlo.

## 1. Qué significa «terminar la app»

El objetivo es que la aplicación móvil:

1. Se abra en Android y muestre las pantallas del MVP en un teléfono de referencia de **360 × 800 dp**.
2. Permita recorrer las rutas del flujo Solo, usando el `NavigationDrawer` y el botón Atrás de Android.
3. Presente los datos que entregan los repositorios/ViewModels; no datos de ejemplo inventados dentro de las pantallas.
4. Permita probar los flujos principales con los datos mock/seed del proyecto.
5. Respete el diseño y los flujos del PWA como referencia funcional, adaptados a controles móviles.
6. Supere `flutter analyze`, las pruebas de cada ticket, la comprobación visual en 320/360 dp y el build Android.

**Límite importante:** en este repositorio `Backend/` es un marcador de posición, no un servicio ejecutable. «Funcional» en esta etapa significa funcional con las fuentes mock/locales que ya existen. No significa que la aplicación pueda autenticar usuarios reales contra un servidor productivo, ni que pueda imprimir o escanear con hardware real si esos plugins/backend aún no se han incorporado.

El backlog F6 se mantiene fuera de alcance: INV-09..12, CONF-06/08/09, roles/empleados/sucursales completos, impresión térmica real, escáner nativo y exportación XLSX.

## 2. Estado que se encontró al preparar esta guía

El reporte adjunto comparó el historial Git, el árbol local, el checklist y los archivos Flutter. La conclusión práctica es:

- Hay **87 tickets** en total. F0, F1 y F2 suman 56.
- El historial confirmado (`HEAD`) deja pendientes los 31 tickets F3, F4, F5 y F7.
- En el árbol local, los estados de esos tickets fueron cambiados a `hecho`; sin embargo, solo FL-F3-01 y FL-F3-02 tienen su checklist interno cerrado. Los otros 29 tienen todas o casi todas sus casillas sin marcar.
- El código de F3–F7 existe en buena parte como cambios locales no confirmados. Es un **borrador que se debe revisar y probar**, no evidencia automática de que el ticket esté terminado.
- El resumen al final de `CHECKLIST.md` y el progreso de `README.md` no corresponden a la tabla actual ni al historial.
- Hay brechas funcionales concretas: el guard bloquea `/inventory`, varias rutas no coinciden con la matriz, algunos formularios solo tienen callbacks, y el golden test es un placeholder.

Por lo tanto, **no borres ni reemplaces cambios locales para seguir esta guía**. Primero mira el panel Source Control o ejecuta `git status --short`. Conserva el trabajo existente, abre cada archivo y compáralo con sus criterios; completa la pieza que falte y solo entonces marca el ticket como hecho. Si el trabajo local no está confirmado, no asumas que otra persona ya lo recibió.

La tabla de `CHECKLIST.md` es la guía operativa para elegir tickets, pero sus estados deben reconciliarse con la evidencia: ticket, código, test y checklist de cierre. No marques un ticket `hecho` solo porque aparezca así en una fila.

## 3. Preparación: abrir, ejecutar y reconocer el proyecto

### 3.1 Abrir la carpeta correcta

En VS Code abre la carpeta `Frontend/Mobile`, no la carpeta `Frontend/PWA`. El PWA es una referencia de lectura y no se modifica para estos tickets.

En una terminal PowerShell situada en la raíz del repositorio:

```powershell
Set-Location .\Frontend\Mobile
flutter --version
flutter pub get
flutter analyze
flutter test
```

`flutter pub get` descarga/resuelve los paquetes declarados en `pubspec.yaml`. No cambies versiones para silenciar un error. El README de migración indica Flutter 3.47.7 y Dart 3.13.5; el workflow local de CI encontrado fija Flutter 3.24.0, por lo que esa discrepancia debe resolverse en FL-F7-03.

Si un comando falla antes de comenzar a compilar, guarda el texto completo del error. Corrige el primer error que aparece y vuelve a correr el mismo comando. No sigas con una pantalla cuyo proyecto ni siquiera pasa el análisis.

### 3.2 Qué significa cada palabra del código

| Palabra | Explicación sencilla | Ejemplo de este proyecto |
|---|---|---|
| Variable | Un nombre que guarda un valor. | `bool _loading = false;` recuerda si se está guardando un formulario. |
| Función | Una acción con nombre que se puede ejecutar. | `Future<void> _submit() async` envía los datos de un formulario. |
| Clase | Un molde para crear un objeto o widget. | `LoginPage` describe la pantalla de login. |
| Widget | Una pieza visual de Flutter. | `Text`, `ListView`, `Scaffold`, `SfTextField`. |
| Parámetro | Un dato que se entrega a una función o widget. | `email` y `password` que recibe `onLogin`. |
| Callback | Una función que una pantalla recibe para pedirle a otra capa que haga algo. | `onSave` conecta el botón Guardar con el repositorio/ViewModel. |
| Repositorio | La capa que lee/escribe datos mock, locales o del API. | `ProductsRepository.listProducts(...)`. |
| ViewModel | La capa que prepara datos y acciones para una pantalla. | `DashboardViewModel.load()`. |
| Test | Código que comprueba automáticamente un comportamiento. | `login_page_test.dart` pulsa el botón y comprueba el resultado. |
| Golden test | Test que compara una captura de pantalla con una imagen aprobada. | `matchesGoldenFile(...)`. |
| `async` / `await` | Permiten esperar una tarea que toma tiempo, como leer o guardar datos. | `await widget.onSave?.call(...)`. |
| `?` en un tipo | El valor puede ser `null`, es decir, no estar definido. | `String? _error;`. |
| `!` después de un valor | Se afirma que el valor no es `null`. Usarlo solo después de comprobarlo. | `_error!` dentro de una rama donde `_error != null`. |

### 3.3 Arquitectura: dónde va cada responsabilidad

Sigue esta dirección; una pantalla no debe convertirse en una base de datos:

```text
Pantalla / widget
    ↓ lee estado y llama acciones
ViewModel
    ↓ aplica reglas o coordina operaciones
Use case / política de dominio
    ↓ solicita datos
Repositorio
    ↓
Seed mock / caché Drift / API
```

- `lib/presentation/pages/`: pantallas.
- `lib/presentation/viewmodels/`: estado y acciones de pantallas.
- `lib/domain/entities/`: entidades y tipos de negocio.
- `lib/domain/usecases/`: reglas de negocio puras, sin widgets ni acceso a Flutter.
- `lib/data/repositories/`: contratos e implementaciones de acceso a datos.
- `lib/core/router/`: rutas y redirecciones.
- `test/`: pruebas espejo de `lib/`.

No agregues un `Text('Producto de prueba')` o una lista fija en el widget para aparentar que ya hay integración. Si hace falta un dato de ejemplo, debe proceder del seed/mock mediante el repositorio existente.

## 4. Protocolo para completar un ticket sin perder trabajo

Repite estos pasos **para un solo ticket a la vez**. La regla del proyecto es «un agente = un ticket».

### Paso 1: elegir ticket y comprobar dependencias

1. Abre `CHECKLIST.md`.
2. Elige un ticket que esté pendiente y cuyas dependencias estén hechas. Si un ticket dice `hecho` pero su código o test no pasa, trátalo como no cerrado y documenta el estado real antes de continuar.
3. Abre `TICKETS/FL-XX-YY.md` y lee objetivo, alcance, criterios, dependencias y comando de test.
4. No elijas F6: está explícitamente fuera del MVP.

### Paso 2: marcar el trabajo en curso

En el ticket elegido, actualiza solamente estos metadatos:

```yaml
estado: en_curso
agente: <tu nombre>
actualizado: <AAAA-MM-DD>
```

Usa el nombre real de quien hace el trabajo y la fecha actual. No cambies los metadatos de tickets ajenos.

### Paso 3: inspeccionar antes de escribir

1. Abre el archivo principal indicado por el ticket.
2. Si ya existe, identifica qué hace y qué criterios le faltan. **No lo sustituyas por una versión nueva sin revisar sus cambios.**
3. Abre su test y ejecútalo. Un test que solo comprueba que la pantalla no lanza una excepción no necesariamente valida el comportamiento del ticket.
4. Abre el ViewModel/repositorio que alimenta la vista y verifica sus métodos y tipos. Usa el nombre y la firma que realmente existan en ese archivo; no inventes una API.
5. Lee las secciones de Specs/Figma/PWA indicadas en el ticket. Usa el PWA como referencia, pero implementa controles móviles.

### Paso 4: implementar el comportamiento

Trabaja solamente en el archivo principal y el test del alcance. Puedes modificar archivos estrechamente necesarios solo si el ticket o el código existente requiere esa conexión y las reglas del ticket lo permiten. No edites otros tickets, la tabla completa, FASES, ni el PWA.

Un formulario típico de este proyecto tiene estas piezas:

```dart
final _emailController = TextEditingController();
bool _loading = false;
String? _error;

Future<void> _submit() async {
  setState(() {
    _loading = true;
    _error = null;
  });
  try {
    await widget.onLogin?.call(
      _emailController.text.trim(),
      _passwordController.text,
    );
  } on AuthException catch (error) {
    final message = error.code == AuthErrorCode.invalidCredentials
        ? 'Credenciales inválidas'
        : 'No se pudo completar la operación';
    if (mounted) setState(() => _error = message);
  } finally {
    if (mounted) setState(() => _loading = false);
  }
}
```

Cómo se usa:

1. Declara un controller por campo de texto que necesite conservarse mientras la pantalla está abierta.
2. Declara `_loading` para deshabilitar el botón durante el guardado y evitar dos envíos.
3. Declara `_error` para mostrar el error de forma visible.
4. En `_submit`, valida campos, activa carga, llama el callback/ViewModel/repositorio y siempre apaga la carga. Importa `AuthException` y `AuthErrorCode` desde `auth_repository.dart` o captura la excepción tipada que corresponda al ticket.
5. En `dispose()`, libera cada `TextEditingController`.
6. No tragues el error ni muestres un mensaje de éxito si el repositorio falló. El usuario debe ver un mensaje útil y el test debe confirmar ese resultado.

El ejemplo muestra el patrón, no una función universal: usa el callback y la política exactos del ticket. Los widgets existentes `LoginPage`, `RegisterProductPage`, `OpenCashPage`, `CloseCashPage` y `RegisterExpensePage` ya usan callbacks; el router actual conecta varios con funciones vacías que solo navegan. Esa navegación no equivale a guardar.

### Paso 5: probar antes de cerrar

Desde `Frontend/Mobile` ejecuta exactamente:

```powershell
flutter analyze
flutter test test\<ruta indicada por el ticket>
```

Luego prueba a mano en Android. Si no tienes dispositivo, inicia un emulador Android y consulta `flutter devices`. En móvil verifica:

- ancho base 360 dp y ancho mínimo 320 dp;
- teclado visible sin tapar el botón principal;
- `SafeArea` arriba y abajo;
- controles táctiles de al menos 48 dp;
- gesto/botón Atrás;
- estado cargando, error, vacío y datos;
- que el flujo no se quede en una pantalla sin salida.

### Paso 6: cerrar honestamente

Si todo pasa:

1. Marca las casillas de criterios que realmente verificaste.
2. Marca las seis casillas de cierre del ticket.
3. Cambia `estado: hecho` y actualiza `agente` y `actualizado`.
4. Actualiza **solo la fila de ese ticket** en `CHECKLIST.md`.
5. No escribas un conteo general manual hasta que FL-F7-03 reconcilie todos los tickets.

Si algo depende del backend, plugin o requisito externo no disponible, marca `bloqueado`, explica la razón y no afirmes que la funcionalidad real está implementada.

## 5. Reglas de diseño y seguridad funcional comunes

1. **Android primero:** 360 × 800 dp. Comprueba también 320 dp; 600 dp sirve como adaptación de tablet, nunca como base.
2. **Material 3:** reutiliza `AppTheme.light()` y widgets `Sf*` de F2. Evita estilos copiados en cada pantalla.
3. **Drawer móvil:** usa `NavigationDrawer`/`Drawer` y `AppBar`; no copies el sidebar fijo de 248 px del PWA.
4. **Rutas completas:** un modal/drawer del PWA que el ticket pide como pantalla debe ser una ruta completa en Android.
5. **Listas móviles:** tablas grandes se convierten en tarjetas/listas desplazables y filtros colapsables.
6. **Interacción táctil:** no dependas de hover; los botones deben ser fáciles de pulsar.
7. **Datos reales del proyecto:** la vista consulta su ViewModel; el ViewModel consulta repositorios. No usar `SharedPreferences`, `localStorage` ni `dart:html` como fuente de datos de negocio.
8. **Permisos tardíos:** solicita cámara o Bluetooth únicamente cuando el usuario inicia la acción correspondiente, nunca al abrir la app o pantalla.
9. **Errores visibles:** no uses `catch (_) {}` para ocultar fallos. Registra o muestra el error según el patrón existente, sin mostrar un éxito falso.
10. **Funciones pendientes:** no inventes funcionalidades del backlog. Si una sección del PWA está pendiente, muéstrala como pendiente o no la implementes según el ticket.

## 6. Guía de implementación por ticket

Las rutas de esta sección son relativas a `Frontend/Mobile/`, excepto los documentos que se indican expresamente. Los nombres de métodos se basan en las clases y firmas encontradas en el código local; confirma el tipo exacto antes de pegar o modificar código.

### F3 — Shell y navegación

#### FL-F3-01 — Router go_router del MVP Solo

**Archivos:** `lib/core/router/app_router.dart` y `test/core/router/app_router_test.dart`.

1. Declara `loginPath` como la ruta única de inicio de sesión.
2. Declara `mvpPaths` como lista constante de las 15 rutas F4. La lista se usa para comprobar que ninguna pantalla quedó sin ruta.
3. Construye las rutas con `GoRoute`; usa `ShellRoute` como padre de las páginas que muestran el shell.
4. Añade constructores de página que pasen los callbacks necesarios. No conectes callbacks a acciones vacías cuando se supone que hay un guardado real.
5. En la redirección, envía `/` a login, rutas inexistentes al login/404 según el ticket, y rutas deshabilitadas al destino acordado.
6. En pruebas, verifica la ubicación inicial, las 15 rutas, navegación por código, deep link y ruta desconocida.

**Ojo con la diferencia encontrada:** la implementación actual tiene `/home/configure`, `/products/registrar`, `/finance/gastos/registrar` y `/dashboard/settings`; la matriz de cobertura citada en el reporte indica `/home/welcome`, `/products/register`, `/finance/expense` y `/settings`. Antes de declarar listo, decide la ruta canónica revisando la matriz y la ruta real del PWA. Actualiza router, links, pruebas y matriz de forma consistente dentro del alcance autorizado; no conserves dos rutas distintas accidentalmente.

#### FL-F3-02 — Shell, `NavigationDrawer` y topbar

**Archivos:** `lib/presentation/shell/app_shell.dart` y `test/presentation/shell/app_shell_test.dart`.

1. Usa `AppShell({required child})` como contenedor de cada vista protegida.
2. Lee el contexto del usuario/negocio/campana de sus repositorios o ViewModel. La estructura local `ShellContext` guarda `nameNegocio`, `nameUser`, `rol`, `mode` y `unreadCount`.
3. Filtra `_navDefs` mediante `_visibleItems(ShellContext context)`. No muestres al rol una opción que no tiene permiso.
4. Pasa los elementos a `SfSidebar` dentro del Drawer y conserva la ruta seleccionada.
5. En `SfTopBar`, muestra breadcrumbs y conteo de notificaciones. El tap en la campana navega a `/notifications`.
6. Usa `SafeArea` alrededor del contenido y `PopScope` para que Atrás cierre primero el Drawer.
7. En tests, inyecta valores/repositorios controlados y comprueba menú por rol, campana, ruta seleccionada y Atrás.

El fallback `ShellContext` vacío actual mantiene la pantalla dibujable mientras carga, pero no debe ocultar un error de lectura. Añade y prueba estados de carga/error conforme a los repositorios; no sustituyas un error real por datos inventados.

#### FL-F3-03 — Guards de modo Solo

**Archivos:** `lib/core/router/solo_guard.dart` y `test/core/router/solo_guard_test.dart`.

1. Mantén `soloGuard(String location)` como una función pequeña que decide si se permite la ruta o devuelve una ruta de redirección.
2. Comprueba el modo/flags desde el estado del negocio proporcionado por repositorio/ViewModel; no leas preferencias locales.
3. Prueba que las rutas de empleados/sucursales se bloquean en modo Solo y se permiten cuando su modo lo permite.
4. Prueba que una ruta válida del MVP se mantiene válida.

**Defecto actual que se debe corregir:** `soloUnavailableRoutes` contiene `/inventory`, pero Inventario es una de las 15 rutas del MVP y aparece en `ShellRoute`. Quitar esa ruta de la lista de bloqueadas o corregir la regla según las Specs; añadir un test que navegue a `/inventory` para impedir que vuelva a romperse.

### F4 — Vistas del MVP

Todas estas pantallas deben consumir estado del ViewModel/repositorio. El constructor con `List` o callback sirve como interfaz de presentación, no demuestra que haya persistencia. En el wiring actual revisa cada ruta de `app_router.dart`: un callback como `onSave: (_, _) async => _go(...)` navega, pero descarta los datos y no guarda.

#### FL-F4-01 — AUTH-01 Login del propietario

**Archivos:** `lib/presentation/pages/auth/login_page.dart` y su test.

1. Conserva `_emailController`, `_passwordController`, `_loading` y `_error`.
2. En `LoginPage._submit()`, valida que correo y contraseña no estén vacíos.
3. Llama a `AuthRepository.login(email: ..., password: ...)` a través de la capa/ViewModel acordada.
4. En éxito, conserva la sesión mediante el mecanismo local Drift/repositorio existente y navega al siguiente paso.
5. En error de credenciales, muestra un mensaje genérico, sin revelar cuál campo permitió identificar la cuenta.
6. No muestres «Soy Empleado» en modo Solo. Conecta registro/recuperación solo a las rutas de soporte contempladas.
7. Testea campos vacíos, éxito, error genérico, carga y persistencia de sesión.

La firma real del repositorio es `login({required String email, required String password})`. La página local recibe `onLogin(String email, String password)`; el punto que conecta ambas capas debe convertir los dos valores a argumentos nombrados.

#### FL-F4-02 — INICIO-01 Bienvenida y configuración

**Archivos:** `lib/presentation/pages/home/welcome_config_page.dart` y su test.

1. Declara `_nameController` y `_currencyController`; el valor inicial de moneda encontrado es `MXN`.
2. Valida nombre de negocio y moneda antes de guardar.
3. Implementa `_submit()` para mandar los campos a `BusinessRepository`/ViewModel; no guardar configuración en `SharedPreferences`.
4. Al crear el primer negocio, crea o recupera la sucursal implícita `SUC-001` usando el repositorio. No fabriques una sucursal solo para mostrarla.
5. Navega a primeros pasos después de una respuesta satisfactoria.
6. Testea entrada válida, datos vacíos, error del repositorio y existencia de SUC-001.

#### FL-F4-03 — INICIO-02 Primeros pasos

**Archivos:** `lib/presentation/pages/home/first_steps_page.dart` y su test.

1. Modela cada elemento como paso con título, estado/completado y acción. La clase actual acepta `steps`, `completedCount` y `onStepTap`.
2. Deriva la lista desde los datos del repositorio (por ejemplo, primer producto y primera venta); no fijes el contador en la pantalla.
3. Calcula progreso como `completados / total`, cuidando el caso `total == 0`.
4. Presenta la variante desde 0 hasta 4 pasos que exige el ticket.
5. Al entrar la primera venta confirmada, marca el onboarding como operacional en la fuente de estado existente.
6. Testea 0, 1, 2, 3 y 4 pasos, y la transición tras la primera venta.

#### FL-F4-04 — INICIO-03 Dashboard operativo

**Archivos:** `lib/presentation/pages/dashboard/dashboard_page.dart` y su test.

1. Carga indicadores, alertas, actividad y widgets disponibles con `DashboardViewModel.load(range: ...)`.
2. El ViewModel local ya expone `indicators`, `alerts`, `widgets`, `widgetOrder` y `canCustomize`; la página debe pintar esos valores en lugar de crear arreglos locales.
3. Usa un filtro de período Hoy/Semana/Mes colapsable; al cambiarlo vuelve a pedir indicadores al ViewModel.
4. Usa `SfIndicatorCard`/`SfEmptyState` y una rejilla móvil que se adapte a 320 dp sin overflow.
5. Aplica la regla de permiso/visibilidad a cada widget. No ocultes todo el dashboard si solo un widget está restringido.
6. Testea dashboard vacío y poblado, cambio de período y permisos.

#### FL-F4-05 — INICIO-06 Actividad reciente

**Archivos:** `lib/presentation/pages/dashboard/activity_panel.dart` y su test.

1. Obtén actividad del repositorio/ViewModel del dashboard.
2. Muestra lista desplazable y un estado vacío con CTA.
3. Haz que el CTA vuelva al dashboard o abra la pantalla correspondiente, no un `onTap` sin acción.
4. Usa ruta de pantalla completa para reemplazar el panel/modal web según la regla Android.
5. Testea lista, estado vacío y acción CTA.

#### FL-F4-06 — PROD-01 Catálogo de productos

**Archivos:** `lib/presentation/pages/products/products_page.dart` y su test.

1. Carga el catálogo mediante `ProductsViewModel`/`ProductsRepository`; el repo ofrece `listProducts(activeOnly: ...)`.
2. Mantén la búsqueda en estado y pásala a `onSearch`/ViewModel. La pantalla actual usa `SfSearchBar` y `ProductItem`.
3. La fuente de verdad debe ser el catálogo seed/mock `CATALOGO_MOCK` según ticket, no una segunda lista dentro del widget.
4. Muestra filas/tarjetas en `ListView`, filtro colapsable y estado vacío.
5. Antes de representar precio/costo, consulta el permiso (`SessionViewModel.showCosts` o permiso correspondiente). No muestres costo a quien no tiene permiso.
6. Testea búsqueda, resultado vacío, datos y visibilidad según permiso.

#### FL-F4-07 — PROD-02 Registrar producto

**Archivos:** `lib/presentation/pages/products/register_product_page.dart` y su test.

1. Declara controladores para nombre y precio y estado `_loading`/`_error`.
2. En `_submit()`, valida nombre y valores numéricos; pasa los datos por `ProductsViewModel` al `ProductsRepository.createProduct(...)`.
3. Consulta la firma completa de `createProduct` en `products_repository.dart`: puede exigir código, categoría, precio/costo y otros datos del modelo. No inventes valores para satisfacer el compilador.
4. Genera el código `PROD-XXX` con el mecanismo ya usado por los repositorios/mock.
5. Inicializa stock en cero para las sucursales que existan usando la fuente correspondiente.
6. Tras guardar, recarga el catálogo y actualiza el progreso de primeros pasos.
7. Testea validación, código, stock cero, error y primer producto. Prohibido `localStorage`.

#### FL-F4-08 — INV-01 Existencias generales

**Archivos:** `lib/presentation/pages/inventory/inventory_page.dart` y su test.

1. Carga existencias del repositorio para la sucursal activa. Si no hay selector visible en modo Solo, usa la sucursal implícita.
2. Representa cada existencia en una tarjeta con producto, cantidad y alerta de stock bajo.
3. No permitas editar stock directamente: los cambios deben ocurrir por una operación de inventario/venta autorizada.
4. Los productos archivados sin movimientos no deben aparecer como inventario utilizable.
5. Testea sucursal sin existencias, existencias normales, alerta y producto archivado.
6. Testea navegación con el guard. `/inventory` no debe ser redirigida en modo Solo.

#### FL-F4-09 — POS-01 Terminal de venta

**Archivos:** `lib/presentation/pages/pos/pos_terminal_page.dart` y su test.

1. Lee productos, carrito, total y estado de caja desde `PosViewModel`/repositorios. `PosCartItem` actual es solo una forma de representar una fila.
2. Antes de cobrar, comprueba que haya una caja abierta. Deshabilita la acción o explica cómo abrirla.
3. El botón Escanear solicita permiso de cámara al tocarlo, no durante `initState`. Si no hay plugin listo, deja la acción claramente bloqueada; no simules un escaneo exitoso.
4. Al confirmar venta, guarda la operación por `SalesRepository`/ViewModel y genera el comprobante con la política de F5.
5. Mantén el carrito utilizable con teclado, lectores táctiles y scroll a 320/360 dp.
6. Para B2 usa el comportamiento común descrito en FL-F5-10: cierre automático a 3 s, cancelado por interacción o por «Imprimir comprobante».
7. El diseño del ticket de 80 mm no equivale a impresión real. Impresión Bluetooth/USB queda fuera si aún no hay plugin.
8. Testea caja cerrada, caja abierta, carrito vacío, total, venta confirmada, escaneo sin permiso y cierre/omisión de confirmación.

#### FL-F4-10 — CAJ-01 Caja / sesión activa

**Archivos:** `lib/presentation/pages/cash/cash_page.dart` y su test.

1. Consulta `CashViewModel`/`CashRepository.getOpenSession(employeeCode)` para saber si hay una caja abierta.
2. Muestra estado, fondo/saldo actual y movimiento. Los datos no deben venir de una variable constante de la pantalla.
3. Si no existe sesión, ofrece Abrir caja; si existe, ofrece Cerrar caja.
4. Garantiza una sola caja abierta por empleado mediante repositorio/regla, no solo ocultando un botón.
5. Fondo inicial por defecto 0; el usuario puede introducir otro valor permitido en apertura.
6. Testea caja abierta, cerrada, acciones correctas y prevención de doble apertura.

#### FL-F4-11 — CAJ-02 Abrir caja

**Archivos:** `lib/presentation/pages/cash/open_cash_page.dart` y su test.

1. Muestra el último cierre como sugerencia si existe; si no, usa 0 como propuesta.
2. Acepta importes con teclado numérico y valida formato/rango.
3. Llama a `CashRepository.openSession(...)` a través del ViewModel, incluyendo empleado/sucursal requeridos por el modelo.
4. Registra auditoría usando el flujo existente.
5. No almacena los datos en claves improvisadas como `sgfidm-cash-open`.
6. Testea sugerencia, cero, importe inválido, apertura exitosa, error y auditoría.

#### FL-F4-12 — CAJ-03/05 Cerrar caja y resumen

**Archivos:** `lib/presentation/pages/cash/close_cash_page.dart` y su test.

1. Obtén el esperado desde `CashRepository.computeExpectedCash(sessionCode)`; no uses un total escrito a mano.
2. El usuario introduce contado y motivo. La diferencia es `contado - esperado`; conserva la precisión monetaria del modelo.
3. Si la diferencia no es cero, exige un motivo antes de enviar.
4. Llama a `closeSession(...)` y presenta el resumen devuelto.
5. El resumen de una caja cerrada es inmutable; no reutilices un formulario que permita editarlo.
6. Testea diferencia cero, diferencia positiva/negativa con motivo, rechazo sin motivo y resumen no editable.

#### FL-F4-13 — FIN-08 Registrar gasto

**Archivos:** `lib/presentation/pages/finance/register_expense_page.dart` y su test.

1. Mantén concepto/proveedor, monto y categoría en controladores o estado de formulario.
2. Obtén categorías desde `FinanceRepository.listCategories(...)`; no aceptes texto libre si la política del ticket requiere una categoría.
3. Valida concepto y monto positivo, y llama a `FinanceRepository.createExpense(...)` a través del ViewModel.
4. Si no existe caja abierta, guarda el gasto como «No vinculado», sin fingir que pertenece a una sesión.
5. Conserva el flujo como pantalla completa móvil.
6. Testea categoría, importe inválido, caja abierta/cerrada, gasto no vinculado, éxito y error.

#### FL-F4-14 — REP-01 Centro de reportes

**Archivos:** `lib/presentation/pages/reports/reports_page.dart` y su test.

1. Carga la definición de reportes desde `ReportsRepository.listReportDefinitions()`.
2. Presenta tarjetas seleccionables, con el filtro contextual requerido y estados carga/vacío/error.
3. El centro es de consulta; no inventes una pantalla de edición.
4. Solo muestra/permite exportar si `SessionViewModel.canExport` o el permiso `report.export` lo autoriza.
5. Una exportación pasa por el repositorio y política FL-F5-09; no crees un archivo permanente de metadatos.
6. Testea lista vacía, reportes visibles y exportación permitida/denegada.

#### FL-F4-15 — CONF-01 Configuración (hub)

**Archivos:** `lib/presentation/pages/settings/settings_page.dart` y su test.

1. Lee la configuración del negocio y arma `SettingsItem` según funciones realmente disponibles.
2. En `onItemTap`, navega a la pantalla existente o presenta una indicación clara de que esa opción está fuera del MVP; no enlaces a una ruta inexistente.
3. La sucursal única implícita pertenece al flujo CONF-02/regla B14/E9: no dupliques una pantalla de administración de sucursales completas.
4. No agregues CONF-06/08/09, definidos como backlog F6.
5. Testea opciones, rutas disponibles y ausencia de accesos a funciones fuera de alcance.

### F5 — Reglas de negocio

Una regla de dominio debe ser determinista: recibe valores, calcula una decisión y devuelve resultado. No crea widgets, no lee archivos y no hace llamadas HTTP. Para cada regla crea tests con casos normales, límites y excepciones. En estos tickets el checklist indica que los ViewModels/vistas consuman la regla cuando se implemente el flujo.

#### FL-F5-01 — Flags de modo del negocio

**Archivo:** `lib/domain/usecases/business_mode.dart`; test `test/domain/business_mode_test.dart`.

La clase local `BusinessModeFlags` tiene `multipleBranches`, `hasEmployees` y getter `mode`. El ticket usa los nombres funcionales `sucursalesMultiples` y `empleadosRegistrados`; verifica coherencia con `Business.flags` del modelo antes de cambiar nombres, pues `app_shell.dart` actualmente lee los nombres en español.

Prueba y documenta:

- `false/false` produce Solo.
- Crear segunda sucursal activa pone `multipleBranches` en true.
- Crear primer empleado pone `hasEmployees` en true.
- Archivar una sucursal/empleado no revierte esos flags.
- La primera sucursal implícita SUC-001 no convierte el negocio a multi.

Las funciones existentes son `onBranchCreated(current, totalBranches)`, `onEmployeeCreated(current)` y `onArchive(current)`. Mantén las transiciones en estas funciones y llama a `BusinessRepository.updateModeFlags(...)` desde la capa que registra el cambio.

#### FL-F5-02 — Matriz de roles y permisos

**Archivo:** `lib/domain/usecases/permissions_policy.dart`; test `test/domain/permissions_policy_test.dart`.

El código local define `RoleType { owner, predefined, custom }` y `PermissionsPolicy`. Completa/verifica `canEdit`, `canDelete`, `canAssignAccounts` con la matriz de Specs:

- el propietario no se edita;
- roles predefinidos no se eliminan;
- roles personalizados no asignan cuentas;
- permisos G10/G11 y límites B3/B4/T35 se respetan.

Declara los permisos como claves/tipos del dominio, no como comparaciones de texto repetidas en pantallas. Testea cada combinación de tipo y operación, incluidos los casos denegados.

#### FL-F5-03 — Bloqueo T39 por falta de sucursal

**Archivo:** `lib/domain/usecases/branch_access_policy.dart`; test `test/domain/branch_access_policy_test.dart`.

`branchRequiredModules` identifica `pos`, `cash` e `inventory`. La función `isBlocked(String module, bool hasBranch)` decide si se puede entrar. Comprueba que:

- se bloquean esos módulos si realmente falta sucursal;
- se permiten si existe una sucursal;
- una configuración inicial válida crea/usa SUC-001 y no bloquea el negocio;
- el mensaje de estado vacío explica cómo resolverlo;
- el guard/router y la pantalla de inventario no contradicen esta política.

No uses la política para bloquear todos los módulos ni para duplicar la decisión en widgets.

#### FL-F5-04 — Caja huérfana R1–R7

**Archivo:** `lib/domain/usecases/orphan_cash_policy.dart`; test `test/domain/orphan_cash_policy_test.dart`.

Modela niveles `none`, `warning2h`, `warning24h`, `warning48h`. Implementa una función que convierta edad/estado en nivel de aviso y enumera acciones para AUTH-14. Una caja huérfana **nunca se cierra sola**. El cierre por tercero debe registrar quién lo hizo y auditoría.

Prueba límites justo antes/en el umbral de 2, 24 y 48 horas, caja ya cerrada, lista de acciones y que no existe resultado de autocierre.

#### FL-F5-05 — PIN y bloqueo de terminal

**Archivo:** `lib/domain/usecases/pos_lock_policy.dart`; test `test/domain/pos_lock_policy_test.dart`.

`PosLockPolicy` usa `timeoutMinutes = 15` y `maxAttempts = 5`; `isValidPin` verifica 6 dígitos, `shouldLock` evalúa inactividad y `isLockedOut` evalúa intentos.

1. Recibe el tiempo desde actividad real del ciclo de vida Android (reanudación/pausa), no desde la última petición al servidor.
2. PIN incorrecto incrementa intentos; al quinto se bloquea.
3. El PIN no inicia sesión (`pinStartsSession() == false`).
4. Configuración de timeout distinta debe proceder de política/estado permitido.

Prueba PIN de 5, 6 y 7 caracteres, letras, intentos 4/5, minutos 14/15 y que PIN no autentica sesión.

#### FL-F5-06 — Ingreso comercial vs flujo de efectivo

**Archivo:** `lib/domain/usecases/cash_vs_commercial.dart`; test `test/domain/cash_vs_commercial_test.dart`.

La enumeración existente es `PaymentMethod { cash, card, transfer }`. Usa `CashVsCommercial`:

- `commercialIncome(amount, method)` cuenta una venta comercial para los tres métodos.
- `cashFlow(amount, method)` cuenta monto solo cuando el método es efectivo.
- tarjeta/transferencia no deben sumarse al saldo físico de caja.

Prueba montos positivos y cero para los tres métodos. Asegúrate de que reportes no sumen el ingreso comercial y flujo de efectivo como si fueran dos ventas.

#### FL-F5-07 — Comprobante térmico y leyenda

**Archivo:** `lib/domain/usecases/receipt_policy.dart`; test `test/domain/receipt_policy_test.dart`.

Usa `ReceiptWidth { mm58, mm80, a4 }`. Implementa/verifica la selección predeterminada de 80 mm, adaptación a 58 mm y la regla de que A4 solo se usa en exportaciones. `legendEnabled()` debe ser siempre true y `legendText()` debe devolver la leyenda establecida.

La política decide formato y contenido; un plugin Android separado imprime. No uses `window.print`, `dart:html` ni marques impresión física como lista sin probar el hardware.

#### FL-F5-08 — Auditoría de eventos sensibles

**Archivo:** `lib/domain/usecases/audit_policy.dart`; test `test/domain/audit_policy_test.dart`.

`AuditEventType` incluye `priceChange`, `adjustment`, `permissionChange`, `other`. Mantén un catálogo cerrado de eventos sensibles y `retentionMonths() == 12`.

La regla indica en cuáles eventos se guardan «Valor Anterior/Nuevo»: solo precio, ajuste y permisos. Prueba cada valor del enum, el resto del catálogo y la retención. La capa de datos es quien persiste; la política solo decide qué registrar.

#### FL-F5-09 — Permiso y límite de exportación

**Archivo:** `lib/domain/usecases/export_policy.dart`; test `test/domain/export_policy_test.dart`.

La clase local expone permiso `report.export`, `maxRows() == 50000`, `exceedsLimit(rows)` y `metadataRetentionDays() == 90`.

Prueba 49,999, 50,000 y 50,001 filas; la regla del ticket es límite máximo 50,000. Rechaza exportación sin permiso. Genera CSV/XLSX solo en capacidades disponibles; conserva metadatos 90 días sin guardar archivos exportados de forma permanente.

#### FL-F5-10 — Autocierre de confirmación POS

**Archivo:** `lib/domain/usecases/pos_confirmation_policy.dart`; test `test/domain/pos_confirmation_policy_test.dart`.

`PosConfirmationPolicy` tiene `autoCloseSeconds = 3`, `autoCloseDuration()`, `shouldAutoClose(secondsElapsed)` y `skipActions()`.

Prueba 0, 2, 3 y más segundos. Tap/clic y «Imprimir comprobante» omiten el autocierre y ejecutan su acción; no deben generar doble cobro. La política define el plazo; el widget POS es responsable del temporizador y su cancelación al destruirse o navegar.

### F7 — Verificación y cierre

#### FL-F7-01 — Matriz de cobertura

**Archivos:** `Docs/04-Quality/cobertura_flutter_solo_mvp.md` y `test/coverage/coverage_matrix_test.dart`.

1. Mantén 15 filas, una por vista.
2. Para cada una escribe path PWA, ruta Flutter canónica, nodo Figma, widget, ViewModel/repositorio y test.
3. Comprueba que cada ruta en la tabla exista en `app_router.dart` y que cada pantalla tenga test.
4. Documenta INV-09..12 y CONF-06/08/09 como brechas fuera del MVP, sin simular que están implementadas.
5. Arregla el desacuerdo de paths entre matriz y router antes de fijar la matriz.

#### FL-F7-02 — Golden tests Android contra Figma

**Archivos:** `test/golden/golden_bundle.dart` y `test/golden/golden_bundle_test.dart`.

El test actual solo dibuja `Text('SGFIDM')`; eso no comprueba las pantallas. El archivo principal `golden_bundle.dart` no se encontró en el reporte.

1. Crea `golden_bundle.dart` con una función/fixture que construya cada pantalla usando repositorios mock conocidos.
2. Configura viewport 360 × 800 dp antes de `pumpWidget`, idealmente reutilizando `setAndroidPhoneViewport`, `pumpOnAndroidPhone` y `expectGolden` de `test/widget_test.dart`.
3. Captura los 14 frames MVP que identifica el ticket. Login y bienvenida son pantallas de soporte para iniciar el flujo; documenta qué pantallas se incluyen para que el conteo sea verificable.
4. Añade variantes vacía y poblada donde el ticket las pide. Usa los mismos datos/mock cada vez para que las imágenes sean deterministas.
5. Genera imágenes aprobables con:

   ```powershell
   flutter test --update-goldens test\golden\golden_bundle_test.dart
   ```

6. Abre y revisa visualmente cada PNG. Un golden que se actualiza sin revisar no es una comparación aprobada.
7. Ejecuta los mismos casos a 320 dp con pruebas de overflow. Las capturas doradas oficiales permanecen a 360 × 800.
8. Comprueba los diffs en Git y conserva únicamente imágenes que correspondan a cambios intencionales.

#### FL-F7-03 — CI y cierre del MVP

**Archivos:** `.github/workflows/flutter-solo.yml`, `test/widget_test.dart`, `CHECKLIST.md` y `README.md` de la migración.

1. Configura CI para ejecutar `flutter analyze`, `flutter test --coverage` y `flutter build apk --release`.
2. Usa la versión Flutter/Dart acordada con el README y los constraints del proyecto. Hoy el workflow local indica 3.24.0, pero la guía de migración indica Flutter 3.47.7/Dart 3.13.5; verifica que la versión elegida exista y sea compatible antes de editar el YAML.
3. Prueba el workflow en una rama que coincida con los filtros configurados (`feature/*`, `fix/*`, `ci/*`, `develop`, `main`).
4. Ejecuta el build de APK local y revisa el resultado; que `analyze` pase no demuestra que Android compile.
5. Confirma la matriz F7-01 y los goldens F7-02 antes de cerrar este ticket.
6. Reconciliación documental final: cuenta los 87 estados de la tabla, revisa tickets y checklists de cierre, y actualiza tanto el resumen como el progreso del README. El valor «5/87» y el resumen «48 hechos/39 pendientes» encontrados son obsoletos.
7. No marques «sin pendientes del MVP» mientras F3, F4 o F5 tenga una casilla de criterio sin cumplir. El backlog F6 se documenta como fuera de alcance, no se convierte en deuda del MVP.

## 7. Cómo escribir pruebas útiles

### 7.1 Prueba de widget

Un test de widget sigue este patrón:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';

testWidgets('muestra el error si falla el inicio de sesión', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: LoginPage(
        onLogin: (_, _) async {
          throw const AuthException(
            code: AuthErrorCode.invalidCredentials,
            message: 'Credenciales inválidas',
          );
        },
      ),
    ),
  );

  await tester.enterText(find.byType(TextField).first, 'persona@example.com');
  await tester.tap(find.text('Iniciar sesión'));
  await tester.pumpAndSettle();

  expect(find.text('Credenciales inválidas'), findsOneWidget);
});
```

Adapta los `Finder` a los widgets reales; `SfTextField` puede exponer su campo interno de forma distinta. El test debe comprobar una consecuencia que el usuario observa, no solo que se llamó una función.

Para un test que guarda:

1. Prepara un callback que capture los argumentos recibidos.
2. Rellena campos y pulsa Guardar.
3. Comprueba los valores capturados y el mensaje/navegación de éxito.
4. Repite con error del repositorio y comprueba que el error se vea y no se navegue como éxito.

### 7.2 Prueba de regla pura

Para una regla como `CashVsCommercial`, instancia la clase y comprueba la salida para cada método de pago. No hace falta `pumpWidget`, porque no hay interfaz.

```dart
test('una venta con tarjeta no aumenta el flujo de efectivo', () {
  const policy = CashVsCommercial();

  expect(policy.commercialIncome(100, PaymentMethod.card), 100);
  expect(policy.cashFlow(100, PaymentMethod.card), 0);
});
```

Incluye al menos: caso normal, límite, valor rechazado y la excepción expresamente citada por el ticket.

### 7.3 Evitar falsos positivos

- No dejes `expect(find.text('SGFIDM'), findsOneWidget)` como único test de una pantalla compleja.
- No compruebes solo que un callback «fue llamado» si el contrato requiere que persista el dato.
- No conviertas cualquier excepción en éxito o en una lista vacía.
- No uses datos de reloj aleatorios ni mocks no deterministas en goldens.
- No actualices los goldens para hacer desaparecer un diff sin averiguar por qué cambió la pantalla.

## 8. Recorrido manual de aceptación del MVP

Cuando estén implementadas las vistas, ejecuta este recorrido en Android con datos mock:

1. Abrir la app y llegar a login.
2. Verificar validación de campos y error genérico al fallar.
3. Completar la sesión mock y llegar a configuración inicial.
4. Crear/confirmar negocio y comprobar SUC-001.
5. Completar primeros pasos y comprobar que el progreso cambia al crear el primer producto y al hacer la primera venta.
6. Abrir dashboard y probar los tres períodos, estado vacío, alertas y actividad.
7. Abrir/cerrar Drawer, seleccionar cada opción visible y usar gesto Atrás.
8. Buscar un producto, revisar costo/precio según permisos y registrar otro producto.
9. Abrir Inventario: la ruta debe funcionar; revisar existencias y alerta de stock sin editar la cantidad directamente.
10. Abrir caja, realizar una venta de prueba, confirmar método de pago y revisar comprobante/política.
11. Cerrar caja con monto esperado; probar diferencia que requiere motivo y revisar resumen inmutable.
12. Registrar gasto con caja abierta y sin caja; el segundo debe quedar «No vinculado».
13. Abrir reportes y comprobar que la exportación se oculta/bloquea cuando falta permiso.
14. Abrir Configuración y confirmar que ninguna opción lleva a una ruta no implementada.
15. Repetir las pantallas críticas a 320 dp y comprobar que no haya overflow ni botones tapados por teclado.

Si una acción solo cambia la ruta pero no cambia datos en repositorio/ViewModel, ese paso aún no es funcional.

## 9. Lista rápida antes de declarar listo

- [ ] Cada ticket F3–F7 tiene dependencias satisfechas.
- [ ] La pantalla lee/escribe a través de ViewModel/repositorio y no de variables de demostración.
- [ ] Las rutas de router y matriz son idénticas y todas las 15 vistas pueden abrirse.
- [ ] `/inventory` no se bloquea por error en modo Solo.
- [ ] Los formularios validan, muestran carga/error y solo navegan tras un guardado exitoso.
- [ ] No se introdujo `SharedPreferences`, `localStorage` ni API web para datos de negocio.
- [ ] Las reglas de F5 se consumen desde las pantallas que dependen de ellas.
- [ ] Tests de cada ticket cubren estados normal, vacío/error y borde correspondiente.
- [ ] Golden tests comparan pantallas reales, están revisados y cubren 360 dp; 320 dp no desborda.
- [ ] CI usa una versión Flutter compatible y pasa analyze, tests y APK release.
- [ ] Cada ticket tiene checklists realmente verificados, agente/fecha correctos y fila actualizada.
- [ ] `CHECKLIST.md` y `README.md` muestran el mismo progreso calculado.
- [ ] El backlog F6 continúa documentado como fuera del MVP.

## 10. Documentos y código que se deben consultar

- [`CHECKLIST.md`](CHECKLIST.md): estado y dependencias operativas.
- [`FASES.md`](FASES.md): orden de fases y backlog.
- [`TICKETS/`](TICKETS/): alcance exacto por ticket.
- [`Frontend/Mobile/AGENTS.md`](../../../Frontend/Mobile/AGENTS.md): reglas obligatorias de tickets y diseño móvil.
- [`Frontend/Mobile/lib/core/router/app_router.dart`](../../../Frontend/Mobile/lib/core/router/app_router.dart): rutas, `ShellRoute` y wiring actual.
- [`Frontend/Mobile/lib/presentation/shell/app_shell.dart`](../../../Frontend/Mobile/lib/presentation/shell/app_shell.dart): contexto y navegación del Drawer.
- [`Frontend/Mobile/lib/presentation/viewmodels/`](../../../Frontend/Mobile/lib/presentation/viewmodels/): ViewModels disponibles.
- [`Frontend/Mobile/lib/data/repositories/`](../../../Frontend/Mobile/lib/data/repositories/): firmas reales de lectura/escritura.
- [`Frontend/Mobile/lib/domain/usecases/`](../../../Frontend/Mobile/lib/domain/usecases/): reglas F5 existentes.
- [`Frontend/PWA/src/app/`](../../../Frontend/PWA/src/app/): solo referencia de comportamiento web; no modificar.

