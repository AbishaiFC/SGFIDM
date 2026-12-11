---
id: FL-DT-02
fase: DT
tipo: correctivo
titulo: Warnings unused_field en ReportsViewModel (FL-F1-23)
estado: hecho
agente: Kilo
actualizado: 2026-12-11
dependencias: FL-F1-23
---

# FL-DT-02 — Warnings unused_field en ReportsViewModel

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3). Web/iOS son compatibilidad secundaria.

## Objetivo
`lib/presentation/viewmodels/reports_viewmodel.dart` declara 7 campos de configuración (`_period`, `_branches`, `_filters`, `_format`, `_separator`, `_includeTotals`, `_rowCount`) con setters públicos pero ningún lector: 7 warnings `unused_field` en `flutter analyze`.

## Alcance atómico
- Archivo principal: `lib/presentation/viewmodels/reports_viewmodel.dart`
- Test: `test/presentation/viewmodels/reports_viewmodel_test.dart` (solo si cambia la API pública)
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md`.
- Prohibido: modificar el PWA, otros tickets, otras vistas u otros widgets.

## Referencias
Docs/02-Plan/Migracion_Flutter_Solo/RECONCILIACION_2026-12-10.md §5 y P-06.

## Dependencias
FL-F1-23

## Criterios de aceptación
- [x] Decisión explícita: eliminar campos+setters sin uso o cablearlos como defaults de `requestExport`
- [x] `flutter analyze` sin los 7 `unused_field` de `reports_viewmodel.dart`
- [x] `reports_viewmodel_test.dart` y tests de reportes en verde

## Verificación
```bash
cd Frontend/Mobile
flutter analyze lib/presentation/viewmodels/reports_viewmodel.dart
flutter test test/presentation/viewmodels/reports_viewmodel_test.dart --timeout 60s
```

## Checklist de cierre (la IA lo marca)
- [x] Implementado únicamente el archivo del alcance
- [x] Test creado/actualizado y en verde
- [x] `flutter analyze` sin errores nuevos
- [x] Validado en dispositivo base Android 360 × 800 dp
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
