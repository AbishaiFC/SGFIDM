---
id: FL-DT-06
fase: DT
tipo: correctivo
titulo: Alineación del tema Flutter con el DS SGFIDM (paleta, Inter, radios)
estado: hecho
agente: OpenCode
actualizado: 2026-12-11
dependencias: FL-F2-01, FL-DT-05
---

# FL-DT-06 — Alineación del tema Flutter con el DS SGFIDM

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3). Web/iOS son compatibilidad secundaria.

## Objetivo

Corregir `FL-F2-01`: el tema construido en `lib/core/theme/app_theme.dart` copiaba la paleta baseline de Material 3 (`#6750A4` morado, `#B3261E`, `#E7E0EC`, Roboto con Display), en lugar de los tokens de `Frontend/PWA/src/styles/_tokens.scss` y de la spec `Docs/01-Specs/SGFIDM_DesignSystem_Specification_v1.0.md`. La PWA sí consume el DS; la app Flutter no.

## Alcance atómico

- Archivo principal: `lib/core/theme/app_theme.dart`
- Secundarios: `pubspec.yaml` + `assets/fonts/Inter-Variable.ttf`; `lib/presentation/widgets/molecules/sf_notification.dart` (deja de usar `colorScheme.tertiary`)
- Tests: `test/core/theme/app_theme_test.dart`, `test/architecture/ds_consistency_test.dart`, `test/presentation/widgets/molecules/sf_notification_test.dart`
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md`.
- Prohibido: modificar `Frontend/PWA/**`, otros tickets, otras vistas u otros widgets.

## Referencias

- PWA: `styles/_tokens.scss` (colores, radios, escala Inter 360 dp), `styles/_material-theme.scss`
- Spec: `Docs/01-Specs/SGFIDM_DesignSystem_Specification_v1.0.md` §01.2, §02.1–02.4, §03.1, §04.2.7, §07
- Ticket cerrado que se corrige: `FL-F2-01` (no se reabre)

## Criterios de aceptación

- [x] `AppThemeTokens.light/dark.colors` usa los valores SGFIDM (ink monocromo, feedback desaturado), sin `#6750A4` ni ningún morado M3.
- [x] `tertiary` queda mapeado a neutrales/rol `info` y sin uso en widgets.
- [x] `success` e `info` expuestos como `ThemeExtension`, con la misma estructura que `warning`.
- [x] Inter registrada en `pubspec.yaml`; escala `SGFIDM/*` a 360 dp; sin estilos Display.
- [x] Radios permitidos: 0/4/6/10/12/16/999 (`full`).
- [x] Tests con hex exactos contra la spec y guardia anti-morado.
- [x] Sin cambios en `Frontend/PWA/**`.

## Verificación

```bash
cd Frontend/Mobile
flutter analyze
flutter test test/core/theme/app_theme_test.dart test/architecture/ds_consistency_test.dart test/presentation/widgets/molecules/sf_notification_test.dart
flutter test
```

## Verificación ejecutada (2026-12-11)

- `flutter analyze`: **0 issues**.
- `flutter test` (suite completa): **923/923 en verde**.
- `flutter test --update-goldens test/golden/golden_bundle_test.dart`: 17 goldens Windows regenerados con la nueva paleta e Inter; el test de overflow a 320 dp sigue en verde.
- Inter se empaqueta desde `assets/fonts/Inter-Variable.ttf` (licencia OFL incluida en `assets/fonts/OFL.txt`); `wght` se fija en cada `TextStyle`.
- Sin cambios en `Frontend/PWA/**`.

## Nota de CI (requerida antes de merge)

Los goldens de Linux (`test/golden/goldens/linux/*.png`) no se pueden regenerar desde Windows: el rasterizado de texto difiere por plataforma. Deben regenerarse con el workflow `Regenerar goldens Linux` (rama `ci/goldens-linux`, artefacto `goldens-linux`), según FL-DT-05. Hasta entonces, el job `flutter-solo.yml` en Ubuntu comparará contra imágenes obsoletas.

## Checklist de cierre (la IA lo marca)

- [x] Implementado únicamente el alcance del ticket
- [x] Tests creados/actualizados y en verde
- [x] `flutter analyze` sin errores nuevos
- [x] Validado en dispositivo base Android 360 × 800 dp
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
