# Fases de la migración

Orden de ejecución. No iniciar una fase con dependencias pendientes.

**Base de diseño para todas las fases:** Android (teléfono 360 × 800 dp, Material 3). Web/iOS son compatibilidad secundaria, nunca la referencia visual.

| Fase | Nombre | Contenido | Salida |
|---|---|---|---|
| F0 | Fundamentos | Proyecto Flutter, lints y arnés de tests | Proyecto ejecutable |
| F1 | Contrato de datos | Seed JSON, modelos, repositorios HTTP/mock, caché y ViewModels | Capa de datos parity con el PWA |
| F2 | Design System | Un widget por ticket, desde tokens hasta organismos | Widgets reutilizables con tests |
| F3 | Shell y navegación | Router, sidebar/topbar, guards de modo Solo | Navegación completa del MVP |
| F4 | Vistas del MVP | Una vista por ticket, 15 rutas del modo Solo | MVP funcional |
| F5 | Reglas de negocio | Un caso límite por ticket (roles, caja, PIN, T9, B13…) | Reglas centralizadas y testeadas |
| F6 | Backlog | Fuera del MVP: INV-09..12, CONF-06/08/09, otros roles/modos | No iniciar |
| F7 | Verificación | Matriz de cobertura, golden tests Android 360 × 800 dp y CI con `flutter build apk` | MVP cerrado |

## Backlog F6 (no abrir todavía)
- INV-09..12: detalle de transferencia, enviar/recibir/cancelar/rechazar.
- CONF-06/08/09: detalle de auditoría, drawer de método de pago, confirmación de cambio de modo.
- Roles, empleados, sucursales, notificaciones avanzadas y modos Con Empleados / Con Sucursales.
- Impresión térmica real, escáner nativo y exportación XLSX (dependen de plugins/backend).
