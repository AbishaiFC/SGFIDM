---
id: FL-DT-05
fase: DT
tipo: correctivo
titulo: Goldens por plataforma para CI verde en Ubuntu sin perder regresión visual
estado: hecho
agente: OpenCode
actualizado: 2026-12-11
dependencias: FL-F7-02, FL-F7-03
---

# FL-DT-05 — Goldens por plataforma

> **Regla atómica:** una sola unidad de trabajo. No abrir otro ticket ni tocar archivos fuera de este ticket.
>
> **Dispositivo base:** Android, teléfono 360 × 800 dp (Material 3).

## Objetivo
El run de `flutter-solo.yml` sobre `13d2c19` falló: `Analyze` en verde, pero 17 golden tests fallaron con diferencias de 0,08 %–1,23 % porque los PNG se generaron en Windows y la CI corre en Ubuntu (rasterizado de texto distinto). La solución conserva la comparación pixel a pixel en ambos sistemas: goldens de Windows y de Linux separados, seleccionados por `Platform.isLinux`.

## Alcance atómico
- `Frontend/Mobile/test/widget_test.dart` (ruta del golden según plataforma).
- `Frontend/Mobile/test/golden/goldens/linux/*.png` (17 capturas generadas en Ubuntu).
- `.github/workflows/goldens-linux.yml` (job manual de regeneración; no se dispara en push).
- Actualizar SOLO la fila de este ticket en `../CHECKLIST.md` y el informe `Docs/04-Quality/reporte-pruebas-pwa-y-flutter.md`.
- Prohibido: relajar las aserciones de golden, regenerar goldens dentro del job de Test ni desactivar la comparación en CI.

## Referencias
Run fallido: https://github.com/AbishaiFC/SGFIDM/actions/runs/48760421744 (`866 tests passed, 17 failed`).

## Criterios de aceptación
- [x] `flutter analyze`: 0 issues
- [x] Local (Windows): `flutter test --coverage` 883/883 con los goldens existentes
- [x] CI (Ubuntu): Analyze, Test y Build APK en verde con los goldens Linux
- [x] La comparación de imágenes sigue activa en ambos sistemas (sin tolerancias ni omisiones)

## Verificación
```bash
cd Frontend/Mobile
flutter analyze
flutter test --coverage
flutter build apk --release
```

## Checklist de cierre (la IA lo marca)
- [x] Goldens Linux generados en Ubuntu y commitados (17 PNG en `test/golden/goldens/linux/`)
- [x] `expectGolden` selecciona la ruta según la plataforma
- [x] Suite local y CI en verde
- [x] Ticket con `estado: hecho`, agente y fecha
- [x] Fila del CHECKLIST.md actualizada
