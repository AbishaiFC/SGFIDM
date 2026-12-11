// Ticket FL-F3-02 — Shell con NavigationDrawer y topbar (Android).
// Refs: Docs/01-Specs/Inventario_Vistas_Figma_vs_Specs_v2.3.md §3.1; PWA app.html/app.ts; Android: NavigationDrawer + AppBar.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sgfidm_mobile/data/remote/api_client.dart';
import 'package:sgfidm_mobile/data/repositories/auth_repository.dart';
import 'package:sgfidm_mobile/data/repositories/business_repository.dart';
import 'package:sgfidm_mobile/data/repositories/notifications_repository.dart';
import 'package:sgfidm_mobile/domain/usecases/business_mode.dart';
import 'package:sgfidm_mobile/presentation/widgets/molecules/sf_top_bar.dart';
import 'package:sgfidm_mobile/presentation/widgets/organisms/sf_sidebar.dart';

/// Contexto de navegación. Viene de repositorios, nunca de literales en el shell.
class ShellContext {
  const ShellContext({
    required this.nameNegocio,
    required this.nameUser,
    required this.rol,
    required this.mode,
    required this.unreadCount,
  });

  final String nameNegocio;
  final String nameUser;
  final String rol;
  final String mode;
  final int unreadCount;

  String get initials {
    final letters = nameUser
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return letters.length > 2 ? letters.substring(0, 2) : letters;
  }
}

final shellApiProvider = Provider<ApiClient>((ref) => ApiClient());
final shellAuthProvider =
    Provider<AuthRepository>((ref) => HttpAuthRepository(apiClient: ref.watch(shellApiProvider)));
final shellBusinessProvider = Provider<BusinessRepository>(
  (ref) => HttpBusinessRepository(apiClient: ref.watch(shellApiProvider)),
);
final shellNotificationsProvider = Provider<NotificationsRepository>(
  (ref) => HttpNotificationsRepository(apiClient: ref.watch(shellApiProvider)),
);

/// Identidad, negocio y campana NOT-01 en una sola fuente.
final shellContextProvider = FutureProvider<ShellContext>((ref) async {
  final user = await ref.watch(shellAuthProvider).getCurrentUser();
  final business = await ref.watch(shellBusinessProvider).getBusiness();
  final unread = user == null
      ? 0
      : await ref
          .watch(shellNotificationsProvider)
          .unreadCount(assignedBranchCodes: user.branches);
  final flags = business.flags;
  final mode =
      BusinessModeFlags.fromCatalog(flags).mode == BusinessMode.multi
          ? 'extendido'
          : 'solo';
  return ShellContext(
    nameNegocio: business.name,
    nameUser: user?.name ?? '',
    rol: user?.rol ?? '',
    mode: mode,
    unreadCount: unread,
  );
});

class _NavDef {
  const _NavDef(this.id, this.label, this.icon, this.route, this.group);

  final String id;
  final String label;
  final IconData icon;
  final String route;
  final int group;

  SfSidebarNavItem toItem() => SfSidebarNavItem(
        icon: icon,
        label: label,
        route: route,
        group: group,
      );
}

/// Mismo catálogo y reglas de rol/modo que el sidebar del PWA,
/// reducido a las rutas implementadas en el MVP Solo.
const List<_NavDef> _navDefs = <_NavDef>[
  _NavDef('home', 'Inicio', Icons.home_outlined, '/dashboard', 1),
  _NavDef('products', 'Productos', Icons.shopping_bag_outlined, '/products', 1),
  _NavDef('inventory', 'Inventario', Icons.inventory_2_outlined, '/inventory', 1),
  _NavDef('pos', 'POS', Icons.point_of_sale_outlined, '/pos', 1),
  _NavDef('cash', 'Caja', Icons.payments_outlined, '/cash', 1),
  _NavDef('reports', 'Reportes', Icons.bar_chart_outlined, '/reports', 2),
  _NavDef('settings', 'Configuración', Icons.settings_outlined, '/dashboard/settings', 3),
];

const Set<String> _adminItems = {
  'home', 'products', 'inventory', 'pos', 'cash', 'reports', 'settings'
};

const Map<String, Set<String>> _allowByRole = <String, Set<String>>{
  'employee': {'home', 'products', 'inventory', 'pos', 'cash'},
  'Almacenista': {'home', 'products', 'inventory'},
  'Supervisor': {'home', 'products', 'inventory', 'pos', 'cash', 'reports'},
  // El mock usa "Propietario" donde el PWA usa "Administrador" (§1.2).
  'Propietario': _adminItems,
  'Administrador': _adminItems,
};

List<SfSidebarNavItem> _visibleItems(ShellContext context) {
  final allowed = _allowByRole[context.rol] ?? _allowByRole['employee']!;
  return _navDefs
      .where((def) => allowed.contains(def.id))
      .map((def) => def.toItem())
      .toList(growable: false);
}

void _go(BuildContext context, String route) {
  final router = GoRouter.maybeOf(context);
  if (router != null) {
    router.go(route);
  } else {
    Navigator.of(context).pushNamed(route);
  }
}

/// Shell Material 3 con NavigationDrawer + AppBar para Android 360 × 800 dp.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({
    super.key,
    required this.child,
    this.initialRoute = '/home',
  });

  final Widget child;
  final String initialRoute;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  bool _drawerOpen = false;

  @override
  Widget build(BuildContext context) {
    final asyncContext = ref.watch(shellContextProvider);
    // Sin identidad cargada (carga o error de lectura) no se muestra un menú
    // gobernado por un rol supuesto: el drawer queda sin opciones hasta que
    // shellContextProvider entrega el contexto real desde repositorios.
    final loaded = asyncContext.valueOrNull;
    final shell = loaded ??
        const ShellContext(
          nameNegocio: '',
          nameUser: '',
          rol: '',
          mode: 'solo',
          unreadCount: 0,
        );
    final items = loaded == null
        ? const <SfSidebarNavItem>[]
        : _visibleItems(loaded);
    final currentPath =
        GoRouter.maybeOf(context)?.state.uri.path ?? widget.initialRoute;
    final current = items.where((item) => item.route == currentPath);
    final crumbs = <String>[
      'SGFIDM',
      if (current.isNotEmpty) current.first.label,
    ];

    return PopScope(
      canPop: !_drawerOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _drawerOpen) setState(() => _drawerOpen = false);
      },
      child: Scaffold(
        onDrawerChanged: (isOpen) => setState(() => _drawerOpen = isOpen),
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(64.0),
          child: Row(
            children: [
              Builder(
                builder: (barContext) => IconButton(
                  icon: const Icon(Icons.menu),
                  tooltip: 'Abrir menú',
                  onPressed: () => Scaffold.of(barContext).openDrawer(),
                ),
              ),
              Expanded(
                child: SfTopBar(
                  breadcrumbs: crumbs,
                  showSearch: false,
                  notificationCount: shell.unreadCount,
                  onNotificationTap: () => _go(context, '/notifications'),
                ),
              ),
            ],
          ),
        ),
        drawer: Drawer(
          child: ListTileTheme(
            data: ListTileThemeData(
              titleTextStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
            child: SfSidebar(
              nameNegocio: shell.nameNegocio,
              nameUser: shell.nameUser,
              initials: shell.initials,
              rol: shell.rol,
              items: items,
              selectedRoute: currentPath,
              onNav: (route) {
                Navigator.of(context).pop();
                _go(context, route);
              },
              onToggle: () => setState(() => _drawerOpen = !_drawerOpen),
            ),
          ),
        ),
        body: SafeArea(child: widget.child),
      ),
    );
  }
}
