---
id: FL-DT-04
fase: DT
tipo: correctivo
titulo: Issues restantes de flutter analyze con Flutter 3.47.7 (const, llaves, import y color deprecado)
estado: hecho
agente: OpenCode
actualizado: 2026-12-11
dependencias: FL-F7-03
---

# FL-DT-04 — Issues restantes de `flutter analyze` con Flutter 3.47.7

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3). Web/iOS son compatibilidad secundaria.

## Objetivo
Tras fijar Flutter 3.47.7 en CI (FL-F7-03), `flutter analyze` sobre el HEAD limpio reporta 106 issues que deben quedar en 0: `prefer_const_constructors`, `curly_braces_in_flow_control_structures`, `unused_import`, `deprecated_member_use` (`surfaceVariant`), `prefer_if_null_operators`, `no_leading_underscores_for_local_identifiers` y `prefer_final_locals`.

## Alcance atómico
- Archivos: 4 de `lib/` y 15 de `test/`, exactamente los señalados por el propio `flutter analyze`.
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md`.
- Prohibido: modificar el PWA, otros tickets, otras vistas u otros widgets funcionales; no debilitar aserciones para silenciar el linter.

## Referencias
FL-F7-03 exige `flutter analyze` verde; `Docs/04-Quality/reporte-pruebas-pwa-y-flutter.md` (2026-12-11).

## Dependencias
FL-F7-03; FL-DT-03

## Criterios de aceptación
- [x] `flutter analyze`: 106 issues → 0 issues con Flutter 3.47.7 / Dart 3.13.5
- [x] Los 883 casos siguen pasando (`flutter test --coverage`)
- [x] `flutter build apk --release` genera el APK (56,0 MB)
- [x] Sin cambios funcionales: solo const, llaves, import sin uso, operador `??`, nombres de locales y color deprecado

## Verificación
```bash
cd Frontend/Mobile
flutter analyze
flutter test --coverage
flutter build apk --release
```

## Checklist de cierre (la IA lo marca)
- [x] Implementado únicamente el archivo del alcance
- [x] Suite completa en verde (883/883)
- [x] `flutter analyze` sin errores nuevos
- [x] Validado en dispositivo base Android 360 × 800 dp (tests visuales)
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
