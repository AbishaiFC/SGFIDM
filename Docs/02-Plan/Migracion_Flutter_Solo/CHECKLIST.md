# Checklist — Migración Flutter · MVP modo Solo

Estado actualizado: 2026-12-10. **Una IA = un ticket = una unidad atómica.**

> **Reconciliación 2026-12-10 (HEAD `dee2677`):** las filas FL-F3-01…FL-F7-03 volvieron a `pendiente`. Esos 31 tickets tienen un borrador local (código y tests en el árbol de trabajo, sin commitear) que aún no supera la validación de sus criterios; ver [RECONCILIACION_2026-12-10.md](RECONCILIACION_2026-12-10.md). Agente/fecha en esas filas = trazabilidad del borrador, no cierre. Ningún ticket pasa a `hecho` sin su commit propio.

**Dispositivo base de todo el MVP: Android, teléfono 360 × 800 dp (Material 3).** iOS y web son compatibilidad secundaria; no se diseña primero para navegador ni para escritorio. Ver `Frontend/Mobile/AGENTS.md`.

## Protocolo
1. Elegir UN ticket con estado `pendiente` cuyas dependencias estén `hecho`.
2. Abrir su archivo en `TICKETS/`, cambiar `estado: en_curso`, poner tu nombre de agente y fecha.
3. Implementar SOLO el archivo del alcance + su test + su fila aquí.
4. Ejecutar los comandos de verificación del ticket.
5. Marcar `estado: hecho` en el ticket y actualizar esta fila.
6. Si te bloqueas: `estado: bloqueado` y escribe el motivo en la fila.

Estados: `pendiente` · `en_curso` · `hecho` · `bloqueado`.

| ID       | Fase | Tipo         | Título                                          | Estado    | Agente      | Actualizado | Ticket                       |
| -------- | ---- | ------------ | ----------------------------------------------- | --------- | ----------- | ----------- | ---------------------------- |
| FL-F0-01 | F0   | proyecto     | Bootstrap del proyecto Flutter                  | hecho     | OpenCode    | 2026-12-07  | [abrir](TICKETS/FL-F0-01.md) |
| FL-F0-02 | F0   | herramientas | Análisis, formato y arnés de tests              | hecho     | OpenCode    | 2026-12-07  | [abrir](TICKETS/FL-F0-02.md) |
| FL-F1-01 | F1   | datos        | Exportar semilla mock a JSON                    | hecho     | OpenCode    | 2026-12-07  | [abrir](TICKETS/FL-F1-01.md) |
| FL-F1-02 | F1   | modelo       | Modelos de identidad, roles y permisos          | hecho     | OpenCode    | 2026-12-07  | [abrir](TICKETS/FL-F1-02.md) |
| FL-F1-03 | F1   | modelo       | Modelos de organización y catálogo              | hecho     | OpenCode    | 2026-12-07  | [abrir](TICKETS/FL-F1-03.md) |
| FL-F1-04 | F1   | modelo       | Modelos de operaciones                          | hecho     | Copilot     | 2026-12-08  | [abrir](TICKETS/FL-F1-04.md) |
| FL-F1-05 | F1   | modelo       | Modelos de dashboard, notificaciones y reportes | hecho     | Antigravity | 2026-12-08  | [abrir](TICKETS/FL-F1-05.md) |
| FL-F1-06 | F1   | datos        | Cliente HTTP, rutas API e interceptor mock      | hecho     | Antigravity | 2026-12-08  | [abrir](TICKETS/FL-F1-06.md) |
| FL-F1-07 | F1   | repositorio  | Repositorio de autenticación                    | hecho     | Antigravity | 2026-12-08  | [abrir](TICKETS/FL-F1-07.md) |
| FL-F1-08 | F1   | repositorio  | Repositorio de negocio y configuración          | hecho     | Antigravity | 2026-12-08  | [abrir](TICKETS/FL-F1-08.md) |
| FL-F1-09 | F1   | repositorio  | Repositorio de productos y categorías           | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-09.md) |
| FL-F1-10 | F1   | repositorio  | Repositorio de ventas y operaciones pendientes  | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-10.md) |
| FL-F1-11 | F1   | repositorio  | Repositorio de caja                             | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-11.md) |
| FL-F1-12 | F1   | repositorio  | Repositorio de finanzas                         | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-12.md) |
| FL-F1-13 | F1   | repositorio  | Repositorio del dashboard                       | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-13.md) |
| FL-F1-14 | F1   | repositorio  | Repositorio de reportes y exportaciones         | hecho     | fitGlow     | 2026-12-09  | [abrir](TICKETS/FL-F1-14.md) |
| FL-F1-15 | F1   | repositorio  | Repositorio de notificaciones                   | hecho     | fitGlow     | 2026-12-08  | [abrir](TICKETS/FL-F1-15.md) |
| FL-F1-16 | F1   | datos        | Caché local con Drift                           | hecho     | Kilo        | 2026-12-08  | [abrir](TICKETS/FL-F1-16.md) |
| FL-F1-17 | F1   | viewmodel    | ViewModel de sesión, rol y permisos             | hecho     | Kilo        | 2026-12-08  | [abrir](TICKETS/FL-F1-17.md) |
| FL-F1-18 | F1   | viewmodel    | ViewModel del dashboard                         | hecho     | Kilo        | 2026-12-08  | [abrir](TICKETS/FL-F1-18.md) |
| FL-F1-19 | F1   | viewmodel    | ViewModel de productos                          | hecho     | Kilo        | 2026-12-08  | [abrir](TICKETS/FL-F1-19.md) |
| FL-F1-20 | F1   | viewmodel    | ViewModel del POS                               | hecho     | Kilo        | 2026-12-08  | [abrir](TICKETS/FL-F1-20.md) |
| FL-F1-21 | F1   | viewmodel    | ViewModel de caja                               | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F1-21.md) |
| FL-F1-22 | F1   | viewmodel    | ViewModel de finanzas                           | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F1-22.md) |
| FL-F1-23 | F1   | viewmodel    | ViewModel de reportes                           | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F1-23.md) |
| FL-F2-01 | F2   | widget       | Tema y tokens                                   | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-01.md) |
| FL-F2-02 | F2   | widget       | Widget SfButton                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-02.md) |
| FL-F2-03 | F2   | widget       | Widget SfIconButton                             | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-03.md) |
| FL-F2-04 | F2   | widget       | Widget SfTextField                              | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-04.md) |
| FL-F2-05 | F2   | widget       | Widget SfPasswordField                          | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-05.md) |
| FL-F2-06 | F2   | widget       | Widget SfPinField                               | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-06.md) |
| FL-F2-07 | F2   | widget       | Widget SfCheckbox                               | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-07.md) |
| FL-F2-08 | F2   | widget       | Widget SfSegmentedButton                        | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-08.md) |
| FL-F2-09 | F2   | widget       | Widget SfSelect                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-09.md) |
| FL-F2-10 | F2   | widget       | Widget SfSearchBar                              | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-10.md) |
| FL-F2-11 | F2   | widget       | Widget SfBadge                                  | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-11.md) |
| FL-F2-12 | F2   | widget       | Widget SfAvatar                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-12.md) |
| FL-F2-13 | F2   | widget       | Widget SfProgress                               | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-13.md) |
| FL-F2-14 | F2   | widget       | Widget SfTooltip                                | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-14.md) |
| FL-F2-15 | F2   | widget       | Widget SfDivider                                | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-15.md) |
| FL-F2-16 | F2   | widget       | Widget SfPanelCard                              | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-16.md) |
| FL-F2-17 | F2   | widget       | Widget SfIndicatorCard                          | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-17.md) |
| FL-F2-18 | F2   | widget       | Widget SfEmptyState                             | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-18.md) |
| FL-F2-19 | F2   | widget       | Widget SfDialog                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-19.md) |
| FL-F2-20 | F2   | widget       | Widget SfNotification                           | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-20.md) |
| FL-F2-21 | F2   | widget       | Widget SfTicket                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-21.md) |
| FL-F2-22 | F2   | widget       | Widget SfHeaderTable                            | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-22.md) |
| FL-F2-23 | F2   | widget       | Widget SfRowTable                               | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-23.md) |
| FL-F2-24 | F2   | widget       | Widget SfPaginatedTable                         | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-24.md) |
| FL-F2-25 | F2   | widget       | Widget SfAdminTable                             | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-25.md) |
| FL-F2-26 | F2   | widget       | Widget SfTopBar                                 | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-26.md) |
| FL-F2-27 | F2   | widget       | Widget SfSidebarItem                            | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-27.md) |
| FL-F2-28 | F2   | widget       | Widget SfSidebar                                | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-28.md) |
| FL-F2-29 | F2   | widget       | Widget SfFirstUseTour                           | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-29.md) |
| FL-F2-30 | F2   | widget       | Widget SfReportHeader                           | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-30.md) |
| FL-F2-31 | F2   | widget       | Widget SfConfirmationSheet                      | hecho     | Kilo        | 2026-12-09  | [abrir](TICKETS/FL-F2-31.md) |
| FL-F3-01 | F3   | navegación   | Router go_router del MVP Solo                   | hecho     | Kilo        | 2026-12-11  | [abrir](TICKETS/FL-F3-01.md) |
| FL-F3-02 | F3   | shell        | Shell con sidebar y topbar                      | hecho     | Kilo        | 2026-12-11  | [abrir](TICKETS/FL-F3-02.md) |
| FL-F3-03 | F3   | navegación   | Guards de modo Solo                             | hecho     | Kilo        | 2026-12-11  | [abrir](TICKETS/FL-F3-03.md) |
| FL-F4-01 | F4   | vista        | AUTH-01 Login del propietario                   | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-01.md) |
| FL-F4-02 | F4   | vista        | INICIO-01 Bienvenida y configuración            | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-02.md) |
| FL-F4-03 | F4   | vista        | INICIO-02 Primeros pasos                        | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-03.md) |
| FL-F4-04 | F4   | vista        | INICIO-03 Dashboard operativo                   | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-04.md) |
| FL-F4-05 | F4   | vista        | INICIO-06 Actividad reciente                    | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-05.md) |
| FL-F4-06 | F4   | vista        | PROD-01 Catálogo de productos                   | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-06.md) |
| FL-F4-07 | F4   | vista        | PROD-02 Registrar producto                      | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-07.md) |
| FL-F4-08 | F4   | vista        | INV-01 Existencias generales                    | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-08.md) |
| FL-F4-09 | F4   | vista        | POS-01 Terminal de venta                        | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-09.md) |
| FL-F4-10 | F4   | vista        | CAJ-01 Caja / sesión activa                     | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-10.md) |
| FL-F4-11 | F4   | vista        | CAJ-02 Abrir caja                               | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-11.md) |
| FL-F4-12 | F4   | vista        | CAJ-03/05 Cerrar caja y resumen                 | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-12.md) |
| FL-F4-13 | F4   | vista        | FIN-08 Registrar gasto                          | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-13.md) |
| FL-F4-14 | F4   | vista        | REP-01 Centro de reportes                       | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-14.md) |
| FL-F4-15 | F4   | vista        | CONF-01 Configuración (hub)                     | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F4-15.md) |
| FL-F5-01 | F5   | regla        | Flags de modo del negocio                       | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-01.md) |
| FL-F5-02 | F5   | regla        | Matriz de roles y permisos                      | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-02.md) |
| FL-F5-03 | F5   | regla        | Estado vacío T39 por sin sucursal               | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-03.md) |
| FL-F5-04 | F5   | regla        | Caja huérfana R1-R7                             | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-04.md) |
| FL-F5-05 | F5   | regla        | PIN y bloqueo de terminal                       | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-05.md) |
| FL-F5-06 | F5   | regla        | Ingreso comercial vs flujo de efectivo          | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-06.md) |
| FL-F5-07 | F5   | regla        | Comprobante térmico y leyenda                   | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-07.md) |
| FL-F5-08 | F5   | regla        | Auditoría de eventos sensibles                  | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-08.md) |
| FL-F5-09 | F5   | regla        | Permiso de exportación y límite                 | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-09.md) |
| FL-F5-10 | F5   | regla        | Auto-cierre de confirmación POS                 | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F5-10.md) |
| FL-F7-01 | F7   | verificación | Matriz de cobertura MVP Solo                    | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F7-01.md) |
| FL-F7-02 | F7   | verificación | Golden tests contra Figma                       | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F7-02.md) |
| FL-F7-03 | F7   | verificación | CI y cierre del MVP Solo                        | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-F7-03.md) |

## Deuda técnica (correctivos P-06, fuera del conteo 87)

| ID | Fase | Tipo | Título | Estado | Agente | Fecha | Ticket |
|---|---|---|---|---|---|---|---|
| FL-DT-01 | DT | correctivo | Test agregación 24 h notificaciones (FL-F1-15) | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-DT-01.md) |
| FL-DT-02 | DT | correctivo | Warnings unused_field ReportsViewModel (FL-F1-23) | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-DT-02.md) |
| FL-DT-03 | DT | correctivo | Resto de issues de analyze (casts, variables, hex) | hecho     | Kilo       | 2026-12-11 | [abrir](TICKETS/FL-DT-03.md) |
| FL-DT-04 | DT | correctivo | Issues de analyze restantes con Flutter 3.47.7 | hecho     | OpenCode   | 2026-12-11 | [abrir](TICKETS/FL-DT-04.md) |
| FL-DT-05 | DT | correctivo | Goldens por plataforma para CI verde en Ubuntu | hecho     | OpenCode   | 2026-12-11 | [abrir](TICKETS/FL-DT-05.md) |
| FL-DT-06 | DT | correctivo | Alineación del tema Flutter con el DS SGFIDM | hecho     | OpenCode   | 2026-12-11 | [abrir](TICKETS/FL-DT-06.md) |

## Resumen
- Total de tickets: 87
- Hechos: 87 (F0: 2, F1: 23, F2: 31, F3: 3, F4: 15, F5: 10, F7: 3)
- Pendientes del MVP Solo: 0
- Deuda técnica correctiva (sección propia, fuera del conteo 87): FL-DT-01..04 hechos; el test de agregación 24 h (FL-F1-15) quedó en verde y `flutter analyze` completo quedó en 0 issues (106 → 0 con Flutter 3.47.7).
- Verificación de cierre (FL-F7-03 / FL-DT-04 / FL-DT-05, 2026-12-11): `flutter analyze` 0 issues, suite completa 883/883 con `flutter test --coverage` y `flutter build apk --release` local OK (56 MB). GitHub Actions en verde sobre `4f159ef`: `flutter-solo.yml` (Flutter 3.47.7) Analyze ✓, Test ✓ (883 tests), Build APK ✓ (58,7 MB) — https://github.com/AbishaiFC/SGFIDM/actions/runs/48762242499 ; `ci.yml` (PWA) ✓ — https://github.com/AbishaiFC/SGFIDM/actions/runs/48762242501.
- F6 (backlog) fuera de alcance del MVP Solo, según FASES.md.
