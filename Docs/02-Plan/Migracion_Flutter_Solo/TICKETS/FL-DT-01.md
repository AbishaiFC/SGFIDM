---
id: FL-DT-01
fase: DT
tipo: correctivo
titulo: Test agregación 24 h de notificaciones en verde (FL-F1-15)
estado: hecho
agente: Kilo
actualizado: 2026-12-11
dependencias: FL-F1-15
---

# FL-DT-01 — Test agregación 24 h de notificaciones en verde

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3). Web/iOS son compatibilidad secundaria.

## Objetivo
`test/data/notifications_repository_test.dart:434` («findAggregate devuelve existente dentro de la ventana») falla en HEAD desde FL-F1-15: Expected not null, Actual null. Hipótesis de la reconciliación §5: ventana de agregación de 24 h contra marcas de tiempo seed/fijas del test.

## Alcance atómico
- Archivo principal: `lib/data/repositories/notifications_repository.dart` (o su seed de test si la causa es del test)
- Test: `test/data/notifications_repository_test.dart`
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md`.
- Prohibido: modificar el PWA, otros tickets, otras vistas u otros widgets.

## Referencias
Docs/02-Plan/Migracion_Flutter_Solo/RECONCILIACION_2026-12-10.md §5 y P-06; Specs §11.2.

## Dependencias
FL-F1-15

## Criterios de aceptación
- [x] Causa raíz identificada (repositorio o seed del test) y corregida en el nivel correcto
- [x] `flutter test test/data/notifications_repository_test.dart` en verde completo
- [x] Sin debilitar la ventana de 24 h ni el resto de aserciones de agregación

## Verificación
```bash
cd Frontend/Mobile
flutter analyze lib/data/repositories/notifications_repository.dart test/data/notifications_repository_test.dart
flutter test test/data/notifications_repository_test.dart --timeout 60s
```

## Checklist de cierre (la IA lo marca)
- [x] Implementado únicamente el archivo del alcance
- [x] Test creado/actualizado y en verde
- [x] `flutter analyze` sin errores nuevos
- [x] Validado en dispositivo base Android 360 × 800 dp
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
