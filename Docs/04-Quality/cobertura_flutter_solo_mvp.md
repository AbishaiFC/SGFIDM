# Cobertura Flutter Solo MVP

Matriz de trazabilidad de las 15 vistas del MVP Solo (FL-F7-01).
La ruta Flutter es la canónica de `app_router.dart` (`mvpPaths`) y coincide
con la ruta del PWA; `coverage_matrix_test.dart` verifica que la tabla y el
router no vuelvan a divergir y que cada test exista en disco.

| Vista | Ruta PWA | Ruta Flutter | Figma | Widget | ViewModel/Repositorio | Test |
|---|---|---|---|---|---|---|
| AUTH-01 | /auth/admin/login | /auth/admin/login | Sin frame ADM-Solo (soporte) | LoginPage | SessionViewModel | login_page_test.dart |
| INICIO-01 | /home/configure | /home/configure | Sin frame ADM-Solo (soporte) | WelcomeConfigPage | BusinessRepository (host) | welcome_config_page_test.dart |
| INICIO-02 | /home/first-steps | /home/first-steps | Dashboard - primeros pasos · 0 pasos (frame 1) | FirstStepsPage | firstStepsProvider | first_steps_page_test.dart |
| INICIO-03 | /dashboard | /dashboard | Dashboard - operativo (frame 3) | DashboardPage | DashboardViewModel | dashboard_page_test.dart |
| INICIO-06 | /dashboard (panel) | /dashboard/activity | Actividad reciente (frame 5) | ActivityPanel | recentActivityProvider | activity_panel_test.dart |
| PROD-01 | /products | /products | Sin frame ADM-Solo | ProductsPage | ProductsViewModel | products_page_test.dart |
| PROD-02 | /products/registrar | /products/registrar | Registro de productos (frame 10) | RegisterProductPage | ProductsRepository (host) | register_product_page_test.dart |
| INV-01 | /inventory | /inventory | Existencias generales (frame 13) | InventoryPage | inventoryItemsProvider | inventory_page_test.dart |
| POS-01 | /pos | /pos | Terminal de venta (frame 6) | PosTerminalPage | PosViewModel | pos_terminal_page_test.dart |
| CAJ-01 | /cash | /cash | Caja (frame 7) | CashPage | CashViewModel | cash_page_test.dart |
| CAJ-02 | /cash/open | /cash/open | Abrir caja (frame 8) | OpenCashPage | CashViewModel | open_cash_page_test.dart |
| CAJ-03/05 | /cash/close | /cash/close | Cerrar caja (frame 9) | CloseCashPage | CashViewModel | close_cash_page_test.dart |
| FIN-08 | /finance/gastos/registrar | /finance/gastos/registrar | Registrar gasto (frame 11) | RegisterExpensePage | FinanceViewModel | register_expense_page_test.dart |
| REP-01 | /reports | /reports | Reportes (frame 12) | ReportsPage | ReportsViewModel | reports_page_test.dart |
| CONF-01 | /dashboard/settings | /dashboard/settings | Configuración `1145:86760` (frame 14) | SettingsPage | BusinessRepository (host) | settings_page_test.dart |

Notas:

- INICIO-06 es un panel dentro de `/dashboard` en el PWA; en Flutter es la
  ruta propia `/dashboard/activity`.
- Los frames citados son los 14 de `ADM - Solo` del inventario Figma
  (`Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md` §3.1).

## Brechas documentadas (no implementadas en MVP Solo)

- INV-09..12: funcionalidad pendiente en el PWA; fuera del MVP Solo.
- CONF-06, CONF-08 y CONF-09: funcionalidad pendiente en el PWA (dependen
  de otros modos); fuera del MVP Solo.

Ninguna brecha se simula como implementada: no existen rutas ni widgets
Flutter para INV-09..12 ni CONF-06/08/09 en el MVP Solo.
