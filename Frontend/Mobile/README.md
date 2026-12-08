# Mobile — SGFIDM Flutter

Migración del PWA de SGFIDM a Flutter. **Alcance actual: MVP del modo Solo del Administrador.**

- Proyecto: `sgfidm_mobile` · Flutter 3.47.7 · Dart 3.13.5
- **Dispositivo base: teléfono Android de 360 × 800 dp (Material 3, API 34 de referencia).**
- iOS y web se conservan como compatibilidad secundaria; **no** definen el diseño.
- Estado: andamiaje creado (ticket `FL-F0-01` hecho). El código de dominio, widgets y vistas se construye ticket a ticket.

## Diseño mobile-first

- Navegación principal: `NavigationDrawer` + `AppBar`; no sidebar fijo de 248 px.
- Drawers/modales del PWA → rutas de pantalla completa en Android.
- Tablas → listas/tarjetas; filtros colapsables; targets táctiles ≥ 48 dp.
- `SafeArea`, back gesture (`PopScope`) y ciclo de vida en segundo plano son parte de la definición de terminado de cada vista.
- Golden tests a 360 × 800 dp; comprobación adicional a 320 dp.

## Cómo trabajar

La fuente de verdad del trabajo es el sistema de tickets:

- `Docs/02-Plan/Migracion_Flutter_Solo/CHECKLIST.md` — progreso y asignación.
- `Docs/02-Plan/Migracion_Flutter_Solo/FASES.md` — orden y dependencias.
- `Docs/02-Plan/Migracion_Flutter_Solo/TICKETS/` — un ticket por unidad atómica.

**Regla:** un agente toma un ticket, implementa solo ese archivo y su test, actualiza su fila en el checklist y lo marca `hecho`. Ver `AGENTS.md`.

## Estructura objetivo

```
lib/
  core/          tema, router, environment, errores
  domain/        entidades y reglas de negocio
  data/          dto, remoto (Dio + mock), local (Drift), repositorios
  presentation/  viewmodels (Riverpod), widgets, páginas
assets/data/     seed.json (fuente única de datos mock)
```

## Comandos

```bash
flutter devices
flutter analyze
flutter test
flutter run -d <id-de-dispositivo-android> --dart-define=API_BASE_URL=http://10.0.2.2:3000/api --dart-define=USE_MOCK=true
flutter build apk --release
```

> En Android, `localhost` del emulador es `10.0.2.2`. En un dispositivo físico usa la IP de la red local.

Para conectar el backend real: `USE_MOCK=false` y la URL real en `API_BASE_URL`. Las vistas y ViewModels no cambian.

## Referencias

- `Docs/01-Specs/Specs_v2.3.md`
- `Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md`
- `Docs/04-Quality/auditoria-fuente-datos-mvvm-indexeddb.md`
- Figma `SGFIDM`: https://www.figma.com/design/aFdYIAXpAGeMysj6MFqgQI/SGFIDM
