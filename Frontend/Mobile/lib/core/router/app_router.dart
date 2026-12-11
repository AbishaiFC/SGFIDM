// Ticket FL-F3-01 — Router go_router del MVP Solo.
// Refs: Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md §4; PWA: app.routes.ts + feature routes; Android: back gesture y deep links.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/core/router/solo_guard.dart';
import 'package:sgfidm_mobile/domain/entities/engagement.dart' as domain;
import 'package:sgfidm_mobile/data/repositories/cash_repository.dart';
import 'package:sgfidm_mobile/data/repositories/dashboard_repository.dart';
import 'package:sgfidm_mobile/data/repositories/finance_repository.dart';
import 'package:sgfidm_mobile/data/repositories/products_repository.dart';
import 'package:sgfidm_mobile/data/repositories/reports_repository.dart';
import 'package:sgfidm_mobile/data/repositories/sales_repository.dart';
import 'package:sgfidm_mobile/domain/entities/catalog.dart';
import 'package:sgfidm_mobile/domain/entities/operations.dart' as ops;
import 'package:sgfidm_mobile/domain/usecases/pos_confirmation_policy.dart';
import 'package:sgfidm_mobile/domain/usecases/receipt_policy.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/login_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recover_account_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/recovery_sent_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/register_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/reset_password_page.dart';
import 'package:sgfidm_mobile/presentation/pages/auth/verify_email_page.dart';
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
import 'package:sgfidm_mobile/presentation/shell/app_shell.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/cash_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/dashboard_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/finance_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/products_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/reports_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/pos_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/viewmodels/session_viewmodel.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_empty_state.dart';

/// Ruta de entrada del MVP Solo (idéntica al PWA).
const String loginPath = '/auth/admin/login';

/// Las 15 rutas del MVP Solo (una por vista de la fase F4).
const List<String> mvpPaths = <String>[
  loginPath,
  '/home/configure',
  '/home/first-steps',
  '/dashboard',
  '/dashboard/activity',
  '/products',
  '/products/registrar',
  '/inventory',
  '/pos',
  '/cash',
  '/cash/open',
  '/cash/close',
  '/finance/gastos/registrar',
  '/reports',
  '/dashboard/settings',
];

/// Rutas de infraestructura y flujos de auth sin vista propia en el MVP.
const Set<String> _supportPaths = <String>{
  '/',
  '/home',
  '/auth/admin/register',
  '/auth/admin/verify-email',
  '/auth/admin/recover-account',
  '/auth/admin/recovery-sent',
  '/auth/admin/reset-password',
  '/notifications',
};

/// Títulos de los 4 pasos de INICIO-02 (mismos que el panel del PWA).
const List<String> firstStepTitles = <String>[
  'Agrega tu primer producto',
  'Abre tu cash',
  'Registra tu primera venta',
  'Registra tu primer gasto',
];

/// Rutas destino de cada paso de primeros pasos (mismo orden que [firstStepTitles]).
const List<String> firstStepRoutes = <String>[
  '/products/registrar',
  '/cash/open',
  '/pos',
  '/finance/gastos/registrar',
];

/// Datos de la guía de primeros pasos: títulos fijos del MVP y estado por
/// paso derivado de repositorios (nunca de SharedPreferences).
typedef FirstStepsData = ({List<String> steps, List<bool> done});

/// Derivación pura del progreso de primeros pasos (INICIO-02).
FirstStepsData deriveFirstSteps({
  required bool hasProduct,
  required bool hasCashSession,
  required bool firstSaleDone,
  required bool hasExpense,
}) =>
    (
      steps: firstStepTitles,
      done: <bool>[hasProduct, hasCashSession, firstSaleDone, hasExpense],
    );

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => HttpProductsRepository(apiClient: ref.watch(shellApiProvider)),
);
final cashRepositoryProvider = Provider<CashRepository>(
  (ref) => HttpCashRepository(apiClient: ref.watch(shellApiProvider)),
);
final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => HttpSalesRepository(apiClient: ref.watch(shellApiProvider)),
);
final financeRepositoryProvider = Provider<FinanceRepository>(
  (ref) => HttpFinanceRepository(apiClient: ref.watch(shellApiProvider)),
);
final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => HttpReportsRepository(apiClient: ref.watch(shellApiProvider)),
);

/// Progreso real de INICIO-02 desde los repositorios. El paso 3 se marca
/// cuando el negocio ya transitó a `operational` (primera venta confirmada).
final firstStepsProvider = FutureProvider<FirstStepsData>((ref) async {
  final business = await ref.watch(shellBusinessProvider).getBusiness();
  final products =
      await ref.watch(productsRepositoryProvider).listProducts(activeOnly: true);
  final sessions = await ref.watch(cashRepositoryProvider).listSessions();
  final sales =
      await ref.watch(salesRepositoryProvider).listSales(confirmedOnly: true);
  final expenses = await ref.watch(financeRepositoryProvider).listExpenses();
  return deriveFirstSteps(
    hasProduct: products.isNotEmpty,
    hasCashSession: sessions.isNotEmpty,
    firstSaleDone:
        business.state == BusinessState.operational || sales.isNotEmpty,
    hasExpense: expenses.isNotEmpty,
  );
});

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => HttpDashboardRepository(apiClient: ref.watch(shellApiProvider)),
);

/// Periodo seleccionado en INICIO-03 (Hoy por defecto, RF6).
final dashboardRangeProvider =
    StateProvider<domain.DateRangeKey>((ref) => domain.DateRangeKey.hoy);

/// Datos reales del dashboard: sesión + indicadores/alertas del repositorio.
final dashboardDataProvider = FutureProvider<DashboardViewModel>((ref) async {
  final auth = ref.watch(shellAuthProvider);
  final session = ref.watch(sessionViewModelProvider(auth));
  await session.load();
  final vm = ref.watch(
    dashboardViewModelProvider((ref.watch(dashboardRepositoryProvider), session)),
  );
  final user = await auth.getCurrentUser();
  if (user != null) vm.setAccountCode(user.code);
  await vm.load(range: ref.watch(dashboardRangeProvider));
  return vm;
});

String _rangeLabel(domain.DateRangeKey range) => switch (range) {
      domain.DateRangeKey.hoy => 'Hoy',
      domain.DateRangeKey.semana => 'Semana',
      domain.DateRangeKey.mes => 'Mes',
    };

domain.DateRangeKey _rangeFromLabel(String label) => switch (label) {
      'Semana' => domain.DateRangeKey.semana,
      'Mes' => domain.DateRangeKey.mes,
      _ => domain.DateRangeKey.hoy,
    };

/// Línea de actividad reciente para una venta confirmada (INICIO-06).
String formatSaleActivity(ops.Sale sale) => 'Venta ${sale.code} — \$${sale.total}';

/// Actividad reciente real: últimas ventas confirmadas del repositorio.
final recentActivityProvider = FutureProvider<List<String>>((ref) async {
  final sales =
      await ref.watch(salesRepositoryProvider).listSales(confirmedOnly: true);
  final sorted = [...sales]..sort(
      (a, b) => (b.confirmedAt ?? b.createdAt).compareTo(a.confirmedAt ?? a.createdAt),
    );
  return sorted.take(10).map(formatSaleActivity).toList();
});

final productsViewModelProvider = Provider<ProductsViewModel>(
  (ref) => ProductsViewModel(
    ref.watch(productsRepositoryProvider),
    ref.watch(sessionViewModelProvider(ref.watch(shellAuthProvider))),
  ),
);

class _ProductsRoute extends ConsumerStatefulWidget {
  const _ProductsRoute();

  @override
  ConsumerState<_ProductsRoute> createState() => _ProductsRouteState();
}

class _ProductsRouteState extends ConsumerState<_ProductsRoute> {
  late Future<ProductsViewModel> _future;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<ProductsViewModel> _load() async {
    final session =
        ref.read(sessionViewModelProvider(ref.read(shellAuthProvider)));
    await session.load();
    final vm = ref.read(productsViewModelProvider);
    await vm.load(activeOnly: true);
    return vm;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProductsViewModel>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Productos',
            onRetry: () => setState(() => _future = _load()),
          );
        }
        final vm = snapshot.data;
        if (vm == null) return const _RouteLoading(title: 'Productos');
        vm.setSearchQuery(_query);
        return ProductsPage(
          products: vm.filteredProducts
              .map(
                (p) => ProductItem(
                  name: p.name,
                  code: p.code,
                  price: vm.showCosts && p.acquisitionCost != null
                      ? '\$${p.salePrice} · costo \$${p.acquisitionCost}'
                      : '\$${p.salePrice}',
                ),
              )
              .toList(),
          onSearch: (query) => setState(() => _query = query),
        );
      },
    );
  }
}

/// Existencias de solo lectura (INV-01): productos activos del repositorio;
/// la alerta marca `stock <= minimumStock`. Nunca se editan desde la vista.
final inventoryItemsProvider = FutureProvider<List<InventoryItem>>((ref) async {
  final products =
      await ref.watch(productsRepositoryProvider).listProducts(activeOnly: true);
  return products
      .map(
        (p) => InventoryItem(
          productName: p.name,
          stock: p.stock,
          lowStock: p.minimumStock != null && p.stock <= p.minimumStock!,
        ),
      )
      .toList();
});

final posViewModelProvider = Provider<PosViewModel>(
  (ref) => PosViewModel(
    ref.watch(salesRepositoryProvider),
    ref.watch(sessionViewModelProvider(ref.watch(shellAuthProvider))),
  ),
);

class _PosRoute extends ConsumerStatefulWidget {
  const _PosRoute();

  @override
  ConsumerState<_PosRoute> createState() => _PosRouteState();
}

class _PosRouteState extends ConsumerState<_PosRoute> {
  late Future<void> _ready;
  bool _hasOpenCash = false;
  bool _noBranch = false;
  String? _error;
  String? _terminalCode;
  String _businessName = '';
  List<Product> _products = const <Product>[];
  Timer? _autoClose;
  BuildContext? _dialogContext;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    if (session.isModuleBlocked('pos')) {
      _noBranch = true;
      return;
    }
    final user = await auth.getCurrentUser();
    final currentSession = await auth.getCurrentSession();
    _terminalCode = currentSession?.terminalCode;
    final businessRepo = ref.read(shellBusinessProvider);
    try {
      _businessName = (await businessRepo.getBusiness()).name;
    } catch (_) {
      _businessName = '';
    }
    final vm = ref.read(posViewModelProvider);
    if (user != null) vm.setCashierCode(user.code);
    final methods =
        await ref.read(shellBusinessProvider).listPaymentMethods();
    final cashMethods = methods.where((m) => m.isCash && m.activo).toList();
    final method = cashMethods.isNotEmpty
        ? cashMethods.first
        : (methods.isNotEmpty ? methods.first : null);
    if (method != null) {
      vm.setPaymentMethod(method.code, generatesCash: method.isCash);
    }
    _products =
        await ref.read(productsRepositoryProvider).listProducts(activeOnly: true);
    _hasOpenCash = user != null &&
        await ref.read(cashRepositoryProvider).getOpenSession(user.code) != null;
  }

  String _nameOf(String code) {
    for (final p in _products) {
      if (p.code == code) return p.name;
    }
    return code;
  }

  void _addLine(Product product) {
    ref.read(posViewModelProvider).addLine(
          CartLine(
            productCode: product.code,
            quantity: 1,
            frozenUnitPrice: product.salePrice,
            frozenUnitCost: product.acquisitionCost,
            discount: 0,
          ),
        );
    ref.read(posViewModelProvider).registerActivity(DateTime.now());
    setState(() => _error = null);
  }

  Future<void> _pickProduct() async {
    final picked = await showDialog<Product>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Agregar producto'),
        content: SizedBox(
          width: double.maxFinite,
          child: _products.isEmpty
              ? const Text('Sin productos')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return ListTile(
                      title: Text(p.name),
                      subtitle: Text(p.code),
                      trailing: Text('\$${p.salePrice}'),
                      onTap: () => Navigator.of(dialogContext).pop(p),
                    );
                  },
                ),
        ),
      ),
    );
    if (picked != null && mounted) _addLine(picked);
  }

  Future<void> _scanByBarcode() async {
    var code = '';
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Escanear código'),
        content: TextField(
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Código de barras'),
          onChanged: (value) => code = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(code.trim()),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty || !mounted) return;
    final product =
        await ref.read(productsRepositoryProvider).getProductByBarcode(result);
    if (!mounted) return;
    if (product == null) {
      setState(() => _error = 'Producto no encontrado para el código');
    } else {
      _addLine(product);
    }
  }

  Future<void> _checkout() async {
    final vm = ref.read(posViewModelProvider);
    if (vm.isEmpty) {
      setState(() => _error = 'Agrega productos al carrito');
      return;
    }
    try {
      final sale = await vm.confirmSale(
        terminalCode: _terminalCode ?? 'POS-001',
      );
      final receiptLines = const ReceiptPolicy().buildLines(
        businessName: _businessName,
        saleCode: sale.code,
        itemLines: sale.lines
            .map((l) => '${l.quantity} x ${_nameOf(l.productCode)} \$${l.subtotal}')
            .toList(),
        totalLine: 'Total: \$${sale.total}',
      );
      vm.clear();
      ref.invalidate(firstStepsProvider);
      ref.invalidate(dashboardDataProvider);
      if (!mounted) return;
      setState(() => _error = null);
      // B2: la confirmación se auto-cierra a los 3 s (FL-F5-10). El diálogo
      // vive en el Navigator raíz (showDialog por defecto), así que el pop se
      // hace sobre su propio contexto, no sobre el de esta ruta. Tap o
      // «Imprimir comprobante» omiten el autocierre sin volver a cobrar.
      const confirmationPolicy = PosConfirmationPolicy();
      _autoClose?.cancel();
      _autoClose = Timer(
        Duration(seconds: confirmationPolicy.autoCloseDuration()),
        () {
          final dialogContext = _dialogContext;
          if (mounted &&
              dialogContext != null &&
              Navigator.of(dialogContext).canPop()) {
            Navigator.of(dialogContext).pop();
          }
        },
      );
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) {
          _dialogContext = dialogContext;
          return AlertDialog(
            title: const Text('Venta confirmada'),
            content: Text(
              receiptLines.join('\n'),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _autoClose?.cancel();
                  Navigator.of(dialogContext).pop();
                },
                child: const Text('Imprimir comprobante'),
              ),
            ],
          );
        },
      );
      _dialogContext = null;
      _autoClose?.cancel();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo completar la venta. Inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'POS',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (!snapshot.hasData && snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'POS');
        }
        if (_noBranch) {
          return _NoBranchState(
            title: 'POS',
            message: ref
                .read(
                  sessionViewModelProvider(ref.read(shellAuthProvider)),
                )
                .noBranchMessage,
          );
        }
        if (!_hasOpenCash) {
          return Scaffold(
            appBar: AppBar(title: const Text('POS')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Abre una caja para vender'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _go(context, '/cash/open'),
                      child: const Text('Abrir caja'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        final vm = ref.watch(posViewModelProvider);
        return PosTerminalPage(
          cartItems: vm.lines
              .map(
                (line) => PosCartItem(
                  name: _nameOf(line.productCode),
                  price: '\$${line.frozenUnitPrice}',
                  quantity: line.quantity,
                ),
              )
              .toList(),
          total: vm.total.toStringAsFixed(2),
          errorMessage: _error,
          onAddProduct: _pickProduct,
          onScan: _scanByBarcode,
          onCheckout: _checkout,
        );
      },
    );
  }
}

final cashViewModelProvider = Provider<CashViewModel>(
  (ref) => CashViewModel(
    ref.watch(cashRepositoryProvider),
    ref.watch(sessionViewModelProvider(ref.watch(shellAuthProvider))),
  ),
);

class _CashRoute extends ConsumerStatefulWidget {
  const _CashRoute();

  @override
  ConsumerState<_CashRoute> createState() => _CashRouteState();
}

class _CashRouteState extends ConsumerState<_CashRoute> {
  late Future<void> _ready;
  bool _isOpen = false;
  bool _noBranch = false;
  String _balance = '0.00';
  List<String> _movementLines = const <String>[];
  String? _error;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  String _typeLabel(ops.CashMovementType type) {
    switch (type) {
      case ops.CashMovementType.fondoInicial:
        return 'Fondo inicial';
      case ops.CashMovementType.ventaEfectivo:
        return 'Venta en efectivo';
      case ops.CashMovementType.cancelacionEfectivo:
        return 'Cancelación en efectivo';
      case ops.CashMovementType.reembolsoEfectivo:
        return 'Reembolso en efectivo';
      case ops.CashMovementType.entradaManual:
        return 'Entrada manual';
      case ops.CashMovementType.salidaManual:
        return 'Salida manual';
      case ops.CashMovementType.contrario:
        return 'Movimiento contrario';
    }
  }

  Future<void> _refreshData() async {
    final vm = ref.read(cashViewModelProvider);
    final session = vm.sesionAbierta;
    if (session == null) {
      _isOpen = false;
      _balance = '0.00';
      _movementLines = const <String>[];
      return;
    }
    _isOpen = true;
    final expected = await vm.computeExpectedCash(session.code);
    _balance = expected.toStringAsFixed(2);
    _movementLines = vm.movements
        .map((m) => '${_typeLabel(m.type)} — \$${m.amount}')
        .toList();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    if (session.isModuleBlocked('cash')) {
      _noBranch = true;
      return;
    }
    final user = await auth.getCurrentUser();
    if (user == null) return;
    final vm = ref.read(cashViewModelProvider);
    await vm.getOpenSession(user.code);
    await _refreshData();
  }

  Future<void> _addMovement() async {
    var amountText = '';
    var reason = '';
    var isEntry = true;
    final result = await showDialog<(String, bool, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Registrar movimiento'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<bool>(
              initialValue: true,
              decoration: const InputDecoration(labelText: 'Tipo'),
              items: const [
                DropdownMenuItem(value: true, child: Text('Entrada manual')),
                DropdownMenuItem(value: false, child: Text('Salida manual')),
              ],
              onChanged: (value) => isEntry = value ?? true,
            ),
            TextField(
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Monto'),
              onChanged: (value) => amountText = value,
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Motivo (opcional)'),
              onChanged: (value) => reason = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext)
                .pop((amountText, isEntry, reason.trim())),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    final (amountRaw, entry, movementReason) = result;
    final amount = num.tryParse(amountRaw.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Ingresa un monto válido mayor a cero.');
      return;
    }
    try {
      final vm = ref.read(cashViewModelProvider);
      await vm.addMovement(
        type: entry
            ? ops.CashMovementType.entradaManual
            : ops.CashMovementType.salidaManual,
        amount: amount,
        reason: movementReason.isEmpty ? null : movementReason,
      );
      await _refreshData();
      if (mounted) setState(() => _error = null);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo registrar el movimiento. Inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Caja',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Caja');
        }
        if (_noBranch) {
          return _NoBranchState(
            title: 'Caja',
            message: ref
                .read(
                  sessionViewModelProvider(ref.read(shellAuthProvider)),
                )
                .noBranchMessage,
          );
        }
        return CashPage(
          isOpen: _isOpen,
          balance: _balance,
          movementLines: _movementLines,
          errorMessage: _error,
          warningMessage: ref.read(cashViewModelProvider).orphanWarning,
          onOpen: () => _go(context, '/cash/open'),
          onClose: () => _go(context, '/cash/close'),
          onMovement: _isOpen ? _addMovement : null,
        );
      },
    );
  }
}

class _OpenCashRoute extends ConsumerStatefulWidget {
  const _OpenCashRoute();

  @override
  ConsumerState<_OpenCashRoute> createState() => _OpenCashRouteState();
}

class _OpenCashRouteState extends ConsumerState<_OpenCashRoute> {
  late Future<void> _ready;
  String _suggested = '0';
  String? _error;
  String? _employeeCode;
  String? _branchCode;
  String? _terminalCode;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    final user = await auth.getCurrentUser();
    if (user == null) return;
    _employeeCode = user.code;
    _branchCode = session.activeBranch;
    _terminalCode = (await auth.getCurrentSession())?.terminalCode;
    final repo = ref.read(cashRepositoryProvider);
    await ref.read(cashViewModelProvider).getOpenSession(user.code);
    final sessions = await repo.listSessions();
    final closed = sessions
        .where(
          (s) =>
              s.employeeCode == user.code &&
              s.status == ops.CashSessionStatus.cerrada &&
              s.closedAt != null,
        )
        .toList()
      ..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
    if (closed.isNotEmpty) {
      _suggested =
          (closed.first.countedCash ?? closed.first.expectedCash ?? 0)
              .toString();
    }
  }

  Future<void> _open(String raw) async {
    final amount = num.tryParse(raw.replaceAll(',', ''));
    if (amount == null || amount < 0) {
      setState(
        () => _error =
            'Ingresa un fondo inicial válido mayor o igual a cero.',
      );
      return;
    }
    if (_employeeCode == null || _branchCode == null) {
      setState(
        () => _error = 'No hay una sucursal activa para abrir la caja.',
      );
      return;
    }
    try {
      await ref.read(cashViewModelProvider).openSession(
            employeeCode: _employeeCode!,
            branchCode: _branchCode!,
            initialFund: amount,
            terminalCode: _terminalCode,
          );
      if (!mounted) return;
      _go(context, '/cash');
    } on CashException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo abrir la caja. Inténtalo de nuevo.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Abrir caja',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Abrir caja');
        }
        return OpenCashPage(
          suggestedAmount: _suggested,
          errorMessage: _error,
          onOpen: _open,
        );
      },
    );
  }
}

class _CloseCashRoute extends ConsumerStatefulWidget {
  const _CloseCashRoute();

  @override
  ConsumerState<_CloseCashRoute> createState() => _CloseCashRouteState();
}

class _CloseCashRouteState extends ConsumerState<_CloseCashRoute> {
  late Future<void> _ready;
  num _expected = 0;
  String? _error;
  String? _summaryExpected;
  String? _summaryCounted;
  String? _summaryDifference;
  String? _summaryReason;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    final user = await auth.getCurrentUser();
    if (user == null) return;
    final vm = ref.read(cashViewModelProvider);
    final open = await vm.getOpenSession(user.code);
    if (open != null) {
      _expected = await vm.computeExpectedCash(open.code);
    }
  }

  Future<void> _close(String countedRaw, String reasonRaw) async {
    final counted = num.tryParse(countedRaw.replaceAll(',', ''));
    if (counted == null || counted < 0) {
      setState(
        () => _error =
            'Ingresa un monto contado válido mayor o igual a cero.',
      );
      return;
    }
    final difference = counted - _expected;
    final reason = reasonRaw.trim();
    if (difference != 0 && reason.isEmpty) {
      setState(() => _error = 'La diferencia requiere un motivo.');
      return;
    }
    try {
      final result = await ref.read(cashViewModelProvider).closeSession(
            countedCash: counted,
            differenceReason: reason.isEmpty ? null : reason,
          );
      if (!mounted) return;
      setState(() {
        _error = null;
        _summaryExpected = result.expectedCash.toStringAsFixed(2);
        _summaryCounted = result.countedCash.toStringAsFixed(2);
        _summaryDifference = result.difference.toStringAsFixed(2);
        _summaryReason = result.differenceReason;
      });
    } on CashException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo cerrar la caja. Inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Cerrar caja',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Cerrar caja');
        }
        if (_summaryExpected != null) {
          return CloseCashPage(
            summaryExpected: _summaryExpected,
            summaryCounted: _summaryCounted,
            summaryDifference: _summaryDifference,
            summaryReason: _summaryReason,
            onDone: () => _go(context, '/cash'),
          );
        }
        return CloseCashPage(
          expectedAmount: _expected.toStringAsFixed(2),
          errorMessage: _error,
          onClose: _close,
        );
      },
    );
  }
}

final financeViewModelProvider = Provider<FinanceViewModel>(
  (ref) => FinanceViewModel(
    ref.watch(financeRepositoryProvider),
    ref.watch(sessionViewModelProvider(ref.watch(shellAuthProvider))),
  ),
);

class _RegisterExpenseRoute extends ConsumerStatefulWidget {
  const _RegisterExpenseRoute();

  @override
  ConsumerState<_RegisterExpenseRoute> createState() =>
      _RegisterExpenseRouteState();
}

class _RegisterExpenseRouteState extends ConsumerState<_RegisterExpenseRoute> {
  late Future<void> _ready;
  List<FinanceCategory> _categories = const <FinanceCategory>[];
  List<PaymentMethod> _methods = const <PaymentMethod>[];
  String? _error;
  String? _userCode;
  String? _cashSessionCode;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    final user = await auth.getCurrentUser();
    _userCode = user?.code;
    final categories = await ref.read(financeRepositoryProvider).listCategories(
          kind: FinanceCategoryKind.gasto,
          activeOnly: true,
        );
    _categories =
        categories.where((c) => c.kind == FinanceCategoryKind.gasto).toList();
    final methods =
        await ref.read(shellBusinessProvider).listPaymentMethods();
    _methods = methods.where((m) => m.activo).toList();
    if (user != null) {
      final open =
          await ref.read(cashRepositoryProvider).getOpenSession(user.code);
      _cashSessionCode = open?.code;
    }
  }

  Future<void> _save(
    String concept,
    String amountRaw,
    String categoryName,
    String methodName,
  ) async {
    if (concept.isEmpty) {
      setState(() => _error = 'Ingresa el concepto o proveedor.');
      return;
    }
    final amount = num.tryParse(amountRaw.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Ingresa un monto válido mayor a cero.');
      return;
    }
    String? categoryCode;
    if (_categories.isNotEmpty) {
      for (final c in _categories) {
        if (c.name == categoryName) categoryCode = c.code;
      }
      if (categoryCode == null) {
        setState(() => _error = 'Selecciona una categoría válida.');
        return;
      }
    }
    String? methodCode;
    for (final m in _methods) {
      if (m.name == methodName) methodCode = m.code;
    }
    if (methodCode == null) {
      setState(() => _error = 'Selecciona un método de pago válido.');
      return;
    }
    try {
      await ref.read(financeViewModelProvider).createExpense(
            concept: concept,
            amount: amount,
            paymentMethodCode: methodCode,
            categoryCode: categoryCode,
            cashSessionCode: _cashSessionCode,
            createdBy: _userCode,
          );
      ref.invalidate(firstStepsProvider);
      ref.invalidate(dashboardDataProvider);
      if (!mounted) return;
      _go(context, '/dashboard');
    } on FinanceException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo guardar el gasto. Inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Registrar gasto',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Registrar gasto');
        }
        return RegisterExpensePage(
          categories: _categories.map((c) => c.name).toList(),
          paymentMethods: _methods.map((m) => m.name).toList(),
          errorMessage: _error,
          onSave: _save,
        );
      },
    );
  }
}

final reportsViewModelProvider = Provider<ReportsViewModel>(
  (ref) => ReportsViewModel(
    ref.watch(reportsRepositoryProvider),
    ref.watch(sessionViewModelProvider(ref.watch(shellAuthProvider))),
  ),
);

class _ReportsRoute extends ConsumerStatefulWidget {
  const _ReportsRoute();

  @override
  ConsumerState<_ReportsRoute> createState() => _ReportsRouteState();
}

class _ReportsRouteState extends ConsumerState<_ReportsRoute> {
  late Future<void> _ready;
  List<domain.ReportDefinition> _definitions =
      const <domain.ReportDefinition>[];
  bool _canExport = false;
  String _currency = 'MXN';
  String? _userCode;
  String? _branch;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  String get _period {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    _userCode = (await auth.getCurrentUser())?.code;
    _branch = session.activeBranch;
    _canExport = session.canExport;
    try {
      _currency =
          (await ref.read(shellBusinessProvider).getBusiness()).currency;
    } catch (_) {
      // Se conserva la moneda por defecto del MVP Solo.
    }
    final vm = ref.read(reportsViewModelProvider);
    await vm.loadDefinitions();
    _definitions = vm.definitions;
  }

  void _onTap(int index) {
    final def = _definitions[index];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(def.title),
        content: Text(def.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _onExport(int index) async {
    final def = _definitions[index];
    var format = domain.ExportFormat.csv;
    final picked = await showDialog<domain.ExportFormat>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Exportar ${def.title}'),
        content: DropdownButtonFormField<domain.ExportFormat>(
          initialValue: domain.ExportFormat.csv,
          decoration: const InputDecoration(labelText: 'Formato'),
          items: const [
            DropdownMenuItem(
              value: domain.ExportFormat.csv,
              child: Text('CSV'),
            ),
            DropdownMenuItem(
              value: domain.ExportFormat.xlsx,
              child: Text('XLSX'),
            ),
          ],
          onChanged: (value) => format = value ?? domain.ExportFormat.csv,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(format),
            child: const Text('Exportar'),
          ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    try {
      final record = await ref.read(reportsViewModelProvider).requestExport(
            reportCode: def.code,
            format: picked,
            period: _period,
            currency: _currency,
            branches: _branch == null ? const <String>[] : <String>[_branch!],
            requestedBy: _userCode,
          );
      if (mounted) {
        setState(() {
          _error = null;
          _notice = 'Exportación creada: ${record.code}';
        });
      }
    } on ReportException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo exportar el reporte. Inténtalo de nuevo.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Reportes',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Reportes');
        }
        return ReportsPage(
          reports: _definitions.map((d) => d.title).toList(),
          canExport: _canExport,
          onReportTap: _onTap,
          onExportTap: _canExport ? _onExport : null,
          errorMessage: _error,
          noticeMessage: _notice,
        );
      },
    );
  }
}

class _SettingsRoute extends ConsumerStatefulWidget {
  const _SettingsRoute();

  @override
  ConsumerState<_SettingsRoute> createState() => _SettingsRouteState();
}

class _SettingsRouteState extends ConsumerState<_SettingsRoute> {
  late Future<void> _ready;
  Business? _business;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    _business = await ref.read(shellBusinessProvider).getBusiness();
  }

  void _showNotice(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _onItemTap(int index) {
    switch (index) {
      case 0:
        _go(context, '/home/configure');
      case 5:
        _showNotice(
          'Sucursal',
          'En el MVP Solo se usa una sucursal única; su administración '
          'pertenece a CONF-02.',
        );
      default:
        final titles = <String>[
          'Negocio',
          'Métodos de pago',
          'Seguridad',
          'Auditoría',
          'Comprobantes',
          'Sucursal',
        ];
        _showNotice(
          titles[index],
          'Esta opción no está disponible en el MVP Solo.',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Configuración',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Configuración');
        }
        final business = _business;
        return SettingsPage(
          items: <SettingsItem>[
            SettingsItem(
              title: 'Negocio',
              icon: Icons.business,
              subtitle: business == null
                  ? null
                  : '${business.name} · ${business.currency}',
            ),
            const SettingsItem(
              title: 'Métodos de pago',
              icon: Icons.payment,
            ),
            const SettingsItem(
              title: 'Seguridad',
              icon: Icons.security,
            ),
            const SettingsItem(
              title: 'Auditoría',
              icon: Icons.fact_check,
            ),
            const SettingsItem(
              title: 'Comprobantes',
              icon: Icons.receipt_long,
            ),
            SettingsItem(
              title: 'Sucursal',
              icon: Icons.store,
              subtitle: business?.implicitBranchCode,
            ),
          ],
          onItemTap: _onItemTap,
        );
      },
    );
  }
}

/// Estado vacío estándar y bloqueante T39 (B12): sin sucursal asignada.
class _NoBranchState extends StatelessWidget {
  const _NoBranchState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SfEmptyState(
          icon: Icons.store_outlined,
          title: 'Sin sucursal asignada',
          message: message,
        ),
      ),
    );
  }
}

class _InventoryRoute extends ConsumerStatefulWidget {
  const _InventoryRoute();

  @override
  ConsumerState<_InventoryRoute> createState() => _InventoryRouteState();
}

class _InventoryRouteState extends ConsumerState<_InventoryRoute> {
  late Future<void> _ready;
  bool _blocked = false;

  @override
  void initState() {
    super.initState();
    _ready = _load();
  }

  Future<void> _load() async {
    final auth = ref.read(shellAuthProvider);
    final session = ref.read(sessionViewModelProvider(auth));
    await session.load();
    _blocked = session.isModuleBlocked('inventory');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _RouteError(
            title: 'Existencias',
            onRetry: () => setState(() => _ready = _load()),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const _RouteLoading(title: 'Existencias');
        }
        if (_blocked) {
          return _NoBranchState(
            title: 'Existencias',
            message: ref
                .read(
                  sessionViewModelProvider(ref.read(shellAuthProvider)),
                )
                .noBranchMessage,
          );
        }
        return Consumer(
          builder: (context, ref, _) {
            final data = ref.watch(inventoryItemsProvider);
            return data.when(
              data: (items) => InventoryPage(items: items),
              loading: () => const _RouteLoading(title: 'Existencias'),
              error: (_, _) => _RouteError(
                title: 'Existencias',
                onRetry: () => ref.invalidate(inventoryItemsProvider),
              ),
            );
          },
        );
      },
    );
  }
}

class _RouteLoading extends StatelessWidget {
  const _RouteLoading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      );
}

class _RouteError extends StatelessWidget {
  const _RouteError({required this.title, required this.onRetry});

  final String title;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No se pudieron cargar los datos.'),
                const SizedBox(height: 16),
                ElevatedButton(
                    onPressed: onRetry, child: const Text('Reintentar')),
              ],
            ),
          ),
        ),
      );
}

bool _isKnown(String path) =>
    mvpPaths.contains(path) || _supportPaths.contains(path);

void _go(BuildContext context, String path) => context.go(path);

/// Construye el router. Se expone una fábrica para que cada test use una
/// instancia limpia y no comparta historial entre pruebas.
GoRouter createAppRouter({String initialLocation = loginPath}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: <RouteBase>[
      GoRoute(path: '/', redirect: (_, _) => loginPath),
      GoRoute(path: '/home', redirect: (_, _) => '/home/configure'),

      // Auth: la vista real del MVP y los flujos de soporte del PWA.
      GoRoute(
        path: loginPath,
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => LoginPage(
            // FL-F4-01: sesión vía AuthRepository; solo se navega tras éxito.
            // Si login lanza, la página muestra el error genérico sin avanzar.
            onLogin: (email, password) async {
              await ref.read(shellAuthProvider).login(
                    email: email,
                    password: password,
                  );
              if (context.mounted) _go(context, '/home/configure');
            },
            onRegister: () => _go(context, '/auth/admin/register'),
            onRecover: () => _go(context, '/auth/admin/recover-account'),
          ),
        ),
      ),
      GoRoute(
        path: '/auth/admin/register',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => RegisterPage(
            onRegister: (name, email, password) async {
              await ref.read(shellAuthProvider).createAccount(
                    name: name,
                    email: email,
                    password: password,
                  );
              if (context.mounted) {
                context.go('/auth/admin/verify-email', extra: email);
              }
            },
            onBackToLogin: () => _go(context, loginPath),
          ),
        ),
      ),
      GoRoute(
        path: '/auth/admin/verify-email',
        builder: (context, state) {
          final String email = (state.extra as String?) ??
              state.uri.queryParameters['email'] ??
              '';
          final String? token = state.uri.queryParameters['token'];
          return Consumer(
            builder: (context, ref, _) => VerifyEmailPage(
              email: email,
              token: token,
              onVerifyToken: (token) =>
                  ref.read(shellAuthProvider).verifyEmail(token: token),
              onResend: (email) =>
                  ref.read(shellAuthProvider).resendVerification(email),
              onBackToLogin: () => _go(context, loginPath),
            ),
          );
        },
      ),
      GoRoute(
        path: '/auth/admin/recover-account',
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => RecoverAccountPage(
            onRecover: (email) async {
              await ref.read(shellAuthProvider).recoveryAccount(email);
              if (context.mounted) {
                context.go('/auth/admin/recovery-sent', extra: email);
              }
            },
            onBackToLogin: () => _go(context, loginPath),
          ),
        ),
      ),
      GoRoute(
        path: '/auth/admin/recovery-sent',
        builder: (context, state) {
          final String email = (state.extra as String?) ?? '';
          return Consumer(
            builder: (context, ref, _) => RecoverySentPage(
              email: email,
              onResend: (email) =>
                  ref.read(shellAuthProvider).recoveryAccount(email),
              onBackToLogin: () => _go(context, loginPath),
            ),
          );
        },
      ),
      GoRoute(
        path: '/auth/admin/reset-password',
        builder: (context, state) {
          final String? token = state.uri.queryParameters['token'];
          return Consumer(
            builder: (context, ref, _) => ResetPasswordPage(
              token: token,
              onReset: (token, newPassword) =>
                  ref.read(shellAuthProvider).resetPassword(
                        token: token,
                        newPassword: newPassword,
                      ),
              onBackToLogin: () => _go(context, loginPath),
              onRequestNewLink: () => _go(context, '/auth/admin/recover-account'),
            ),
          );
        },
      ),

      // NOT-01: pantalla completa (los modales del PWA son rutas en Android).
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const _NotificationsScreen(),
      ),

      // Rutas del MVP con el shell como padre (NavigationDrawer + topbar).
      ShellRoute(
        builder: (context, state, child) => AppShell(
          initialRoute: state.uri.path,
          child: child,
        ),
        routes: <RouteBase>[
          GoRoute(
            path: '/home/configure',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) => WelcomeConfigPage(
                // FL-F4-02: guardar en BusinessRepository (nada en
                // SharedPreferences) y asegurar la sucursal implícita
                // SUC-001 antes de continuar a primeros pasos.
                onSave: (name, currency) async {
                  if (name.isEmpty) {
                    throw ArgumentError('El nombre del negocio es requerido');
                  }
                  final business = ref.read(shellBusinessProvider);
                  await business.updateBusiness(<String, dynamic>{
                    'name': name,
                    'currency': currency,
                  });
                  await business.getImplicitBranch();
                  if (context.mounted) _go(context, '/home/first-steps');
                },
              ),
            ),
          ),
          GoRoute(
            path: '/home/first-steps',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) {
                final data = ref.watch(firstStepsProvider);
                return data.when(
                  data: (d) => FirstStepsPage(
                    steps: d.steps,
                    stepDone: d.done,
                    onStepTap: (index) {
                      if (index < firstStepRoutes.length) {
                        _go(context, firstStepRoutes[index]);
                      }
                    },
                  ),
                  loading: () => const _RouteLoading(title: 'Primeros pasos'),
                  error: (_, _) => _RouteError(
                    title: 'Primeros pasos',
                    onRetry: () => ref.invalidate(firstStepsProvider),
                  ),
                );
              },
            ),
          ),
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) {
                final data = ref.watch(dashboardDataProvider);
                return data.when(
                  data: (vm) => DashboardPage(
                    indicators: vm.indicators
                        .map(
                          (ind) => DashboardIndicator(
                            label: ind.eyebrow,
                            value: ind.value,
                          ),
                        )
                        .toList(),
                    alerts: vm.alerts
                        .map(
                          (a) => a.detail.isEmpty
                              ? a.title
                              : '${a.title} — ${a.detail}',
                        )
                        .toList(),
                    period: _rangeLabel(ref.watch(dashboardRangeProvider)),
                    isEmpty: vm.indicators.isEmpty && vm.alerts.isEmpty,
                    onPeriodChanged: (label) => ref
                        .read(dashboardRangeProvider.notifier)
                        .state = _rangeFromLabel(label),
                  ),
                  loading: () => const _RouteLoading(title: 'Dashboard'),
                  error: (_, _) => _RouteError(
                    title: 'Dashboard',
                    onRetry: () => ref.invalidate(dashboardDataProvider),
                  ),
                );
              },
            ),
          ),
          GoRoute(
            path: '/dashboard/activity',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) {
                final data = ref.watch(recentActivityProvider);
                return data.when(
                  data: (activities) => ActivityPanel(
                    activities: activities,
                    onCta: () => _go(context, '/dashboard'),
                  ),
                  loading: () =>
                      const _RouteLoading(title: 'Actividad reciente'),
                  error: (_, _) => _RouteError(
                    title: 'Actividad reciente',
                    onRetry: () => ref.invalidate(recentActivityProvider),
                  ),
                );
              },
            ),
          ),
          GoRoute(
            path: '/products',
            builder: (context, state) => const _ProductsRoute(),
          ),
          GoRoute(
            path: '/products/registrar',
            builder: (context, state) => Consumer(
              builder: (context, ref, _) => RegisterProductPage(
                // FL-F4-07: alta en el repositorio (código PROD-XXX
                // autogenerado allí), stock inicial 0 en todas las
                // sucursales y refresco de la guía de primeros pasos.
                onSave: (name, priceText) async {
                  final price = num.tryParse(priceText);
                  if (name.isEmpty || price == null) {
                    throw ArgumentError('Nombre y precio válidos requeridos');
                  }
                  await ref.read(productsRepositoryProvider).createProduct(
                        name: name,
                        salePrice: price,
                        stock: 0,
                      );
                  ref.invalidate(firstStepsProvider);
                  if (context.mounted) _go(context, '/products');
                },
              ),
            ),
          ),
          GoRoute(
            path: '/inventory',
            builder: (context, state) => const _InventoryRoute(),
          ),
          GoRoute(
            path: '/pos',
            builder: (context, state) => const _PosRoute(),
          ),
          GoRoute(
            path: '/cash',
            builder: (context, state) => const _CashRoute(),
          ),
          GoRoute(
            path: '/cash/open',
            builder: (context, state) => const _OpenCashRoute(),
          ),
          GoRoute(
            path: '/cash/close',
            builder: (context, state) => const _CloseCashRoute(),
          ),
          GoRoute(
            path: '/finance/gastos/registrar',
            builder: (context, state) => const _RegisterExpenseRoute(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const _ReportsRoute(),
          ),
          GoRoute(
            path: '/dashboard/settings',
            builder: (context, state) => const _SettingsRoute(),
          ),
        ],
      ),
    ],
    redirect: (context, state) {
      final path = state.uri.path;
      // Modo derivado de flags del negocio (repositorio), nunca local.
      // Sin contexto cargado se asume el modo restrictivo (solo).
      final shell = ProviderScope.containerOf(context, listen: false)
          .read(shellContextProvider)
          .valueOrNull;
      final guarded = soloGuard(path, isSoloMode: shell?.mode != 'extendido');
      if (guarded != null) return guarded;
      if (state.error != null || !_isKnown(path)) return loginPath;
      return null;
    },
    errorBuilder: (context, state) => const _AuthFallback(title: '404'),
  );
}

/// Router usado por `main.dart`.
final GoRouter appRouter = createAppRouter();

/// NOT-01: centro de notificaciones, alimentado por NotificationsRepository.
class _NotificationsScreen extends ConsumerWidget {
  const _NotificationsScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(shellNotificationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: FutureBuilder<List<domain.Notification>>(
        future: repository.listNotifications(assignedBranchCodes: const []),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const SfEmptyState(
              title: 'Sin notificaciones',
              message: 'No hay notificaciones para mostrar',
            );
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final notification = snapshot.data![index];
              return ListTile(
                title: Text(notification.title),
                subtitle: Text(notification.message),
              );
            },
          );
        },
      ),
    );
  }
}

/// Pantalla mínima para los flujos de auth sin vista propia en el MVP.
class _AuthFallback extends StatelessWidget {
  const _AuthFallback({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: Center(child: Text(title))),
    );
  }
}
