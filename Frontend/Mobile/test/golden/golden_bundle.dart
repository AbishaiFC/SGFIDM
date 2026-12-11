// Ticket FL-F7-02 — Fixture determinista de pantallas para golden tests.
//
// Construye cada pantalla del MVP Solo con datos mock conocidos (sin
// repositorios ni red) para que las capturas doradas a 360 × 800 dp sean
// estables. Casos: los 14 frames `ADM - Solo` del inventario Figma
// (§3.1: first-steps ×2 variantes, dashboard ×2, activity, pos, cash,
// open-cash, close-cash, register-product, register-expense, reports,
// inventory, settings) más 3 pantallas de soporte sin frame propio
// (login AUTH-01, welcome INICIO-01, products PROD-01). Total: 17 casos.

import 'package:flutter/material.dart';
import 'package:sgfidm_mobile/core/router/app_router.dart' show firstStepTitles;
import 'package:sgfidm_mobile/core/theme/app_theme.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/close_cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/cash/open_cash_page.dart';
import 'package:sgfidm_mobile/presentation/pages/dashboard/activity_panel.dart';
import 'package:sgfidm_mobile/presentation/pages/dashboard/dashboard_page.dart';
import 'package:sgfidm_mobile/presentation/pages/finance/register_expense_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/first_steps_page.dart';
import 'package:sgfidm_mobile/presentation/pages/home/welcome_config_page.dart';
import 'package:sgfidm_mobile/presentation/pages/inventory/inventory_page.dart';
import 'package:sgfidm_mobile/presentation/pages/pos/pos_terminal_page.dart';
import 'package:sgfidm_mobile/presentation/pages/products/products_page.dart';
import 'package:sgfidm_mobile/presentation/pages/products/register_product_page.dart';
import 'package:sgfidm_mobile/presentation/pages/reports/reports_page.dart';
import 'package:sgfidm_mobile/presentation/pages/settings/settings_page.dart';

/// Envuelve una pantalla en el [MaterialApp] con el tema claro del DS.
Widget goldenApp(Widget home) =>
    MaterialApp(theme: AppTheme.light(), home: home);

/// Un caso dorado: nombre de archivo (sin extensión) y constructor de pantalla.
typedef GoldenCase = ({String name, Widget Function() build});

FirstStepsPage _firstSteps(int completed) => FirstStepsPage(
      steps: firstStepTitles,
      completedCount: completed,
      stepDone: List<bool>.generate(
        firstStepTitles.length,
        (i) => i < completed,
      ),
    );

/// Los 17 casos dorados del MVP Solo, en orden de flujo.
final List<GoldenCase> goldenCases = <GoldenCase>[
  // Soporte (sin frame ADM-Solo).
  (name: 'login', build: () => const LoginPage()),
  (name: 'welcome', build: () => const WelcomeConfigPage()),
  // Frames 1 y 2: INICIO-02 (0 pasos y variante con avance).
  (name: 'first_steps', build: () => _firstSteps(0)),
  (name: 'first_steps_done', build: () => _firstSteps(2)),
  // Frames 3 y 4: INICIO-03 poblado y vacío.
  (
    name: 'dashboard',
    build: () => const DashboardPage(
      indicators: [
        DashboardIndicator(label: 'Ventas de hoy', value: '\$1,250.00'),
        DashboardIndicator(label: 'Gastos de hoy', value: '\$300.00'),
        DashboardIndicator(label: 'Utilidad', value: '\$950.00'),
      ],
      alerts: ['Stock bajo: Coca-Cola 600 ml'],
      activities: ['Venta VTA-001 — \$25.00'],
    ),
  ),
  (name: 'dashboard_empty', build: () => const DashboardPage(isEmpty: true)),
  // Frame 5: INICIO-06.
  (
    name: 'activity',
    build: () => const ActivityPanel(activities: [
      'Venta VTA-001 — \$25.00',
      'Venta VTA-002 — \$50.00',
      'Gasto — Renta \$300.00',
    ]),
  ),
  // Soporte sin frame ADM-Solo: PROD-01.
  (
    name: 'products',
    build: () => const ProductsPage(products: [
      ProductItem(name: 'Coca-Cola 600 ml', price: '\$25.00', code: 'PROD-001'),
      ProductItem(name: 'Sabritas 45 g', price: '\$18.00', code: 'PROD-002'),
    ]),
  ),
  // Frame 10: PROD-02.
  (name: 'register_product', build: () => const RegisterProductPage()),
  // Frame 13: INV-01.
  (
    name: 'inventory',
    build: () => const InventoryPage(items: [
      InventoryItem(productName: 'Coca-Cola 600 ml', stock: 3, lowStock: true),
      InventoryItem(productName: 'Sabritas 45 g', stock: 24),
    ]),
  ),
  // Frame 6: POS-01 con carrito poblado.
  (
    name: 'pos',
    build: () => const PosTerminalPage(
      cartItems: [
        PosCartItem(name: 'Coca-Cola 600 ml', price: '\$25.00', quantity: 2),
      ],
      total: '50.00',
    ),
  ),
  // Frame 7: CAJ-01 con caja abierta.
  (
    name: 'cash',
    build: () => const CashPage(
      isOpen: true,
      balance: '1,500.00',
      movementLines: ['Apertura — \$500.00', 'Venta VTA-001 — \$25.00'],
    ),
  ),
  // Frame 8: CAJ-02.
  (name: 'open_cash', build: () => const OpenCashPage(suggestedAmount: '500')),
  // Frame 9: CAJ-03/05.
  (
    name: 'close_cash',
    build: () => const CloseCashPage(expectedAmount: '2,000.00'),
  ),
  // Frame 11: FIN-08.
  (
    name: 'register_expense',
    build: () => const RegisterExpensePage(
      categories: ['Renta', 'Servicios'],
      paymentMethods: ['Efectivo'],
    ),
  ),
  // Frame 12: REP-01.
  (
    name: 'reports',
    build: () => const ReportsPage(
      reports: ['Ventas', 'Inventario', 'Finanzas'],
      canExport: true,
    ),
  ),
  // Frame 14: CONF-01.
  (
    name: 'settings',
    build: () => const SettingsPage(items: [
      SettingsItem(title: 'Negocio', icon: Icons.store),
      SettingsItem(title: 'Sucursal', icon: Icons.storefront_outlined),
      SettingsItem(title: 'Métodos de pago', icon: Icons.payment_outlined),
    ]),
  ),
];
