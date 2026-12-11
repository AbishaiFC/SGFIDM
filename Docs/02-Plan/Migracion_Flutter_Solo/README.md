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

Progreso confirmado: **56/87 tickets hechos** (F0, F1 y F2 completos, mergeados en HEAD `dee2677`). Los 31 tickets restantes (F3–F7) tienen un borrador local sin commitear ni validar; no se contabilizan como hechos hasta su commit ticket por ticket. Ver [RECONCILIACION_2026-12-10.md](RECONCILIACION_2026-12-10.md).