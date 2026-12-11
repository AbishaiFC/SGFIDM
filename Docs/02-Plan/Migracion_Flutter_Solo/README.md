# Migración Flutter — MVP modo Solo

Sistema de tickets atómicos para migrar el PWA de SGFIDM a Flutter. Cada ticket es **una vista, un widget o una unidad de datos**. Una IA trabaja un ticket a la vez y no toca nada más.

## Documentos
- [CHECKLIST.md](CHECKLIST.md) — estado de todos los tickets (la fuente de verdad del progreso).
- [RECONCILIACION_2026-12-10.md](RECONCILIACION_2026-12-10.md) — reconciliación técnica contra HEAD `dee2677`: conteos reales, discrepancias e impedimentos de los 31 tickets F3–F7 en borrador local.
- [FASES.md](FASES.md) — fases, orden y dependencias.
- `TICKETS/*.md` — un archivo por ticket, con criterios y checklist de cierre.

## Alcance del MVP
Modo **Solo** del Administrador: 14 frames prototipados en Figma (`ADM - Solo`) más las vistas de soporte necesarias para arrancar (login y bienvenida). Fuera de alcance: roles/empleados/sucursales completos, INV-09..12 y CONF-06/08/09 (dependen de backend o de otros modos).

## Proyecto Flutter
`Frontend/Mobile/` · Flutter 3.47.7 · Dart 3.13.5.

**Dispositivo base: Android, teléfono 360 × 800 dp (Material 3, API 34 de referencia).** iOS y web existen solo como compatibilidad secundaria; ningún ticket debe diseñar primero para escritorio o navegador. Los drawers/modales del PWA se convierten en rutas de pantalla completa; el sidebar de 248 px se convierte en `NavigationDrawer`. Golden tests a 360 × 800 dp y comprobación a 320 dp.

Reglas de trabajo: ver `Frontend/Mobile/AGENTS.md`. Referencias: Specs v2.3, Inventario de vistas, PWA (`Frontend/PWA/src/app`) y Figma SGFIDM.

Progreso confirmado: **87/87 tickets hechos** (F0–F5 y F7 completos; F6 es backlog fuera del alcance del MVP Solo). La deuda técnica correctiva FL-DT-01..03 (fuera del conteo) también está cerrada y `flutter analyze` quedó en 0 issues. Verificación de cierre (FL-F7-03): suite completa 883/883 con cobertura y APK release local OK; la corrida de GitHub Actions (Flutter 3.47.7) se confirma con el próximo push a una rama del workflow. Histórico: [RECONCILIACION_2026-12-10.md](RECONCILIACION_2026-12-10.md).