---
id: FL-DT-03
fase: DT
tipo: correctivo
titulo: Resto de issues de flutter analyze (casts nulos, variables sin usar, hex de color)
estado: hecho
agente: Kilo
actualizado: 2026-12-11
dependencias: FL-F7-02
---

# FL-DT-03 — Resto de issues de flutter analyze

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3). Web/iOS son compatibilidad secundaria.

## Objetivo
Tras FL-DT-01 y FL-DT-02, `flutter analyze` completo debe quedar sin issues. Restan 17: 11 `cast_from_null_always_fails` en tests de ViewModels (cash/finance/reports), 5 `unused_local_variable` (cash_viewmodel_test ×3, sf_button_test, sf_icon_button_test) y 1 `use_full_hex_values_for_flutter_colors` en `app_theme.dart:238`.

## Alcance atómico
- Archivos: los indicados por el propio `flutter analyze` (tests de ViewModels, `sf_button_test.dart`, `sf_icon_button_test.dart`, `lib/core/theme/app_theme.dart`)
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md`.
- Prohibido: modificar el PWA, otros tickets, otras vistas u otros widgets funcionales; no debilitar aserciones para silenciar el linter.

## Referencias
Docs/02-Plan/Migracion_Flutter_Solo/RECONCILIACION_2026-12-10.md §5 y P-06; FL-F7-03 exige `flutter analyze` verde.

## Dependencias
FL-F7-02; FL-DT-02

## Criterios de aceptación
- [x] `flutter analyze` completo: 0 issues
- [x] Tests afectados en verde sin perder cobertura (los casts nulos se sustituyen manteniendo la intención de la aserción)
- [x] El color de `app_theme.dart:238` usa entero hexadecimal de 8 dígitos con el mismo valor

## Verificación
```bash
cd Frontend/Mobile
flutter analyze
flutter test test/presentation/viewmodels/cash_viewmodel_test.dart test/presentation/viewmodels/finance_viewmodel_test.dart test/presentation/viewmodels/reports_viewmodel_test.dart test/presentation/widgets/atoms/sf_button_test.dart test/presentation/widgets/atoms/sf_icon_button_test.dart --timeout 60s
```

## Checklist de cierre (la IA lo marca)
- [x] Implementado únicamente el archivo del alcance
- [x] Test creado/actualizado y en verde
- [x] `flutter analyze` sin errores nuevos
- [x] Validado en dispositivo base Android 360 × 800 dp
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
