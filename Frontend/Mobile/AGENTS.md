# AGENTS — Frontend/Mobile (SGFIDM Flutter)

Este proyecto se construye con **tickets atómicos**. El sistema completo vive en:

`Docs/02-Plan/Migracion_Flutter_Solo/`

- `CHECKLIST.md` — estado de todos los tickets (fuente de verdad del progreso).
- `FASES.md` — orden de fases y dependencias.
- `TICKETS/<ID>.md` — un ticket por unidad de trabajo.

## Dispositivo base (OBLIGATORIO)

El diseño y la verificación se hacen **mobile-first, orientado a Android**.

| Concepto | Valor base |
|---|---|
| Dispositivo de referencia | **Teléfono Android**, 360 × 800 dp |
| Plataforma primaria | **Android** (API 34 como referencia) |
| Plataformas secundarias | iOS y web: solo compatibilidad; **nunca** determinan el diseño |
| Tema | Material 3, modo claro, tipografía del DS SGFIDM |
| Ancho mínimo soportado | 320 dp |
| Segunda referencia de test | 600 dp (tablet), solo como adaptación, no como base |

Reglas de diseño derivadas:

- **No** trasladar el sidebar fijo de 248 px del PWA como navegación principal: en Android usar `NavigationDrawer` + `AppBar` (o `BottomNavigationBar` solo si el ticket lo indica).
- Los drawers/modales del PWA (NOT-01, FIN-08, POS-02, REP-07…) se implementan como **rutas de pantalla completa** en Android, según la nota de Figma `190:16602`.
- Tablas → listas/tarjetas desplazables; filtros colapsables; objetivos táctiles ≥ 48 dp; sin interacciones que dependan de `hover`.
- Respetar `SafeArea`, el gesto de **back** del sistema (`PopScope`) y el ciclo de vida en segundo plano.
- Permisos nativos (cámara para escáner, Bluetooth/impresión) se solicitan **solo** en el ticket que los necesita.
- Los golden tests se capturan a **360 × 800 dp**. Verificar también 320 dp para evitar desbordes.
- Prohibido usar APIs web (`dart:html`, `window.localStorage`, service worker) como fuente de verdad. La persistencia local es Drift/SQLite (ticket `FL-F1-16`).

## Regla de oro

**Un agente = un ticket = una unidad atómica.** Un ticket es **una vista**, **un widget**, **un modelo**, **un repositorio**, **un ViewModel** o **una regla de negocio**. Nunca abracas dos tickets a la vez.

## Protocolo obligatorio

1. Leer `CHECKLIST.md` y elegir **un** ticket `pendiente` cuyas dependencias estén `hecho`.
2. Abrir `TICKETS/<ID>.md`. Cambiar `estado: pendiente` → `en_curso`, escribir tu nombre de agente y la fecha.
3. Implementar **únicamente** el archivo principal y el test indicados en el ticket, con el dispositivo base Android 360 × 800 dp.
4. Actualizar **solo tu fila** en `CHECKLIST.md`. No reordenar la tabla ni tocar filas ajenas.
5. Ejecutar la verificación del ticket:
   ```bash
   cd Frontend/Mobile
   flutter analyze
   flutter test <ruta del test del ticket>
   ```
6. Si pasa: marcar el ticket `hecho` y actualizar la fila con estado/agente/fecha.
7. Si te bloqueas: marcar `bloqueado` y explicar el motivo en la fila del checklist. No avanzar a otro ticket.

## Prohibido

- Modificar `Frontend/PWA/**`. El PWA es **solo referencia de lectura**.
- Modificar tickets ajenos, el `README.md` del sistema de tickets, `FASES.md` ni el código de otros agentes.
- Crear datos hardcodeados dentro de widgets o vistas: todo dato viene de repositorios/ViewModels.
- Usar `SharedPreferences` para datos de negocio: la caché local se decide en el ticket `FL-F1-16`.
- Inventar funcionalidad de modos fuera del MVP Solo. Si algo está pendiente en el PWA (INV-09..12, CONF-06/08/09), documentarlo como pendiente, no implementarlo.
- Diseñar primero para escritorio o navegador y luego "encoger" a móvil.

## Convenciones del proyecto

- Arquitectura: `domain` (entidades/reglas) → `data` (DTO, remoto, local, repositorios) → `presentation` (ViewModels, widgets, páginas).
- Estado: Riverpod `Notifier`/`AsyncNotifier` (equivalente a los ViewModels señales del PWA).
- Navegación: `go_router`, paths idénticos a las rutas del PWA, con transiciones y back gesture de Android.
- Tema: `lib/core/theme/app_theme.dart`, traducción de `styles/_tokens.scss` a Material 3 móvil.
- APIs: un único `API_BASE_URL` por `--dart-define`; mock por defecto, backend real cambiando la URL y el flag.

## Comandos útiles

```bash
flutter devices
flutter analyze
flutter test
flutter run -d <id-de-dispositivo-android> --dart-define=USE_MOCK=true
flutter build apk --release
```
